import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/macos_style.dart';
import 'package:fl_clash/widgets/business_navigation.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

List<NavigationItem> _items({required bool mobile}) => [
  NavigationItem(
    glyph: AppGlyphs.dashboard,
    label: PageLabel.dashboard,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    glyph: AppGlyphs.proxies,
    label: PageLabel.proxies,
    builder: (_) => const SizedBox.shrink(),
  ),
  NavigationItem(
    glyph: AppGlyphs.account,
    label: PageLabel.account,
    builder: (_) => const SizedBox.shrink(),
  ),
  if (!mobile)
    NavigationItem(
      glyph: AppGlyphs.tools,
      label: PageLabel.tools,
      builder: (_) => const SizedBox.shrink(),
    ),
];

/// The phone shell the app mounts around a business page: the page with the
/// real floating dock over it and the dock's bottom inset in scope.
Widget fidelityPhoneShell({
  required Widget child,
  PageLabel selected = PageLabel.proxies,
}) {
  final items = _items(mobile: true);
  return Builder(
    builder: (context) => Stack(
      children: [
        Positioned.fill(
          child: BottomInsetScope(
            inset: BusinessNavigationDock.insetOf(context),
            child: child,
          ),
        ),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 0,
          child: BusinessNavigationDock(
            items: items,
            selectedIndex: items.indexWhere((item) => item.label == selected),
            onSelected: (_) {},
          ),
        ),
      ],
    ),
  );
}

/// The desktop shell: the real expanded business sidebar beside the page, and
/// on Windows the caption row the window header leaves above both.
Widget fidelityDesktopShell({
  required Widget child,
  required bool macOS,
  PageLabel selected = PageLabel.proxies,
}) {
  final items = _items(mobile: false);
  final sidebar = BusinessNavigationSidebar(
    items: items,
    currentIndex: items.indexWhere((item) => item.label == selected),
    expanded: true,
    onSelected: (_) {},
    windowControls: macOS ? const Size(78, 32) : Size.zero,
  );
  final body = Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (macOS)
        // The vibrancy the window gives the transparent sidebar, and the
        // traffic lights over it.
        Builder(
          builder: (context) => ColoredBox(
            color: context.colorScheme.chromeSurface,
            child: Stack(children: [sidebar, const _TrafficLights()]),
          ),
        )
      else
        sidebar,
      Expanded(child: child),
    ],
  );
  if (macOS) return MacOSStyle(enabled: true, child: body);
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const _WindowCaption(),
      Expanded(child: body),
    ],
  );
}

class _TrafficLights extends StatelessWidget {
  const _TrafficLights();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16, top: 15),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 8,
        children: [
          for (final color in const [
            Color(0xFFFF5F57),
            Color(0xFFFEBC2E),
            Color(0xFF28C840),
          ])
            SizedBox.square(
              dimension: 12,
              child: DecoratedBox(
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
        ],
      ),
    );
  }
}

/// The Windows caption: the app name and the three caption buttons.
class _WindowCaption extends StatelessWidget {
  const _WindowCaption();

  @override
  Widget build(BuildContext context) {
    final color = context.colorScheme.onSurface;
    return SizedBox(
      height: 32,
      child: Row(
        children: [
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              '天机云',
              style: AppTextStyle.custom(
                context,
                size: 12,
                leading: 16,
              ).copyWith(color: color),
            ),
          ),
          for (final kind in _CaptionKind.values)
            SizedBox(
              width: 46,
              height: 32,
              child: CustomPaint(painter: _CaptionPainter(kind, color)),
            ),
        ],
      ),
    );
  }
}

enum _CaptionKind { minimize, maximize, close }

class _CaptionPainter extends CustomPainter {
  const _CaptionPainter(this.kind, this.color);

  final _CaptionKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final center = size.center(Offset.zero);
    switch (kind) {
      case _CaptionKind.minimize:
        canvas.drawLine(
          center + const Offset(-5, 0),
          center + const Offset(5, 0),
          paint,
        );
      case _CaptionKind.maximize:
        canvas.drawRect(
          Rect.fromCenter(center: center, width: 10, height: 10),
          paint,
        );
      case _CaptionKind.close:
        canvas.drawLine(
          center + const Offset(-5, -5),
          center + const Offset(5, 5),
          paint,
        );
        canvas.drawLine(
          center + const Offset(-5, 5),
          center + const Offset(5, -5),
          paint,
        );
    }
  }

  @override
  bool shouldRepaint(_CaptionPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

/// A subscription profile the sidebar's summary card can show: [daysLeft] days
/// of validity and [used] of the quota spent.
Profile fidelitySubscriptionProfile(
  Profile profile, {
  int daysLeft = 386,
  double used = 0.23,
}) {
  const total = 1000 * 1024 * 1024 * 1024;
  return profile.copyWith(
    subscriptionInfo: SubscriptionInfo(
      download: (total * used).round(),
      total: total,
      expire:
          DateTime.now()
              .add(Duration(days: daysLeft, hours: 12))
              .millisecondsSinceEpoch ~/
          1000,
    ),
  );
}
