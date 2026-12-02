import 'package:material_ui/material_ui.dart';
import 'package:pay_rent/core/motion/motion.dart';
import 'package:pay_rent/features/welcome/presentation/widgets/app_logo.dart';

/// "Light in the window", the first-launch entrance of the welcome screen
/// (docs/DESIGN.md, Motion).
///
/// It picks up from the system splash (the launcher icon on `primary`):
/// dusk falls, the window lights up warm and the drum ticks over, the light
/// floods the screen and becomes the app's surface, the logo settles into
/// its place and the content comes in. About 1.6 s; a tap skips to the end
/// and the buttons work from the start. With animations turned off in the
/// system the splash just fades into the finished screen.
///
/// [child] holds an [IntroLogoSlot] where the logo ends up, and wraps its
/// items in [IntroItem] to come in one after another.
class WelcomeIntro extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  static const duration = Duration(milliseconds: 1600);

  /// Fade of the splash when animations are turned off.
  static const reducedDuration = Duration(milliseconds: 250);

  @override
  State<WelcomeIntro> createState() => _WelcomeIntroState();
}

/// Dusk over the splash background, before the window lights up.
const _dusk = Color(0xFF0E3A31);

class _WelcomeIntroState extends State<WelcomeIntro>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: WelcomeIntro.duration,
  );
  final GlobalKey _stackKey = GlobalKey();
  final GlobalKey _slotKey = GlobalKey();
  var _reduced = false;
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduced = Motion.reduced(context);
    if (_reduced) _controller.duration = WelcomeIntro.reducedDuration;
    _controller
      ..addStatusListener((status) {
        if (status.isCompleted) setState(() {});
      })
      ..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _skip() {
    if (_controller.isAnimating) _controller.value = 1;
  }

  /// The logo slot's rect in the stack, once both are laid out.
  Rect? _slotRect() {
    final slot = _slotKey.currentContext?.findRenderObject();
    final stack = _stackKey.currentContext?.findRenderObject();
    if (slot is! RenderBox || stack is! RenderBox) return null;
    if (!slot.hasSize || !stack.hasSize) return null;
    final topLeft = stack.globalToLocal(slot.localToGlobal(Offset.zero));
    return topLeft & slot.size;
  }

  Widget _layer({required bool background}) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => _Scene(
        t: _controller.value,
        slot: _slotRect(),
        surface: Theme.of(context).colorScheme.surface,
        background: background,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final done = _controller.isCompleted;
    final content = _IntroScope(
      progress: _reduced || done
          ? const AlwaysStoppedAnimation(1)
          : _controller,
      slotKey: _slotKey,
      showLogo: done || _reduced,
      child: widget.child,
    );
    if (done) return content;
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _skip(),
      child: Stack(
        key: _stackKey,
        fit: StackFit.expand,
        children: [
          // Dusk and the flood of light go under the content, the logo
          // over it, so the content can come in while the light settles.
          if (!_reduced) _layer(background: true),
          content,
          if (_reduced)
            IgnorePointer(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) =>
                    _ReducedSplash(progress: _controller.value),
              ),
            )
          else
            _layer(background: false),
        ],
      ),
    );
  }
}

/// The splash, still, fading out.
class _ReducedSplash extends StatelessWidget {
  const new({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) => Opacity(
    opacity: 1 - progress,
    child: const ColoredBox(
      color: LogoColors.tile,
      child: CustomPaint(
        painter: AppLogoPainter(unit: AppLogoPainter.splashUnit),
        size: Size.infinite,
      ),
    ),
  );
}

/// One frame of the full entrance at [t] (0 to 1): the sky and the light
/// when [background], otherwise the logo.
class _Scene extends StatelessWidget {
  const new({
    required this.t,
    required this.slot,
    required this.surface,
    required this.background,
  });

  final double t;
  final bool background;
  final Rect? slot;
  final Color surface;

  static double _phase(double t, double begin, double end, [Curve? curve]) {
    final x = ((t - begin) / (end - begin)).clamp(0.0, 1.0);
    return (curve ?? Motion.standard).transform(x);
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = constraints.biggest;
      final center = size.center(Offset.zero);
      final dusk = _phase(t, 0, 0.25);
      final glow = _phase(t, 0.25, 0.5, Motion.emphasizedDecelerate);
      final roll = _phase(t, 0.28, 0.72);
      final flood = _phase(t, 0.56, 0.875);
      final settle = _phase(t, 0.59, 0.875);
      // The tile comes in late, once the logo is nearly its final size.
      final tileIn = _phase(t, 0.62, 0.8);

      final target =
          slot ?? Rect.fromCenter(center: center, width: 112, height: 112);
      final logoCenter = Offset.lerp(center, target.center, settle)!;
      final unit = _lerp(
        AppLogoPainter.splashUnit,
        target.width / AppLogoPainter.tileUnits,
        settle,
      );
      final tile = target.width * _lerp(240 / 112, 1, settle);
      // The window sits a little below the middle of the artwork.
      final window = logoCenter + Offset(0, 9.5 * unit);

      if (background) {
        return Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: Color.lerp(LogoColors.tile, _dusk, dusk)!),
            // The warm light from the window spreads into the app's surface.
            CustomPaint(
              painter: _FloodPainter(
                center: window,
                radius: coverRadius(size) * flood,
                color: surface,
                warmth: 0.12 * (1 - _phase(t, 0.85, 1)),
              ),
            ),
          ],
        );
      }
      return Stack(
        children: [
          Positioned(
            left: logoCenter.dx - tile / 2,
            top: logoCenter.dy - tile / 2,
            width: tile,
            height: tile,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: LogoColors.tile.withValues(alpha: tileIn),
                borderRadius: BorderRadius.circular(tile / 4),
              ),
              child: CustomPaint(
                painter: AppLogoPainter(
                  unit: unit,
                  roll: roll,
                  glow: glow * (1 - settle * 0.85),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );

  static double _lerp(double a, double b, double t) => a + (b - a) * t;
}

class _FloodPainter extends CustomPainter {
  const new({
    required this.center,
    required this.radius,
    required this.color,
    required this.warmth,
  });

  final Offset center;
  final double radius;
  final Color color;

  /// How much of the window's warm light tints the middle, 0 to 1.
  final double warmth;

  @override
  void paint(Canvas canvas, Size size) {
    if (radius <= 0) return;
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = RadialGradient(
          colors: [Color.lerp(color, LogoColors.warm, warmth)!, color],
          stops: const [0, 0.6],
        ).createShader(Rect.fromCircle(center: center, radius: radius)),
    );
  }

  @override
  bool shouldRepaint(_FloodPainter old) =>
      old.center != center ||
      old.radius != radius ||
      old.color != color ||
      old.warmth != warmth;
}

class _IntroScope extends InheritedWidget {
  const new({
    required this.progress,
    required this.slotKey,
    required this.showLogo,
    required super.child,
  });

  final Animation<double> progress;
  final GlobalKey slotKey;
  final bool showLogo;

  static _IntroScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_IntroScope>();

  @override
  bool updateShouldNotify(_IntroScope old) =>
      old.progress != progress || old.showLogo != showLogo;
}

/// Where the logo lands. Empty while the entrance draws the logo on top.
class IntroLogoSlot extends StatelessWidget {
  const new({this.size = 112, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scope = _IntroScope.of(context);
    return SizedBox.square(
      key: scope?.slotKey,
      dimension: size,
      child: scope == null || scope.showLogo ? AppLogo(size: size) : null,
    );
  }
}

/// A piece of the welcome screen that fades in and rises 12 px after the
/// light has filled the screen, [index] steps of about 50 ms after the
/// first (the fifth and later come in together).
class IntroItem extends StatelessWidget {
  const new({required this.index, required this.child, super.key});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scope = _IntroScope.of(context);
    if (scope == null) return child;
    return AnimatedBuilder(
      animation: scope.progress,
      builder: (context, child) {
        // Capped so the last items still finish with the entrance.
        final begin = 0.69 + index.clamp(0, 4) * 0.03;
        final x = ((scope.progress.value - begin) / 0.19).clamp(0.0, 1.0);
        final y = Motion.emphasizedDecelerate.transform(x);
        return Opacity(
          opacity: y,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - y)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
