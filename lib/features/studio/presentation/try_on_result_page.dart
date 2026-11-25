import 'dart:async';
import 'dart:typed_data';

import 'package:extended_image/extended_image.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_image_viewer.dart';
import '../../../core/design_system/posewear_icons.dart';
import '../controllers/studio_controller.dart';
import '../domain/generation_types.dart';

typedef ResultPosterCapture = Future<Uint8List> Function(
  BuildContext context,
  Widget poster,
);

class TryOnResultPage extends GetView<StudioController> {
  const TryOnResultPage({super.key, this.posterCapture});

  final ResultPosterCapture? posterCapture;

  @override
  Widget build(BuildContext context) =>
      _TryOnResultContent(controller: controller, posterCapture: posterCapture);
}

class _TryOnResultContent extends StatefulWidget {
  const _TryOnResultContent({required this.controller, this.posterCapture});

  final StudioController controller;
  final ResultPosterCapture? posterCapture;

  @override
  State<_TryOnResultContent> createState() => _TryOnResultContentState();
}

class _TryOnResultContentState extends State<_TryOnResultContent> {
  final _posterCapture = ScreenshotController();

  StudioController get controller => widget.controller;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.tTheme.bgColorContainer,
    appBar: PoseWearAppBar(
      onBack: () => Get.back<void>(),
      title: Text(
        'studio_result'.tr,
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
    ),
    body: Obx(() {
      final result = controller.result.value;
      if (result == null) {
        return Center(child: Text('studio_result_missing'.tr));
      }

      final references = _referencesFromController();
      return ColoredBox(
        color: context.tTheme.bgColorContainer,
        child: Column(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 18),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: ColoredBox(
                    color: context.tTheme.bgColorSecondaryContainer,
                    child: Semantics(
                      button: true,
                      image: true,
                      label: 'gallery_image_fullscreen'.tr,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => unawaited(
                          PoseWearImageViewer.showMemory(
                            context,
                            images: [result.bytes],
                            labels: ['studio_result'.tr],
                          ),
                        ),
                        child: ExtendedImage.memory(
                          key: const ValueKey('try-on-final-image'),
                          result.bytes,
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.contain,
                          cacheWidth:
                              (MediaQuery.sizeOf(context).width *
                                      MediaQuery.devicePixelRatioOf(context))
                                  .round(),
                          clearMemoryCacheWhenDispose: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                0,
                20,
                12 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TButton(
                      size: TButtonSize.large,
                      variant: TButtonVariant.outline,
                      icon: PoseWearGlyph(
                        Assets.icons.share,
                        size: 22,
                        color: context.tTheme.brandColor,
                      ),
                      onPressed: controller.isSharingResult.value
                          ? null
                          : () => _share(result),
                      style: _actionButtonStyle(context),
                      child: Text(
                        controller.isSharingResult.value
                            ? 'result_sharing'.tr
                            : 'result_share'.tr,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TButton(
                      size: TButtonSize.large,
                      variant: TButtonVariant.fill,
                      icon: PoseWearGlyph(
                        Assets.icons.download,
                        size: 22,
                        color: Colors.white,
                      ),
                      onPressed: controller.isExportingResult.value
                          ? null
                          : () => _showSavePanel(context, result, references),
                      style: _actionButtonStyle(context),
                      child: Text('result_save'.tr),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }),
  );

  ButtonStyle _actionButtonStyle(BuildContext context) => ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size.fromHeight(58)),
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
  );

  List<_PosterReference> _referencesFromController() {
    if (controller.isHistoryResult.value) return const [];
    return [
      if (controller.personPhoto.value case final photo?)
        _PosterReference(label: 'result_person'.tr, bytes: photo.bytes),
      if (controller.outfitPhoto.value case final photo?)
        _PosterReference(label: 'result_outfit'.tr, bytes: photo.bytes),
      if (controller.posePhoto.value case final photo?)
        _PosterReference(label: 'result_pose'.tr, bytes: photo.bytes),
    ];
  }

  Future<void> _share(GenerationResult result) async {
    try {
      final shared = await controller.shareResult(result);
      if (shared && mounted) {
        TToast.showText('result_shared'.tr, context: context);
      }
    } catch (_) {
      if (mounted) TToast.showText('result_share_error'.tr, context: context);
    }
  }

  void _showSavePanel(
    BuildContext context,
    GenerationResult result,
    List<_PosterReference> references,
  ) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    late final TPopupHandle popup;
    popup = TPopup.show(
      context,
      options: TPopupOptions.bottom(
        height: (screenHeight * 0.52).clamp(370.0, 520.0),
        radius: 30,
        backgroundColor: context.tTheme.bgColorContainer,
        overlay: const TPopupOverlayConfig(showOverlay: true),
        useSafeArea: false,
        destroyOnClose: true,
        child: _SaveFormatPanel(
          result: result,
          references: references,
          isExporting: controller.isExportingResult,
          onClose: () => popup.close(),
          onConfirm: (format) => _confirmSave(
            result: result,
            references: references,
            format: format,
            close: () => popup.close(),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSave({
    required GenerationResult result,
    required List<_PosterReference> references,
    required _SaveFormat format,
    required VoidCallback close,
  }) async {
    try {
      final image = switch (format) {
        _SaveFormat.image => result,
        _SaveFormat.poster => await _composePoster(result, references),
      };
      await controller.saveResult(image);
      if (!mounted) return;
      close();
      TToast.showText('result_saved'.tr, context: context);
    } catch (_) {
      if (mounted) TToast.showText('result_save_error'.tr, context: context);
    }
  }

  Future<GenerationResult> _composePoster(
    GenerationResult result,
    List<_PosterReference> references,
  ) async {
    final poster = _ResultPoster(
      imageBytes: result.bytes,
      references: references,
      title: 'studio_result'.tr,
      emptyReferences: 'result_poster_no_references'.tr,
    );
    final capture = widget.posterCapture;
    final bytes = capture == null
        ? await _posterCapture.captureFromWidget(
            poster,
            context: context,
            delay: const Duration(seconds: 1),
            pixelRatio: 3,
            targetSize: const Size(360, 520),
          )
        : await capture(context, poster);
    return GenerationResult(bytes, mimeType: 'image/png');
  }
}

enum _SaveFormat { image, poster }

class _SaveFormatPanel extends StatefulWidget {
  const _SaveFormatPanel({
    required this.result,
    required this.references,
    required this.isExporting,
    required this.onClose,
    required this.onConfirm,
  });

  final GenerationResult result;
  final List<_PosterReference> references;
  final RxBool isExporting;
  final VoidCallback onClose;
  final Future<void> Function(_SaveFormat format) onConfirm;

  @override
  State<_SaveFormatPanel> createState() => _SaveFormatPanelState();
}

class _SaveFormatPanelState extends State<_SaveFormatPanel> {
  var _selected = _SaveFormat.image;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      10,
      20,
      MediaQuery.viewPaddingOf(context).bottom + 14,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 58,
            height: 5,
            decoration: BoxDecoration(
              color: context.tTheme.textColorDisabled,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: Text(
                'result_save_format'.tr,
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            PoseWearIconButton(
              asset: Assets.icons.close,
              semanticLabel: 'result_close_save_panel'.tr,
              color: context.tTheme.textColorSecondary,
              onPressed: widget.onClose,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: _SaveFormatCard(
                  previewKey: 'save-format-image-preview',
                  label: 'result_save_image'.tr,
                  imageBytes: widget.result.bytes,
                  references: const [],
                  selected: _selected == _SaveFormat.image,
                  onTap: () => setState(() => _selected = _SaveFormat.image),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SaveFormatCard(
                  previewKey: 'save-format-poster-preview',
                  label: 'result_save_poster'.tr,
                  imageBytes: widget.result.bytes,
                  references: widget.references,
                  selected: _selected == _SaveFormat.poster,
                  onTap: () => setState(() => _selected = _SaveFormat.poster),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Obx(() {
          final isExporting = widget.isExporting.value;
          return TButton(
            size: TButtonSize.large,
            variant: TButtonVariant.fill,
            onPressed: isExporting ? null : () => widget.onConfirm(_selected),
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(Size.fromHeight(56)),
              shape: WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
            ),
            child: isExporting
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [Text('result_saving'.tr)],
                  )
                : Text('result_confirm_save'.tr),
          );
        }),
      ],
    ),
  );
}

class _SaveFormatCard extends StatelessWidget {
  const _SaveFormatCard({
    required this.previewKey,
    required this.label,
    required this.imageBytes,
    required this.references,
    required this.selected,
    required this.onTap,
  });

  final String previewKey;
  final String label;
  final Uint8List imageBytes;
  final List<_PosterReference> references;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = selected
        ? context.tTheme.brandColor
        : context.tTheme.borderLevel1Color;
    final previewImages = [
      imageBytes,
      for (final reference in references) reference.bytes,
    ];
    final previewLabels = [
      'studio_result'.tr,
      for (final reference in references) reference.label,
    ];
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: selected
                  ? context.tTheme.brandColor.withValues(alpha: 0.035)
                  : context.tTheme.bgColorContainer,
              border: Border.all(color: borderColor, width: selected ? 1.6 : 1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    _SelectionMark(selected: selected),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Column(
                      children: [
                        Expanded(
                          flex: references.isEmpty ? 1 : 3,
                          child: ColoredBox(
                            color: context.tTheme.bgColorSecondaryContainer,
                            child: Semantics(
                              button: true,
                              image: true,
                              label: 'gallery_image_fullscreen'.tr,
                              child: GestureDetector(
                                key: ValueKey(previewKey),
                                behavior: HitTestBehavior.opaque,
                                onTap: () => unawaited(
                                  PoseWearImageViewer.showMemory(
                                    context,
                                    images: previewImages,
                                    labels: previewLabels,
                                  ),
                                ),
                                child: ExtendedImage.memory(
                                  imageBytes,
                                  width: double.infinity,
                                  fit: BoxFit.contain,
                                  clearMemoryCacheWhenDispose: false,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (references.isNotEmpty)
                          SizedBox(
                            height: 54,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(4, 3, 4, 2),
                              child: Row(
                                children: [
                                  for (
                                    var index = 0;
                                    index < references.length;
                                    index++
                                  )
                                    Expanded(
                                      child: _ReferenceThumbnail(
                                        reference: references[index],
                                        onTap: () => unawaited(
                                          PoseWearImageViewer.showMemory(
                                            context,
                                            images: previewImages,
                                            labels: previewLabels,
                                            initialIndex: index + 1,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionMark extends StatelessWidget {
  const _SelectionMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    width: 22,
    height: 22,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected
            ? context.tTheme.brandColor
            : context.tTheme.borderLevel2Color,
        width: 1.8,
      ),
    ),
    child: selected
        ? Center(
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: context.tTheme.brandColor,
                shape: BoxShape.circle,
              ),
            ),
          )
        : null,
  );
}

class _ReferenceThumbnail extends StatelessWidget {
  const _ReferenceThumbnail({required this.reference, required this.onTap});

  final _PosterReference reference;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Column(
      children: [
        Expanded(
          child: Semantics(
            button: true,
            image: true,
            label: '${reference.label} · ${'gallery_image_fullscreen'.tr}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: ExtendedImage.memory(
                  reference.bytes,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  clearMemoryCacheWhenDispose: false,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          reference.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 9),
        ),
      ],
    ),
  );
}

class _ResultPoster extends StatelessWidget {
  const _ResultPoster({
    required this.imageBytes,
    required this.references,
    required this.title,
    required this.emptyReferences,
  });

  final Uint8List imageBytes;
  final List<_PosterReference> references;
  final String title;
  final String emptyReferences;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 360,
    height: 520,
    child: DecoratedBox(
      decoration: const BoxDecoration(color: Color(0xFFF7F8FC)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(
                  'MY STYLE',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                    color: context.tTheme.brandColor,
                  ),
                ),
                const Spacer(),
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: context.tTheme.textColorSecondary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: ExtendedImage.memory(
                  imageBytes,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  clearMemoryCacheWhenDispose: false,
                ),
              ),
            ),
            const SizedBox(height: 14),
            if (references.isEmpty)
              SizedBox(
                height: 74,
                child: Center(
                  child: Text(
                    emptyReferences,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: context.tTheme.textColorSecondary),
                  ),
                ),
              )
            else
              SizedBox(
                height: 74,
                child: Row(
                  children: [
                    for (final reference in references)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _PosterReferenceTile(reference: reference),
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                width: 38,
                height: 3,
                decoration: BoxDecoration(
                  color: context.tTheme.brandColor.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PosterReferenceTile extends StatelessWidget {
  const _PosterReferenceTile({required this.reference});

  final _PosterReference reference;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ExtendedImage.memory(
            reference.bytes,
            width: double.infinity,
            fit: BoxFit.contain,
            clearMemoryCacheWhenDispose: false,
          ),
        ),
      ),
      const SizedBox(height: 3),
      Text(
        reference.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall,
      ),
    ],
  );
}

class _PosterReference {
  const _PosterReference({required this.label, required this.bytes});

  final String label;
  final Uint8List bytes;
}
