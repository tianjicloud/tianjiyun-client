import 'dart:io';

import 'proxy_command.dart';

class MacosProxy {
  final ProxyCommandRunner _commandRunner;

  MacosProxy({required ProxyCommandRunner commandRunner})
    : _commandRunner = commandRunner;

  Future<bool> start(int port, List<String> bypassDomain) async {
    final services = await _networkServices();
    return _commandRunner.run(
      services.expand(
        (service) => MacosProxyCommands.buildStart(service, port, bypassDomain),
      ),
    );
  }

  Future<bool> stop() async {
    final services = await _networkServices();
    return _commandRunner.run(services.expand(MacosProxyCommands.buildStop));
  }

  /// Turns off each HTTP, HTTPS and SOCKS proxy that points at a loopback
  /// port nothing listens on, the state a killed proxy app leaves behind.
  /// Proxies elsewhere, and ones whose port answers, are left alone.
  Future<List<String>> clearStale(ProxyPortProbe isListening) async {
    final cleared = <String>[];
    final listening = <int, bool>{};
    for (final service in await _networkServices()) {
      for (final kind in MacosProxyCommands.kinds) {
        final ProcessResult result;
        try {
          result = await _commandRunner.process('/usr/sbin/networksetup', [
            '-get${kind}proxy',
            service,
          ]);
        } on ProcessException {
          continue;
        }
        if (result.exitCode != 0) {
          continue;
        }
        final setting = MacosProxyCommands.parseProxySetting(
          result.stdout.toString(),
        );
        if (setting == null ||
            !setting.enabled ||
            !isLoopbackProxyHost(setting.host)) {
          continue;
        }
        final alive = listening[setting.port] ??= await isListening(
          setting.port,
        );
        if (alive) {
          continue;
        }
        if (await _commandRunner.run([
          ProxyCommand('/usr/sbin/networksetup', [
            '-set${kind}proxystate',
            service,
            'off',
          ]),
        ])) {
          cleared.add('$service $kind ${setting.host}:${setting.port}');
        }
      }
    }
    return cleared;
  }

  Future<List<String>> _networkServices() async {
    try {
      final result = await _commandRunner.process('/usr/sbin/networksetup', [
        '-listallnetworkservices',
      ]);
      if (result.exitCode != 0) {
        return [];
      }
      return MacosProxyCommands.parseNetworkServices(result.stdout.toString());
    } on ProcessException {
      return [];
    }
  }
}

class MacosProxySetting {
  final bool enabled;
  final String host;
  final int port;

  const MacosProxySetting({
    required this.enabled,
    required this.host,
    required this.port,
  });
}

class MacosProxyCommands {
  /// The proxy kinds in `networksetup -get<kind>proxy` and `-set<kind>proxystate`.
  static const kinds = ['web', 'secureweb', 'socksfirewall'];

  /// Reads `networksetup -getwebproxy` output; null when it has no port.
  static MacosProxySetting? parseProxySetting(String stdout) {
    String? value(String key) {
      for (final line in stdout.split('\n')) {
        final index = line.indexOf(':');
        if (index > 0 && line.substring(0, index).trim() == key) {
          return line.substring(index + 1).trim();
        }
      }
      return null;
    }

    final port = int.tryParse(value('Port') ?? '');
    if (port == null || port < 1 || port > 65535) {
      return null;
    }
    return MacosProxySetting(
      enabled: value('Enabled')?.toLowerCase() == 'yes',
      host: value('Server') ?? '',
      port: port,
    );
  }

  static List<ProxyCommand> buildStart(
    String service,
    int port,
    List<String> bypassDomain,
  ) {
    return [
      ProxyCommand('/usr/sbin/networksetup', [
        '-setwebproxy',
        service,
        proxyHost,
        '$port',
      ]),
      ProxyCommand('/usr/sbin/networksetup', [
        '-setsecurewebproxy',
        service,
        proxyHost,
        '$port',
      ]),
      ProxyCommand('/usr/sbin/networksetup', [
        '-setsocksfirewallproxy',
        service,
        proxyHost,
        '$port',
      ]),
      buildProxyBypass(service, bypassDomain),
      ProxyCommand('/usr/sbin/networksetup', [
        '-setwebproxystate',
        service,
        'on',
      ]),
      ProxyCommand('/usr/sbin/networksetup', [
        '-setsecurewebproxystate',
        service,
        'on',
      ]),
      ProxyCommand('/usr/sbin/networksetup', [
        '-setsocksfirewallproxystate',
        service,
        'on',
      ]),
    ];
  }

  static List<ProxyCommand> buildStop(String service) {
    return [
      ProxyCommand('/usr/sbin/networksetup', [
        '-setautoproxystate',
        service,
        'off',
      ]),
      ProxyCommand('/usr/sbin/networksetup', [
        '-setwebproxystate',
        service,
        'off',
      ]),
      ProxyCommand('/usr/sbin/networksetup', [
        '-setsecurewebproxystate',
        service,
        'off',
      ]),
      ProxyCommand('/usr/sbin/networksetup', [
        '-setsocksfirewallproxystate',
        service,
        'off',
      ]),
      buildProxyBypass(service, const []),
    ];
  }

  static ProxyCommand buildProxyBypass(
    String service,
    List<String> bypassDomain,
  ) {
    return ProxyCommand('/usr/sbin/networksetup', [
      '-setproxybypassdomains',
      service,
      if (bypassDomain.isEmpty) 'Empty' else ...bypassDomain,
    ]);
  }

  static List<String> parseNetworkServices(String stdout) {
    return stdout
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .where((line) => !line.startsWith('*'))
        .where((line) => !line.startsWith('An asterisk '))
        .toList();
  }
}
