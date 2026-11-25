import 'package:flutter_test/flutter_test.dart';
import 'package:posewear/core/design_system/image_generation_placeholder.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows the dot matrix and percentage generation placeholder', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(240, 240));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: TThemeBuilder.light(TThemeData.defaultData()),
        home: const Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: 220,
              child: ImageGenerationPlaceholder(
                progress: 0.25,
                semanticsLabel: '图像生成预估进度',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(
      find.byKey(
        const ValueKey('image-generation-placeholder-grid'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(
        const ValueKey('image-generation-progress-pill'),
        skipOffstage: false,
      ),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('image-generation-placeholder-rotation')),
      findsOneWidget,
    );
    expect(find.text('25%'), findsOneWidget);
    expect(find.bySemanticsLabel('图像生成预估进度'), findsOneWidget);
    final palette = ImageGenerationPlaceholderPalette.resolve(
      tester.element(find.byType(ImageGenerationPlaceholder)),
    );
    expect(palette.surface.computeLuminance(), greaterThan(0.8));
    expect(palette.dotColor.computeLuminance(), lessThan(0.1));
    final surface = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('image-generation-placeholder-surface')),
    );
    expect((surface.decoration as BoxDecoration).color, palette.surface);
    final grid = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('image-generation-placeholder-grid')),
    );
    expect((grid.painter! as GenerationDotGridPainter).color, palette.dotColor);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses a dark surface and light dots in dark theme', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(240, 240));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: TThemeBuilder.dark(TThemeData.defaultData()),
        home: const Scaffold(
          body: Center(
            child: SizedBox.square(
              dimension: 220,
              child: ImageGenerationPlaceholder(
                progress: 0.41,
                semanticsLabel: '图像生成预估进度',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    final palette = ImageGenerationPlaceholderPalette.resolve(
      tester.element(find.byType(ImageGenerationPlaceholder)),
    );
    expect(palette.surface.computeLuminance(), lessThan(0.1));
    expect(palette.dotColor.computeLuminance(), greaterThan(0.8));
    final surface = tester.widget<DecoratedBox>(
      find.byKey(const ValueKey('image-generation-placeholder-surface')),
    );
    expect((surface.decoration as BoxDecoration).color, palette.surface);
    final grid = tester.widget<CustomPaint>(
      find.byKey(const ValueKey('image-generation-placeholder-grid')),
    );
    expect((grid.painter! as GenerationDotGridPainter).color, palette.dotColor);
    final pill = tester.widget<Container>(
      find.byKey(const ValueKey('image-generation-progress-pill')),
    );
    expect(
      (pill.decoration! as BoxDecoration).color,
      palette.progressPill.withValues(alpha: 0.94),
    );
    expect(find.text('41%'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('freezes the rotating highlight when reduced motion is enabled', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: TThemeBuilder.light(TThemeData.defaultData()),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: const Scaffold(
            body: Padding(
              padding: EdgeInsets.all(16),
              child: ImageGenerationPlaceholder(
                progress: 0.41,
                semanticsLabel: '图像生成预估进度',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('41%'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('image-generation-placeholder-grid')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('image-generation-placeholder-rotation')),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });
}
