import 'package:fl_clash/views/proxies/business_line_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('region names keep real node labels and their country codes', () {
    expect(businessLineRegionOf('🇺🇸 洛杉矶住宅', null), (
      code: 'US',
      name: '洛杉矶住宅',
    ));
    expect(businessLineRegionOf('🇺🇸 美国 · 02', null), (
      code: 'US',
      name: '美国 · 02',
    ));
    expect(businessLineRegionOf('🇯🇵 东京 · 10', null), (
      code: 'JP',
      name: '东京 · 10',
    ));
    expect(businessLineRegionOf('🇭🇰 香港 · 06', null), (
      code: 'HK',
      name: '香港 · 06',
    ));
    expect(businessLineRegionOf('🇯🇵 东京家宽 · 04', null), (
      code: 'JP',
      name: '东京家宽 · 04',
    ));
    expect(businessLineRegionOf('🇯🇵 大阪家宽', null), (code: 'JP', name: '大阪家宽'));
  });

  test('a legacy code and number never leaves a bare digit', () {
    expect(businessLineRegionOf('US - 1', null), (code: 'US', name: 'US - 1'));
    expect(businessLineRegionOf('JP - 02', null).name, isNot('02'));
  });
}
