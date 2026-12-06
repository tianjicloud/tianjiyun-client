import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bett_box/common/common.dart';
import 'package:bett_box/models/models.dart';
import 'package:path/path.dart';

/// Pure-Dart read-only SQLite 3 table reader for migrating legacy FlClash
/// `database.sqlite` (`profiles` table) without requiring native sqlite libs.
class SqliteTableReader {
  SqliteTableReader._(this._bytes, this._pageSize, this._usableSize);

  final Uint8List _bytes;
  final int _pageSize;
  final int _usableSize;

  static SqliteTableReader? open(Uint8List bytes) {
    if (bytes.length < 100) return null;
    const magic = 'SQLite format 3\u0000';
    for (var i = 0; i < 16; i++) {
      if (bytes[i] != magic.codeUnitAt(i)) return null;
    }
    final rawPageSize = (bytes[16] << 8) | bytes[17];
    final pageSize = rawPageSize == 1 ? 65536 : rawPageSize;
    if (pageSize < 512 || (pageSize & (pageSize - 1)) != 0) return null;
    final reserved = bytes[20];
    final usableSize = pageSize - reserved;
    if (usableSize < 480) return null;
    return SqliteTableReader._(bytes, pageSize, usableSize);
  }

  List<Map<String, Object?>> readTable(String tableName) {
    final masterRows = _readTablePages(1);
    int? rootPage;
    String? createSql;
    for (final row in masterRows) {
      if (row.values.length < 5) continue;
      final type = row.values[0]?.toString().toLowerCase();
      final name = row.values[1]?.toString();
      if (type == 'table' && name == tableName) {
        final rp = row.values[3];
        if (rp is int && rp >= 1) {
          rootPage = rp;
          createSql = row.values[4]?.toString();
          break;
        }
      }
    }
    if (rootPage == null || createSql == null) return const [];
    final columns = _parseColumnNames(createSql);
    if (columns.isEmpty) return const [];

    final rows = _readTablePages(rootPage);
    final result = <Map<String, Object?>>[];
    for (final row in rows) {
      final map = <String, Object?>{'__rowid': row.rowid};
      for (var i = 0; i < columns.length && i < row.values.length; i++) {
        map[columns[i]] = row.values[i];
      }
      result.add(map);
    }
    return result;
  }

  static List<String> _parseColumnNames(String createSql) {
    final open = createSql.indexOf('(');
    final close = createSql.lastIndexOf(')');
    if (open < 0 || close <= open) return const [];
    final body = createSql.substring(open + 1, close);
    final parts = <String>[];
    var depth = 0;
    var start = 0;
    for (var i = 0; i < body.length; i++) {
      final c = body.codeUnitAt(i);
      if (c == 40) {
        depth++;
      } else if (c == 41) {
        if (depth > 0) depth--;
      } else if (c == 44 && depth == 0) {
        parts.add(body.substring(start, i));
        start = i + 1;
      }
    }
    parts.add(body.substring(start));

    const tableConstraints = {
      'primary',
      'unique',
      'check',
      'foreign',
      'constraint',
    };
    final columns = <String>[];
    for (final raw in parts) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) continue;
      final firstToken = trimmed.split(RegExp(r'\s+')).first;
      final unquoted = firstToken.replaceAll(RegExp(r'''^["'`\[]|["'`\]]$'''), '');
      if (unquoted.isEmpty ||
          tableConstraints.contains(unquoted.toLowerCase())) {
        continue;
      }
      columns.add(unquoted.toLowerCase());
    }
    return columns;
  }

  List<_SqliteRow> _readTablePages(int pageNumber, [Set<int>? visited]) {
    visited ??= <int>{};
    if (pageNumber < 1 || !visited.add(pageNumber)) return const [];
    final pageStart = (pageNumber - 1) * _pageSize;
    if (pageStart + _pageSize > _bytes.length) return const [];
    final headerOffset = pageNumber == 1 ? 100 : 0;
    final headerStart = pageStart + headerOffset;
    final pageType = _bytes[headerStart];
    final cellCount = (_bytes[headerStart + 3] << 8) | _bytes[headerStart + 4];

    if (pageType == 0x05) {
      final rightMostChild = _readUint32(headerStart + 8);
      final ptrStart = headerStart + 12;
      final rows = <_SqliteRow>[];
      for (var i = 0; i < cellCount; i++) {
        final cellOffset = _readUint16(ptrStart + i * 2);
        final leftChild = _readUint32(pageStart + cellOffset);
        rows.addAll(_readTablePages(leftChild, visited));
      }
      rows.addAll(_readTablePages(rightMostChild, visited));
      return rows;
    }

    if (pageType == 0x0D) {
      final ptrStart = headerStart + 8;
      final rows = <_SqliteRow>[];
      for (var i = 0; i < cellCount; i++) {
        final cellOffset = _readUint16(ptrStart + i * 2);
        final row = _readLeafCell(pageStart + cellOffset);
        if (row != null) rows.add(row);
      }
      return rows;
    }

    return const [];
  }

  _SqliteRow? _readLeafCell(int offset) {
    final (payloadSize, o1) = _readVarint(offset);
    final (rowid, o2) = _readVarint(o1);
    if (payloadSize < 0) return null;

    final maxLocal = _usableSize - 35;
    final Uint8List payload;
    if (payloadSize <= maxLocal) {
      if (o2 + payloadSize > _bytes.length) return null;
      payload = Uint8List.sublistView(_bytes, o2, o2 + payloadSize);
    } else {
      final minLocal = ((_usableSize - 12) * 32 ~/ 255) - 23;
      final k = minLocal + ((payloadSize - minLocal) % (_usableSize - 4));
      final localSize = k <= maxLocal ? k : minLocal;
      if (o2 + localSize + 4 > _bytes.length) return null;
      final builder = BytesBuilder(copy: false);
      builder.add(Uint8List.sublistView(_bytes, o2, o2 + localSize));
      var remaining = payloadSize - localSize;
      var overflowPage = _readUint32(o2 + localSize);
      var guard = 0;
      while (remaining > 0 && overflowPage > 0 && guard < 1024) {
        guard++;
        final ovStart = (overflowPage - 1) * _pageSize;
        if (ovStart + _usableSize > _bytes.length) break;
        final nextPage = _readUint32(ovStart);
        final chunkLen = remaining < (_usableSize - 4)
            ? remaining
            : (_usableSize - 4);
        builder.add(Uint8List.sublistView(_bytes, ovStart + 4, ovStart + 4 + chunkLen));
        remaining -= chunkLen;
        overflowPage = nextPage;
      }
      payload = builder.takeBytes();
    }

    final values = _decodeRecord(payload);
    return _SqliteRow(rowid, values);
  }

  List<Object?> _decodeRecord(Uint8List payload) {
    if (payload.isEmpty) return const [];
    final (headerSize, firstTypeOffset) = _readVarintFrom(payload, 0);
    if (headerSize <= 0 || headerSize > payload.length) return const [];

    final serialTypes = <int>[];
    var pos = firstTypeOffset;
    while (pos < headerSize) {
      final (st, next) = _readVarintFrom(payload, pos);
      serialTypes.add(st);
      pos = next;
    }

    final values = <Object?>[];
    var dataPos = headerSize;
    for (final st in serialTypes) {
      switch (st) {
        case 0:
          values.add(null);
        case 1:
          values.add(_readSignedInt(payload, dataPos, 1));
          dataPos += 1;
        case 2:
          values.add(_readSignedInt(payload, dataPos, 2));
          dataPos += 2;
        case 3:
          values.add(_readSignedInt(payload, dataPos, 3));
          dataPos += 3;
        case 4:
          values.add(_readSignedInt(payload, dataPos, 4));
          dataPos += 4;
        case 5:
          values.add(_readSignedInt(payload, dataPos, 6));
          dataPos += 6;
        case 6:
          values.add(_readSignedInt(payload, dataPos, 8));
          dataPos += 8;
        case 7:
          final bd = ByteData.sublistView(payload, dataPos, dataPos + 8);
          values.add(bd.getFloat64(0, Endian.big));
          dataPos += 8;
        case 8:
          values.add(0);
        case 9:
          values.add(1);
        case 10 || 11:
          values.add(null);
        default:
          if (st >= 12 && st.isEven) {
            final len = (st - 12) ~/ 2;
            values.add(Uint8List.sublistView(payload, dataPos, dataPos + len));
            dataPos += len;
          } else if (st >= 13 && st.isOdd) {
            final len = (st - 13) ~/ 2;
            final slice = Uint8List.sublistView(payload, dataPos, dataPos + len);
            values.add(utf8.decode(slice, allowMalformed: true));
            dataPos += len;
          }
      }
    }
    return values;
  }

  int _readUint16(int offset) => (_bytes[offset] << 8) | _bytes[offset + 1];

  int _readUint32(int offset) =>
      (_bytes[offset] << 24) |
      (_bytes[offset + 1] << 16) |
      (_bytes[offset + 2] << 8) |
      _bytes[offset + 3];

  (int, int) _readVarint(int offset) => _readVarintFrom(_bytes, offset);

  static (int, int) _readVarintFrom(Uint8List data, int offset) {
    var value = 0;
    for (var i = 0; i < 8; i++) {
      final b = data[offset + i];
      value = (value << 7) | (b & 0x7F);
      if ((b & 0x80) == 0) {
        return (value, offset + i + 1);
      }
    }
    value = (value << 8) | data[offset + 8];
    return (value, offset + 9);
  }

  static int _readSignedInt(Uint8List data, int offset, int length) {
    var value = data[offset] & 0x80 != 0 ? -1 : 0;
    for (var i = 0; i < length; i++) {
      value = (value << 8) | data[offset + i];
    }
    return value;
  }
}

class _SqliteRow {
  const _SqliteRow(this.rowid, this.values);

  final int rowid;
  final List<Object?> values;
}

class FlClashMigrationResult {
  const FlClashMigrationResult({
    required this.profiles,
    this.currentProfileId,
  });

  final List<Profile> profiles;
  final String? currentProfileId;
}

/// Reads subscriptions from a legacy FlClash `database.sqlite` in [homeDirPath]
/// so users upgrading in-place keep all subscriptions and existing YAML files.
Future<FlClashMigrationResult?> readLegacyFlClashProfiles({
  required String homeDirPath,
  String? legacyConfigJson,
}) async {
  final dbFile = File(join(homeDirPath, 'database.sqlite'));
  if (!await dbFile.exists()) return null;

  try {
    final bytes = await dbFile.readAsBytes();
    final reader = SqliteTableReader.open(bytes);
    if (reader == null) return null;

    final rows = reader.readTable('profiles');
    if (rows.isEmpty) return null;

    final indexed = <(int, Profile)>[];
    for (final row in rows) {
      final rawId = row['id'] ?? row['__rowid'];
      if (rawId is! int) continue;
      final id = rawId.toString();
      final url = (row['url'] ?? '').toString().trim();
      final yamlExists = File(
        join(homeDirPath, profilesDirectoryName, '$id.yaml'),
      ).existsSync();
      if (url.isEmpty && !yamlExists) continue;

      final label = (row['label'] ?? '').toString().trim();
      final currentGroupName = row['current_group_name']?.toString();
      final ageSecretKey = row['age_secret_key']?.toString();

      DateTime? lastUpdateDate;
      final rawDate = row['last_update_date'];
      if (rawDate is int && rawDate > 0) {
        lastUpdateDate = DateTime.fromMillisecondsSinceEpoch(
          rawDate > 100000000000 ? rawDate : rawDate * 1000,
        );
      }

      final rawDuration = row['auto_update_duration_millis'];
      final autoUpdateDuration =
          rawDuration is int && rawDuration > 0
              ? Duration(milliseconds: rawDuration)
              : defaultUpdateDuration;

      SubscriptionInfo? subscriptionInfo;
      final rawSub = row['subscription_info'];
      if (rawSub is String && rawSub.trim().isNotEmpty) {
        try {
          final decoded = json.decode(rawSub);
          if (decoded is Map<String, dynamic>) {
            subscriptionInfo = SubscriptionInfo.fromJson(decoded);
          }
        } catch (_) {}
      }

      final selectedMap = <String, String>{};
      final rawSelected = row['selected_map'];
      if (rawSelected is String && rawSelected.trim().isNotEmpty) {
        try {
          final decoded = json.decode(rawSelected);
          if (decoded is Map) {
            for (final entry in decoded.entries) {
              if (entry.key != null && entry.value != null) {
                selectedMap[entry.key.toString()] = entry.value.toString();
              }
            }
          }
        } catch (_) {}
      }

      final unfoldSet = <String>{};
      final rawUnfold = row['unfold_set'];
      if (rawUnfold is String && rawUnfold.trim().isNotEmpty) {
        try {
          final decoded = json.decode(rawUnfold);
          if (decoded is List) {
            for (final item in decoded) {
              if (item != null) unfoldSet.add(item.toString());
            }
          }
        } catch (_) {}
      }

      final rawAutoUpdate = row['auto_update'];
      final autoUpdate = rawAutoUpdate is int ? rawAutoUpdate != 0 : true;
      final order = row['order'] is int ? row['order'] as int : rawId;

      indexed.add((
        order,
        Profile(
          id: id,
          label: label.isEmpty ? null : label,
          currentGroupName: currentGroupName,
          url: url,
          lastUpdateDate: lastUpdateDate,
          autoUpdateDuration: autoUpdateDuration,
          subscriptionInfo: subscriptionInfo,
          autoUpdate: autoUpdate,
          selectedMap: selectedMap,
          unfoldSet: unfoldSet,
          ageSecretKey: ageSecretKey,
        ),
      ));
    }

    if (indexed.isEmpty) return null;
    indexed.sort((a, b) => a.$1.compareTo(b.$1));
    final profiles = [for (final item in indexed) item.$2];

    String? currentProfileId;
    if (legacyConfigJson != null && legacyConfigJson.isNotEmpty) {
      try {
        final map = json.decode(legacyConfigJson);
        if (map is Map) {
          final rawCurrent = map['currentProfileId'];
          if (rawCurrent != null) {
            final candidate = rawCurrent.toString();
            if (profiles.any((p) => p.id == candidate)) {
              currentProfileId = candidate;
            }
          }
        }
      } catch (_) {}
    }
    currentProfileId ??= profiles.first.id;

    return FlClashMigrationResult(
      profiles: profiles,
      currentProfileId: currentProfileId,
    );
  } catch (e) {
    commonPrint.warn('FlClash migration skipped: $e', module: 'Migration');
    return null;
  }
}
