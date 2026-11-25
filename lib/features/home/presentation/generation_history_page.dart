import 'dart:async';

import 'package:extended_image/extended_image.dart';
import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_app_bar.dart';
import '../../../core/design_system/posewear_image_viewer.dart';
import '../../../data/providers/generation_gateway.dart';
import '../../studio/controllers/studio_controller.dart';
import '../controllers/home_controller.dart';

class GenerationHistoryPage extends StatefulWidget {
  const GenerationHistoryPage({super.key});

  @override
  State<GenerationHistoryPage> createState() => _GenerationHistoryPageState();
}

class _GenerationHistoryPageState extends State<GenerationHistoryPage> {
  final _controller = Get.find<StudioController>();

  @override
  void initState() {
    super.initState();
    unawaited(_controller.loadHistory());
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;
    return Scaffold(
      backgroundColor: context.tTheme.bgColorPage,
      appBar: PoseWearAppBar(
        onBack: Get.find<HomeController>().returnToMyOverview,
        title: Text(
          'history_title'.tr,
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        actions: [
          Obx(
            () => TButton(
              variant: TButtonVariant.text,
              colorPreset: TButtonColorPreset.danger,
              onPressed: _controller.historyRecords.isEmpty
                  ? null
                  : () => _clearHistory(context),
              child: Text('history_clear'.tr),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Obx(() {
        if (_controller.isHistoryLoading.value &&
            _controller.historyRecords.isEmpty) {
          return const Center(child: TLoading(size: 26));
        }
        final records = _controller.historyRecords;
        if (records.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('history_empty'.tr, textAlign: TextAlign.center),
            ),
          );
        }
        return GridView.builder(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 92 + bottomInset),
          itemCount: records.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 12,
            childAspectRatio: 0.72,
          ),
          itemBuilder: (context, index) =>
              _RecordCard(record: records[index], controller: _controller),
        );
      }),
    );
  }

  Future<void> _clearHistory(BuildContext context) async {
    final confirmed = await Get.dialog<bool>(
      TDialog(
        showCloseButton: false,
        title: Text('history_clear'.tr),
        content: Text('history_clear_confirm'.tr),
        actions: [
          TDialogAction(child: Text('common_cancel'.tr), result: false),
          TDialogAction(
            child: Text('history_clear'.tr),
            role: TDialogActionRole.destructive,
            result: true,
          ),
        ],
      ),
    );
    if (confirmed == true) await _controller.clearHistory();
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.record, required this.controller});

  final GeneratedRecord record;
  final StudioController controller;

  @override
  Widget build(BuildContext context) {
    final bytes = controller.historyPreviews[record.id];
    if (bytes == null) unawaited(controller.loadHistoryPreview(record));
    return Material(
      color: context.tTheme.bgColorContainer,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          try {
            await controller.openHistoryRecord(record);
          } catch (_) {
            if (context.mounted) {
              TToast.showText('history_open_error'.tr, context: context);
            }
          }
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: bytes == null
                  ? ColoredBox(
                      color: context.tTheme.bgColorSecondaryContainer,
                      child: const Center(child: TLoading(size: 22)),
                    )
                  : Semantics(
                      button: true,
                      image: true,
                      label: 'gallery_image_fullscreen'.tr,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => unawaited(
                          PoseWearImageViewer.showMemory(
                            context,
                            images: [bytes],
                            labels: ['history_title'.tr],
                          ),
                        ),
                        child: ExtendedImage.memory(
                          bytes,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          cacheWidth:
                              (MediaQuery.sizeOf(context).width /
                                      2 *
                                      MediaQuery.devicePixelRatioOf(context))
                                  .round(),
                          clearMemoryCacheWhenDispose: true,
                        ),
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Text(
                _formatDate(record.savedAt),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: context.tTheme.textColorSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime value) {
    final date = value.toLocal();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$month/$day $hour:$minute';
  }
}
