import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:integration_test/integration_test.dart';
import 'package:photo_view/photo_view.dart';
import 'package:posewear/core/design_system/posewear_image_viewer.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('full-screen viewer pinches and dismisses with one tap', (
    tester,
  ) async {
    final asset = await rootBundle.load('assets/icons/app_mark.webp');
    final bytes = Uint8List.sublistView(
      asset.buffer.asUint8List(),
      asset.offsetInBytes,
      asset.offsetInBytes + asset.lengthInBytes,
    );

    await tester.pumpWidget(
      GetMaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    PoseWearImageViewer.showMemory(context, images: [bytes]),
                child: const Text('打开查看器'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('打开查看器'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    final viewer = find.byKey(const ValueKey('posewear-image-viewer'));
    expect(viewer, findsOneWidget);
    final visiblePhotoView = find.byType(PhotoView).hitTestable();
    expect(visiblePhotoView, findsOneWidget);
    final photoView = tester.widget<PhotoView>(visiblePhotoView);
    final photoController = photoView.controller! as PhotoViewController;
    final initialScale = photoController.scale;
    expect(initialScale, isNotNull);

    final center = tester.getCenter(visiblePhotoView);
    final firstFinger = await tester.startGesture(
      center - const Offset(30, 0),
      pointer: 11,
    );
    await tester.pump(const Duration(milliseconds: 16));
    final secondFinger = await tester.startGesture(
      center + const Offset(30, 0),
      pointer: 12,
    );
    await tester.pump(const Duration(milliseconds: 16));
    await firstFinger.moveTo(
      center - const Offset(110, 0),
      timeStamp: const Duration(milliseconds: 48),
    );
    await secondFinger.moveTo(
      center + const Offset(110, 0),
      timeStamp: const Duration(milliseconds: 48),
    );
    await tester.pump(const Duration(milliseconds: 32));
    await firstFinger.up();
    await secondFinger.up();
    await tester.pump(const Duration(milliseconds: 200));

    expect(photoController.scale, greaterThan(initialScale!));
    expect(viewer, findsOneWidget);

    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(viewer, findsNothing);
    expect(tester.takeException(), isNull);
  });
}
