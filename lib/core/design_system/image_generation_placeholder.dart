import 'dart:math' as math;

import 'package:tdesign_flutter/tdesign_flutter.dart';

import 'motion_tokens.dart';

/// Media placeholder shown while an image-generation request is in flight.
///
/// Image providers do not expose a shared streaming progress protocol, so
/// [progress] is an estimated UI value owned by the feature controller. The
/// surrounding page must replace this widget with the generated image only
/// after the request succeeds.
class ImageGenerationPlaceholder extends StatefulWidget {
  const ImageGenerationPlaceholder({
    required this.progress,
    required this.semanticsLabel,
    this.borderRadius = 24,
    super.key,
  });

  final double progress;
  final String semanticsLabel;
  final double borderRadius;

  @override
  State<ImageGenerationPlaceholder> createState() =>
      _ImageGenerationPlaceholderState();
}

class _ImageGenerationPlaceholderState extends State<ImageGenerationPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _scanController;
  bool? _reduceMotion;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: MotionTokens.generationHighlightDuration,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MotionTokens.shouldReduce(context);
    if (_reduceMotion == reduceMotion) return;
    _reduceMotion = reduceMotion;
    if (reduceMotion) {
      _scanController.stop();
      _scanController.value = 0.5;
    } else {
      _scanController.repeat();
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final progress = widget.progress.clamp(0.0, 1.0);
    final reduceMotion = _reduceMotion ?? MotionTokens.shouldReduce(context);
    final palette = ImageGenerationPlaceholderPalette.resolve(context);

    return Semantics(
      container: true,
      label: widget.semanticsLabel,
      value: '${(progress * 100).round()}%',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final shortestSide = math.min(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            final compact = shortestSide < 220;
            final pillWidth = compact ? 74.0 : 84.0;
            final pillHeight = compact ? 38.0 : 42.0;
            final pillInset = compact ? 12.0 : 18.0;
            const dotSpacing = 12.0;

            return ClipRRect(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              child: DecoratedBox(
                key: const ValueKey('image-generation-placeholder-surface'),
                decoration: BoxDecoration(
                  color: palette.surface,
                  border: Border.all(color: palette.surfaceBorder),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    RepaintBoundary(
                      child: reduceMotion
                          ? CustomPaint(
                              key: const ValueKey(
                                'image-generation-placeholder-grid',
                              ),
                              painter: GenerationDotGridPainter(
                                spacing: dotSpacing,
                                color: palette.dotColor,
                                phase: 0.28,
                              ),
                            )
                          : AnimatedBuilder(
                              key: const ValueKey(
                                'image-generation-placeholder-rotation',
                              ),
                              animation: _scanController,
                              builder: (context, child) => CustomPaint(
                                key: const ValueKey(
                                  'image-generation-placeholder-grid',
                                ),
                                painter: GenerationDotGridPainter(
                                  spacing: dotSpacing,
                                  color: palette.dotColor,
                                  phase: _scanController.value,
                                ),
                              ),
                            ),
                    ),
                    PositionedDirectional(
                      end: pillInset,
                      bottom: pillInset,
                      child: _ProgressPill(
                        progress: progress,
                        width: pillWidth,
                        height: pillHeight,
                        backgroundColor: palette.progressPill,
                        borderColor: palette.progressPillBorder,
                        progressColor: palette.progressText,
                        reduceMotion: reduceMotion,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Theme-derived colors used by [ImageGenerationPlaceholder].
///
/// Light theme uses a near-white surface with dark dots. Dark theme uses a
/// near-black surface with light dots. TDesign semantic tokens provide the
/// base values so the placeholder follows application theme overrides.
class ImageGenerationPlaceholderPalette {
  const ImageGenerationPlaceholderPalette({
    required this.surface,
    required this.surfaceBorder,
    required this.dotColor,
    required this.progressPill,
    required this.progressPillBorder,
    required this.progressText,
  });

  factory ImageGenerationPlaceholderPalette.resolve(BuildContext context) {
    final tokens = context.tTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final dotColor = isDark ? tokens.textColorAnti : tokens.textColorPrimary;

    return ImageGenerationPlaceholderPalette(
      surface: tokens.bgColorContainer,
      surfaceBorder: dotColor.withValues(alpha: isDark ? 0.075 : 0.065),
      dotColor: dotColor,
      progressPill: isDark
          ? Color.lerp(tokens.bgColorPage, Colors.black, 0.34)!
          : Color.lerp(
              tokens.bgColorContainer,
              tokens.bgColorSecondaryContainer,
              0.72,
            )!,
      progressPillBorder: dotColor.withValues(alpha: isDark ? 0.10 : 0.075),
      progressText: tokens.textColorBrand,
    );
  }

  final Color surface;
  final Color surfaceBorder;
  final Color dotColor;
  final Color progressPill;
  final Color progressPillBorder;
  final Color progressText;
}

class _ProgressPill extends StatelessWidget {
  const _ProgressPill({
    required this.progress,
    required this.width,
    required this.height,
    required this.backgroundColor,
    required this.borderColor,
    required this.progressColor,
    required this.reduceMotion,
  });

  final double progress;
  final double width;
  final double height;
  final Color backgroundColor;
  final Color borderColor;
  final Color progressColor;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween<double>(begin: 0, end: progress),
    duration: reduceMotion
        ? Duration.zero
        : MotionTokens.generationPercentDuration,
    curve: Curves.easeOutCubic,
    builder: (context, animatedProgress, child) {
      final percent = (animatedProgress * 100).round();
      return Container(
        key: const ValueKey('image-generation-progress-pill'),
        width: width,
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor.withValues(alpha: 0.94),
          borderRadius: BorderRadius.circular(height / 2),
          border: Border.all(color: borderColor),
          boxShadow: const [
            BoxShadow(
              color: Color(0x29000000),
              blurRadius: 14,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: Text(
          '$percent%',
          maxLines: 1,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: progressColor,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      );
    },
  );
}

/// Paints one independent brightness value for each point in the dot matrix.
class GenerationDotGridPainter extends CustomPainter {
  const GenerationDotGridPainter({
    required this.spacing,
    required this.color,
    required this.phase,
  });

  final double spacing;
  final Color color;
  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final dotRadius = spacing < 12 ? 1.0 : 1.15;
    final offsetX = (size.width % spacing) / 2;
    final offsetY = (size.height % spacing) / 2;
    final center = Offset(size.width / 2, size.height / 2);
    final shortestSide = math.max(math.min(size.width, size.height), 1);
    final angle = phase * math.pi * 2;
    final focus = Offset(math.cos(angle) * 0.42, math.sin(angle) * 0.42);

    for (var y = offsetY; y <= size.height; y += spacing) {
      for (var x = offsetX; x <= size.width; x += spacing) {
        final normalized = Offset(
          (x - center.dx) / (shortestSide / 2),
          (y - center.dy) / (shortestSide / 2),
        );
        final distance = (normalized - focus).distance;
        final spotlight = math.exp(-4.35 * distance * distance);
        final dotAngle = math.atan2(normalized.dy, normalized.dx);
        final radialPosition = normalized.distance.clamp(0.0, 1.3).toDouble();
        final trailingArc =
            math.pow((math.cos(dotAngle - angle) + 1) / 2, 7).toDouble() *
            radialPosition /
            1.3;
        final opacity = (0.035 + (0.19 * spotlight) + (0.025 * trailingArc))
            .clamp(0.035, 0.235)
            .toDouble();
        paint.color = color.withValues(alpha: opacity);
        canvas.drawCircle(Offset(x, y), dotRadius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant GenerationDotGridPainter oldDelegate) =>
      oldDelegate.spacing != spacing ||
      oldDelegate.color != color ||
      oldDelegate.phase != phase;
}
