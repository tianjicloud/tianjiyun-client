import 'package:setup_hooks/src/build_cache.dart';
import 'package:setup_hooks/src/go_builder.dart';
import 'package:setup_hooks/src/options.dart';
import 'package:setup_hooks/src/target.dart';
import 'package:test/test.dart';

void main() {
  GoBuilder builderWith(BuildConfig config) => GoBuilder(
    rootDir: '/tmp/root',
    config: config,
    cache: BuildCache(rootDir: '/tmp/root'),
    notice: BuildNotice(),
  );

  const config = BuildConfig(
    tags: 'with_gvisor',
    goLdflags: '-w -s',
    coreVersion: '1.2.3',
    coreDir: 'core',
    coreName: 'Core',
    outputDir: 'libclash',
    helperDir: 'services/helper',
    helperName: 'Helper',
  );

  test('go core is built with -trimpath to strip absolute build paths', () {
    final args = builderWith(config).buildArguments(Target.linuxAmd64);
    expect(args, contains('-trimpath'));
  });

  test('build arguments keep ldflags, tags and the main package', () {
    final args = builderWith(
      config,
    ).buildArguments(Target.linuxAmd64, outFile: '/tmp/out');
    expect(args.first, 'build');
    expect(
      args,
      contains(
        '-ldflags=-w -s '
        '-X github.com/metacubex/mihomo/constant.Version=1.2.3',
      ),
    );
    expect(args, contains('-tags=with_gvisor'));
    expect(args, containsAllInOrder(['-o', '/tmp/out']));
    expect(args.last, './cmd/core');
  });
}
