import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';
import 'package:path/path.dart';

/// Every [CoreHandlerInterface] method passes through unless redeclared here.
extension type CoreController._(CoreHandlerInterface _interface)
    implements CoreHandlerInterface {
  static CoreController? _instance;

  factory CoreController() {
    return _instance ??= CoreController._(
      system.isAndroid ? coreLib! : coreService!,
    );
  }

  @visibleForTesting
  factory CoreController.test(CoreHandlerInterface interface) {
    return _instance = CoreController._(interface);
  }

  @visibleForTesting
  CoreController.scoped(this._interface);

  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  static Future<void> ensureHomeDir() async {
    final homePath = await appPath.homeDirPath;
    final homeDir = Directory(homePath);
    final isExists = await homeDir.exists();
    if (!isExists) {
      await homeDir.create(recursive: true);
    }
    await system.grantHomeDirAccess(homePath);
  }

  static Future<void> initGeo() async {
    final homePath = await appPath.homeDirPath;
    const geoFileNameList = [MMDB, GEOIP, GEOSITE, ASN];
    try {
      await Future.wait(
        geoFileNameList.map((geoFileName) async {
          final geoFile = File(join(homePath, geoFileName));
          if (await geoFile.exists()) {
            return;
          }
          final asset = 'assets/data/$geoFileName';
          // rootBundle inflates the asset on the platform thread, which Android
          // shares with the UI: the four files stall frames for over 100 ms.
          if (app case final app?) {
            await app.extractAsset(asset, geoFile.path);
            return;
          }
          final data = await rootBundle.load(asset);
          final List<int> bytes = data.buffer.asUint8List();
          await geoFile.writeAsBytes(bytes, flush: true);
        }),
      );
    } catch (e) {
      commonPrint.log(
        'Failed to initialize geo data: $e',
        logLevel: LogLevel.error,
      );
      rethrow;
    }
  }

  Future<void> init(int version) async {
    await ensureHomeDir();
    await initGeo();
    final homeDirPath = await appPath.homeDirPath;
    await _interface.init(InitParams(homeDir: homeDirPath, version: version));
  }

  /// An age-encrypted config is rewritten in place into its plaintext, and a
  /// share-link list into a config of its proxies.
  Future<String?> validateProfile(
    String path, [
    String ageSecretKey = '',
  ]) async {
    final file = File(path);
    if (await file.isAgeEncrypted) {
      if (ageSecretKey.isEmpty) {
        throw const AgeSecretKeyRequiredException();
      }
      await file.safeWriteAsString(
        await _interface.decryptConfig(path, ageSecretKey),
      );
    }
    final issue = await _validateConfigWithRetry(path);
    if (issue == null) {
      return null;
    }
    final List<Map<String, dynamic>> proxies;
    try {
      proxies = await _interface.convertProxies(path);
    } on Exception {
      return issue;
    }
    if (proxies.isEmpty) {
      return issue;
    }
    await file.safeWriteAsString(await encodeYamlTask({'proxies': proxies}));
    return _validateConfigWithRetry(path);
  }

  Future<String?> _validateConfigWithRetry(String path) async {
    try {
      return await _interface.validateConfig(path);
    } catch (error) {
      final transient =
          error is TimeoutException ||
          (error is CoreMethodException && error.isCoreUnavailable);
      if (!transient) rethrow;
      await Future<void>.delayed(const Duration(milliseconds: 800));
      return _interface.validateConfig(path);
    }
  }

  Future<Map<int, String>> validateProxies(List<Map<String, dynamic>> proxies) {
    if (proxies.isEmpty) {
      return Future.value(const {});
    }
    return _interface.validateProxies(proxies);
  }

  Future<Map<int, String>> validateFilters(List<String> filters) {
    if (filters.isEmpty) {
      return Future.value(const {});
    }
    return _interface.validateFilters(filters);
  }

  Future<List<String>> encodeShareLinks(List<Map<String, dynamic>> proxies) {
    if (proxies.isEmpty) {
      return Future.value(const []);
    }
    return _interface.encodeShareLinks(proxies);
  }

  Future<List<List<Map<String, dynamic>>>> decodeShareLinks(
    List<String> lines,
  ) {
    if (lines.isEmpty) {
      return Future.value(const []);
    }
    return _interface.decodeShareLinks(lines);
  }

  Future<String?> validateConfigWithData(List<int> data) async {
    final path = await appPath.tempFilePath;
    final file = File(path);
    await file.safeWriteAsBytes(data);
    try {
      return await _interface.validateConfig(path);
    } finally {
      await file.safeDelete();
    }
  }

  Future<void> setDeviceAuth({
    required String certChainPem,
    String? privateKey,
    String? keyAlias,
    bool resetBackoff = false,
  }) {
    return _interface.setDeviceAuth(
      certChainPem: certChainPem,
      privateKey: privateKey,
      keyAlias: keyAlias,
      resetBackoff: resetBackoff,
    );
  }

  Future<bool> deviceAuthUnavailable() => _interface.deviceAuthUnavailable();

  Future<void> setupConfig({
    required SetupParams params,
    Future<void> Function()? preloadInvoke,
  }) async {
    if (preloadInvoke == null) {
      return _interface.setupConfig(params);
    }
    await (_interface.setupConfig(params), preloadInvoke()).wait;
  }

  Future<List<Group>> getProxiesGroups({
    required ProxiesSortType sortType,
    required DelayMap delayMap,
    required Map<String, String> selectedMap,
    required String defaultTestUrl,
  }) async {
    final proxiesData = await _interface.getProxies();
    return toGroupsTask(
      ComputeGroupsState(
        proxiesData: proxiesData,
        sortType: sortType,
        delayMap: delayMap,
        selectedMap: selectedMap,
        defaultTestUrl: defaultTestUrl,
      ),
    );
  }

  Future<Map<String, dynamic>> readConfig(int id, {bool sealed = false}) async {
    final path = sealed
        ? await appPath.getSealedProfilePath(id.toString())
        : await appPath.getProfilePath(id.toString());
    final data = await _interface.readConfig(path);
    data['rules'] = data['rule'];
    data.remove('rule');
    return data;
  }

  Future<Map<String, dynamic>> getProfileOutbounds(
    int id, {
    bool sealed = false,
  }) async {
    final path = sealed
        ? await appPath.getSealedProfilePath(id.toString())
        : await appPath.getProfilePath(id.toString());
    return _interface.getProfileOutbounds(path);
  }

  Future<String> buildProfile(SetupBase base) async {
    return readSpilledText(await _interface.buildProfile(base));
  }

  Future<Map<String, dynamic>> getProfileSkeleton(int id) async {
    final path = await appPath.getSealedProfilePath(id.toString());
    final content = await _interface.getProfileSkeleton(path);
    if (content.trim().isEmpty) return {};
    final document = loadPlainYaml(content);
    if (document is! Map) {
      throw const MessageException(
        'the Core returned an invalid profile skeleton',
      );
    }
    return Map<String, dynamic>.from(document);
  }

  Future<({ProfileBase base, String path})> getProfileBase(
    int id, {
    bool sealed = false,
  }) async {
    final path = sealed
        ? await appPath.getSealedProfilePath(id.toString())
        : await appPath.getProfilePath(id.toString());
    final base = await _interface.getProfileBase(path);
    final config = Map<String, dynamic>.from(base.config)..remove('rule');
    return (base: base.copyWith(config: config), path: path);
  }

  Future<void> setSealedCacheKey(Uint8List key) =>
      _interface.setSealedCacheKey(key);

  Future<SealedBeginResult> sealedBegin() => _interface.sealedBegin();

  Future<SealedOpenResult> sealedOpen(SealedOpenParams params) =>
      _interface.sealedOpen(params);
}

final coreController = CoreController();
