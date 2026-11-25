import 'package:extended_image/extended_image.dart';
import 'package:tdesign_flutter/tdesign_flutter.dart';

import '../../../core/design_system/posewear_icons.dart';

class ProviderBrandLogo extends StatelessWidget {
  const ProviderBrandLogo({
    required this.logoKey,
    required this.label,
    this.size = 40,
    super.key,
  });

  final String logoKey;
  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (logoKey == 'agnes') {
      return _surface(
        context,
        ExtendedImage.asset(
          Assets.providers.agnes.path,
          width: size * 0.68,
          height: size * 0.68,
          fit: BoxFit.contain,
          cacheWidth: (size * 0.68 * MediaQuery.devicePixelRatioOf(context))
              .round(),
          cacheHeight: (size * 0.68 * MediaQuery.devicePixelRatioOf(context))
              .round(),
          excludeFromSemantics: true,
        ),
      );
    }
    if (logoKey == 'provider') {
      return _surface(
        context,
        PoseWearGlyph(
          Assets.icons.provider,
          size: size * 0.62,
          color: context.tTheme.brandColor,
        ),
      );
    }
    if (logoKey == 'segmind') {
      return _surface(
        context,
        ExtendedImage.asset(
          Assets.providers.segmind.path,
          width: size * 0.68,
          height: size * 0.68,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      );
    }
    final svg = _svgFor(logoKey);
    if (svg != null) {
      return _surface(
        context,
        svg.svg(
          width: size * 0.64,
          height: size * 0.64,
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      );
    }
    return _surface(
      context,
      Text(
        _initials(label),
        maxLines: 1,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: context.tTheme.brandColor,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _surface(BuildContext context, Widget child) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: context.tTheme.bgColorSecondaryContainer,
      borderRadius: BorderRadius.circular(13),
    ),
    alignment: Alignment.center,
    child: child,
  );

  SvgGenImage? _svgFor(String key) => switch (key) {
    'aihubmix' => Assets.providers.aihubmix,
    'ai302' => Assets.providers.ai302,
    'azureai' => Assets.providers.azureai,
    'baiducloud' => Assets.providers.baiducloud,
    'baseten' => Assets.providers.baseten,
    'bedrock' => Assets.providers.bedrock,
    'claude' => Assets.providers.claude,
    'cloudflare' => Assets.providers.cloudflare,
    'cohere' => Assets.providers.cohere,
    'cerebras' => Assets.providers.cerebras,
    'deepinfra' => Assets.providers.deepinfra,
    'deepseek' => Assets.providers.deepseek,
    'fal' => Assets.providers.fal,
    'fastgpt' => Assets.providers.fastgpt,
    'fireworks' => Assets.providers.fireworks,
    'gemini' => Assets.providers.gemini,
    'groq' => Assets.providers.groq,
    'huggingface' => Assets.providers.huggingface,
    'huaweicloud' => Assets.providers.huaweicloud,
    'hyperbolic' => Assets.providers.hyperbolic,
    'kimi' => Assets.providers.kimi,
    'leptonai' => Assets.providers.leptonai,
    'lmstudio' => Assets.providers.lmstudio,
    'meta' => Assets.providers.meta,
    'minimax' => Assets.providers.minimax,
    'mistral' => Assets.providers.mistral,
    'modal' => Assets.providers.modal,
    'modelscope' => Assets.providers.modelscope,
    'nebius' => Assets.providers.nebius,
    'nvidia' => Assets.providers.nvidia,
    'newapi' => Assets.providers.newapi,
    'novita' => Assets.providers.novita,
    'ollama' => Assets.providers.ollama,
    'openai' => Assets.providers.openai,
    'opencode' => Assets.providers.opencode,
    'openrouter' => Assets.providers.openrouter,
    'qwen' => Assets.providers.qwen,
    'replicate' => Assets.providers.replicate,
    'runpod' => Assets.providers.runpod,
    'sambanova' => Assets.providers.sambanova,
    'siliconflow' => Assets.providers.siliconflow,
    'stability' => Assets.providers.stability,
    'tencentcloud' => Assets.providers.tencentcloud,
    'together' => Assets.providers.together,
    'vercel' => Assets.providers.vercel,
    'volcengine' => Assets.providers.volcengine,
    'vertexai' => Assets.providers.vertexai,
    'vllm' => Assets.providers.vllm,
    'xai' => Assets.providers.xai,
    'zhipu' => Assets.providers.zhipu,
    _ => null,
  };

  String _initials(String value) {
    final normalized = value.trim();
    if (normalized.isEmpty) return 'AI';
    final parts = normalized.split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return '${_firstRune(parts.first)}${_firstRune(parts.last)}'
          .toUpperCase();
    }
    final runes = normalized.runes.take(2).toList(growable: false);
    return String.fromCharCodes(runes).toUpperCase();
  }

  String _firstRune(String value) =>
      value.isEmpty ? '' : String.fromCharCode(value.runes.first);
}
