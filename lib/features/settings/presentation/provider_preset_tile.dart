import 'package:get/get.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_icons.dart';
import '../../../data/providers/provider_catalog.dart';
import 'provider_brand_logo.dart';

class ProviderPresetTile extends StatelessWidget {
  const ProviderPresetTile({
    required this.preset,
    required this.onTap,
    super.key,
  });

  final ProviderPreset preset;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '${preset.displayName}, ${'provider_choose'.tr}',
    child: Material(
      color: context.tTheme.bgColorContainer,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 11, 12, 11),
          child: Row(
            children: [
              ProviderBrandLogo(
                logoKey: preset.logoKey,
                label: preset.displayName,
                size: 34,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  preset.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (preset.supportsImageGeneration) ...[
                const SizedBox(width: 8),
                TTag(
                  'provider_image_verified'.tr,
                  icon: null,
                  needCloseIcon: false,
                  colorPreset: TTagColorPreset.primary,
                  variant: TTagVariant.light,
                  size: TTagSize.small,
                ),
              ],
              const SizedBox(width: 8),
              PoseWearGlyph(
                Assets.icons.chevronRight,
                size: 18,
                color: context.tTheme.textColorPlaceholder,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
