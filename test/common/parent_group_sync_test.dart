import 'package:bett_box/controller.dart';
import 'package:bett_box/enum/enum.dart';
import 'package:bett_box/models/common.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const globalGroup = Group(
    name: 'GLOBAL',
    type: GroupType.Selector,
    all: [
      Proxy(name: 'Proxy', type: 'Selector'),
      Proxy(name: 'HK', type: 'URLTest'),
      Proxy(name: 'OpenAI', type: 'Selector'),
    ],
  );
  const primarySelector = Group(
    name: 'Proxy',
    type: GroupType.Selector,
    all: [
      Proxy(name: 'HK', type: 'URLTest'),
      Proxy(name: 'JP', type: 'Selector'),
      Proxy(name: 'DirectNode', type: 'Shadowsocks'),
    ],
  );
  const childUrlTest = Group(
    name: 'HK',
    type: GroupType.URLTest,
    all: [Proxy(name: 'HK-01', type: 'Shadowsocks')],
  );
  const childSelector = Group(
    name: 'JP',
    type: GroupType.Selector,
    all: [Proxy(name: 'JP-01', type: 'Shadowsocks')],
  );
  const splitRoutingGroup = Group(
    name: 'OpenAI',
    type: GroupType.Selector,
    all: [Proxy(name: 'US-01', type: 'Shadowsocks')],
  );

  const groups = [
    globalGroup,
    primarySelector,
    childUrlTest,
    childSelector,
    splitRoutingGroup,
  ];

  test('child group inside primary selector switches parent', () {
    final selected = {'Proxy': 'HK'};

    expect(
      findParentSelectorGroupToSync(
        groups: groups,
        groupName: 'JP',
        currentSelection: (name) => selected[name],
      ),
      'Proxy',
    );
    expect(
      findParentSelectorGroupToSync(
        groups: groups,
        groupName: 'HK',
        currentSelection: (name) => selected[name],
      ),
      isNull,
    );
  });

  test('dedicated split-routing group not in primary selector does not touch parent', () {
    final selected = {'Proxy': 'HK'};

    expect(
      findParentSelectorGroupToSync(
        groups: groups,
        groupName: 'OpenAI',
        currentSelection: (name) => selected[name],
      ),
      isNull,
    );
  });

  test('selecting directly in primary selector does nothing extra', () {
    final selected = {'Proxy': 'HK', 'JP': 'Proxy'};

    expect(
      findParentSelectorGroupToSync(
        groups: groups,
        groupName: 'Proxy',
        currentSelection: (name) => selected[name],
      ),
      isNull,
    );
  });
}
