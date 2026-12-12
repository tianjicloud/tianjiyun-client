import 'package:fl_clash/core/residential.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/dashboard_lines.dart';

/// The lines page's group order: every selectable line group, with the
/// residential root placed after the AI groups and the saved order applied.
List<Group> businessLineGroups(List<Group> groups, List<String> customOrder) {
  final lineGroups = [
    for (final group in groups)
      if ((group.type == GroupType.Selector ||
              group.type == GroupType.URLTest) &&
          !isInternalLineGroup(group))
        group,
  ];
  final index = lineGroups.indexWhere(
    (group) => group.name == tianjiResidentialRootName,
  );
  if (index >= 0) {
    final residential = lineGroups.removeAt(index);
    var after = lineGroups.length - 1;
    for (var i = 0; i < lineGroups.length; i++) {
      final name = lineGroups[i].name.toLowerCase();
      if (name.contains('ai')) after = i;
    }
    lineGroups.insert((after + 1).clamp(0, lineGroups.length), residential);
  }
  if (customOrder.isEmpty) return lineGroups;
  final byName = {for (final group in lineGroups) group.name: group};
  final ordered = <Group>[];
  for (final name in customOrder) {
    final group = byName.remove(name);
    if (group != null) ordered.add(group);
  }
  ordered.addAll(byName.values);
  return ordered;
}

/// The line page's display of a node: the region code and the name without a
/// flag prefix or multiplier suffix.
({String? code, String name}) businessLineRegionOf(
  String raw,
  String? fallbackCode,
) {
  final coded = RegExp(r'^([A-Z]{2})\s*[·|—-]\s*(.+)$').firstMatch(raw);
  if (coded != null) {
    return (
      code: coded.group(1),
      name: _regionName(
        stripBusinessMultiplierSuffix(coded.group(2)!.trim()),
        raw,
      ),
    );
  }
  final runes = raw.runes.toList();
  var start = 0;
  while (start < runes.length &&
      (runes[start] == 0x20 || runes[start] == 0xA0)) {
    start++;
  }
  if (start + 1 < runes.length &&
      runes[start] >= 0x1F1E6 &&
      runes[start] <= 0x1F1FF &&
      runes[start + 1] >= 0x1F1E6 &&
      runes[start + 1] <= 0x1F1FF) {
    final code = String.fromCharCodes([
      runes[start] - 0x1F1E6 + 65,
      runes[start + 1] - 0x1F1E6 + 65,
    ]);
    return (
      code: code,
      name: _regionName(
        stripBusinessMultiplierSuffix(
          String.fromCharCodes(runes.skip(start + 2)).trim(),
        ),
        raw,
      ),
    );
  }
  return (
    code: fallbackCode,
    name: _regionName(stripBusinessMultiplierSuffix(raw.trim()), raw),
  );
}

/// A name that is not worth showing on its own falls back to the full one, so
/// a legacy code-and-number label never becomes a bare digit.
String _regionName(String candidate, String raw) {
  final name = candidate.trim();
  if (name.isEmpty || RegExp(r'^\d+$').hasMatch(name)) return raw.trim();
  return name;
}

/// A group's label on the line page: no leading flag, no multiplier suffix.
String businessLineGroupLabel(String name) {
  final runes = name.runes.toList();
  var start = 0;
  while (start < runes.length &&
      (runes[start] == 0x20 ||
          runes[start] == 0xA0 ||
          runes[start] == 0x00B7 ||
          (runes[start] >= 0x1F000 && runes[start] <= 0x1FAFF))) {
    start++;
  }
  return stripBusinessMultiplierSuffix(
    String.fromCharCodes(runes.skip(start)).trim(),
  );
}

String businessLineRateLabel(double rate) =>
    rate == rate.roundToDouble() ? rate.toStringAsFixed(0) : '$rate';
