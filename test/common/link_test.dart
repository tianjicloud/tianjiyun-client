import 'dart:async';

import 'package:fl_clash/common/link.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late StreamController<Uri> links;
  late List<String> received;

  setUp(() {
    links = StreamController<Uri>.broadcast();
    received = [];
    linkManager.uriLinkStream = () => links.stream;
  });

  tearDown(() async {
    linkManager.destroy();
    await links.close();
  });

  Future<void> listen() async {
    await linkManager.initAppLinksListen(received.add);
  }

  Future<void> emit(String uri) async {
    links.add(Uri.parse(uri));
    await Future<void>.delayed(Duration.zero);
  }

  test('LinkManager is a singleton', () {
    expect(LinkManager(), same(linkManager));
  });

  test('an install-config link reports its url', () async {
    await listen();

    await emit('tianji://install-config?url=https://example.com/a.yaml');

    expect(received, ['https://example.com/a.yaml']);
  });

  test('an install-config link without a url is ignored', () async {
    await listen();

    await emit('tianji://install-config');

    expect(received, isEmpty);
  });

  test('an install-config link with a blank url is ignored', () async {
    await listen();

    await emit('tianji://install-config?url=');
    await emit('tianji://install-config?url=%20');

    expect(received, isEmpty);
  });

  test('a link for another host is ignored', () async {
    await listen();

    await emit('tianji://open-profile?url=https://example.com/a.yaml');

    expect(received, isEmpty);
  });

  test('listening again replaces the previous subscription', () async {
    await listen();
    final first = linkManager.subscription;

    await listen();

    expect(linkManager.subscription, isNot(same(first)));

    await emit('tianji://install-config?url=https://example.com/a.yaml');

    expect(received, ['https://example.com/a.yaml']);
  });

  test(
    'a seeded launch argument is delivered once a listener attaches',
    () async {
      linkManager.seedInitialLink([
        '--verbose',
        'tianji://install-config?url=https://example.com/a.yaml',
      ]);

      expect(received, isEmpty);

      await listen();

      expect(received, ['https://example.com/a.yaml']);

      await listen();

      expect(received, ['https://example.com/a.yaml']);
    },
  );

  test('launch arguments without a known scheme are ignored', () async {
    linkManager.seedInitialLink(['https://example.com/a.yaml', 'not a uri']);

    await listen();

    expect(received, isEmpty);
  });

  test('destroy stops delivery and is safe to repeat', () async {
    await listen();

    linkManager.destroy();
    linkManager.destroy();
    await emit('tianji://install-config?url=https://example.com/a.yaml');

    expect(linkManager.subscription, isNull);
    expect(received, isEmpty);
  });

  group('profileUrlFromQrCodes', () {
    test('turns a typed binding code into a bind link', () {
      expect(
        profileUrlFromQrCodes([' k7m2-qx9p\n']),
        'tianji://bind?code=K7M2QX9P',
      );
    });

    test('normalizes the code of a scanned bind link', () {
      expect(
        profileUrlFromQrCodes(['tianji://bind?code=a1b2-c3d4']),
        'tianji://bind?code=A1B2C3D4',
      );
    });

    test('rejects subscription and share links', () {
      expect(
        profileUrlFromQrCodes([
          null,
          '',
          'plain text',
          'https://example.com/sub?token=1',
          'clash://install-config?url=https%3A%2F%2Fexample.com%2Fa.yaml',
          'tianji://install-config?url=https://example.com/a.yaml',
          'vmess://eyJhZGQiOiIxLjIuMy40In0=',
          'tianji://bind',
        ]),
        isNull,
      );
    });

    test('returns the first code that carries a binding code', () {
      expect(
        profileUrlFromQrCodes([
          'https://example.com/sub',
          'tianji://bind?code=B1B2C3D4',
          'C1B2C3D4',
        ]),
        'tianji://bind?code=B1B2C3D4',
      );
    });
  });
}
