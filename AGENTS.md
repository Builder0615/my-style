# AGENTS.md

## 先读这些文档

开始新增或修改 Flutter 工程和功能前，先阅读：

1. README.md
2. docs/IMPLEMENTATION_PLAN.md
3. docs/SYSTEM_DESIGN.md
4. docs/PROJECT_STRUCTURE.md
5. docs/ART_DIRECTION.md
6. docs/ANIMATION_SPEC.md
7. docs/QUALITY_AND_LINT.md

## 产品和架构约定

- 目标平台仅为 Android 和 iOS 移动应用。只记录 Android/iOS 的系统能力差异；不设计、不实现或验收 Web、Windows、macOS、Linux 页面。
- 采用按功能组织的分层结构。Presentation 负责展示与交互，Domain 保存业务规则和接口，Data 实现仓储与服务商适配器。
- Widget 不直接访问网络、凭据存储或文件系统。通过 feature controller/provider 调用 use case 或 repository。
- 第一阶段为无账号的客户端应用；不要自行引入账号、云同步、业务数据库、遥测或图片上传存储服务。
- 图像生成只可调用用户显式配置的 AI 服务商。每个服务商独立实现适配器，并统一到 GenerationGateway。
- 服务商错误、安全审核和网络错误要映射成可理解的状态；不得改写请求以绕过服务商安全限制。
- 本机照片只在生成操作中按用户选择发送给服务商。日志、崩溃信息、错误提示不得包含 API Key、图片二进制或完整提示词。
- API Key 不得提交到 Git、写入默认值、埋入编译产物或出现在日志；使用 Android/iOS 平台安全凭据存储。
- 素材及目录元数据应记录 sourceUrl、作者、许可、署名要求和成人内容标记。没有明确授权的素材不得被复制进项目。

## UI 约定

- UI 以 [TDesign Flutter](https://tdesign.tencent.com/flutter/overview) 的设计规范、组件和主题 token 为准；使用 TDesign 提供的控件优先于手写同类控件。按钮、输入/搜索、导航/标签、表单选择、标签、对话框、提示、加载、步骤和悬浮操作等，先检查 TDesign 是否已有适配组件。
- 图库卡片、详情内容、试穿流程等产品专属组合按产品信息架构组织；尽量组合 TDesign 控件和主题 token。只有 TDesign 和合适的 Android/iOS 插件都无法满足需求时，才补充最小范围的自定义实现，并记录原因。
- 使用 TDesign 的语义颜色、字体、间距、形状和明暗主题配置；不把旧参考稿中的玫红色或手写控件外观当作最终规范。内容图片仍是图库页面的视觉重点。
- 图片展示使用 `extended_image` 提供的 Android/iOS 组件；本地 WebP 使用 FlutterGen `AssetGenImage` 强引用，试穿页的照片和结果字节通过 `ExtendedImage.memory` 显示。不要重复手写通用图片加载/占位/缓存逻辑。
- `tdesign_flutter` 与其依赖的 `easy_refresh` 声明需要 Material Design 资源，因此根 `pubspec.yaml` 保持 `uses-material-design: true`。该设置只负责打包依赖可能需要的字体资源，不代表允许产品 UI 使用 Material 图标；产品图标仍须使用本地 SVG/WebP 强类型引用。
- 所有产品 UI 图标均须通过 imagegen 技能绘制，以仓库本地 SVG 或 WebP 文件保存，并在 `pubspec.yaml` 声明。用 FlutterGen `flutter_gen_runner` 从 assets 自动生成强类型 `Assets.icons.*` 引用，变更资源后运行 `dart run build_runner build`；生成文件位于 `lib/gen/`，禁止手工维护资源路径表。首版使用透明 WebP，通过 `ExtendedImage.asset` 加载 FlutterGen 生成的 `AssetGenImage` 并按 TDesign 语义色着色。禁止在产品 UI 使用 Flutter `Icon`、`Icons`、`IconData`、TDesign 图标字形或其他图标字体。涉及 TDesign 内置图标的属性应关闭或用本地图像替换。原生启动图标也通过 imagegen 绘制并由 manifest/asset catalog 静态引用；禁止使用图稿生成脚本。iOS AppIcon 按系统资产目录需要使用 imagegen 生成图的 1024 PNG；UI 图标仍只使用 SVG/WebP。
- 采用 Android/iOS 手机布局，适配不同手机尺寸、安全区和系统手势；保持紧凑导航、双列卡片和单列工作台。不同尺寸手机沿用同一移动信息架构，不扩展成平板或桌面布局。
- 所有交互应支持触控、系统返回与屏幕阅读器语义；不能依赖悬停才能发现按钮。
- 动效统一遵循 docs/ANIMATION_SPEC.md；检查 Android/iOS 减少动态效果偏好，并避免模糊、阴影等高成本效果逐帧变化。
- 界面文案同时支持简体中文和英文；使用 GetX `Translations` 管理界面文案与 locale 切换，新增文案集中维护，不硬编码在复杂 Widget 中。
- 不为迁就某个平台复制整套业务页面；差异放在 layout、platform service 或能力提示里。

## 代码和依赖

- 使用 GetX（`get` 包）统一处理应用状态控制器、路由、依赖绑定、主题切换和国际化；在 `GetMaterialApp` / GetX 路由配置中集中声明。GetX 控制器调用 use case/repository，不取代分层结构。
- 功能开发前先检查 TDesign 或适配 Android/iOS 的成熟第三方库/插件是否已提供所需控件或系统能力。若能力、平台支持、隐私、安全、许可和维护状况满足要求，优先采用并在业务代码中通过接口封装；不重复手写通用控件或平台能力。
- 只有没有合适的库，或候选库无法满足产品规则、隐私/安全要求、无障碍或 Android/iOS 兼容性时，才自定义实现；说明检查过的候选、未采用原因及自定义范围。业务专属规则和服务商适配仍由本项目实现。
- 采用 Dart 格式化和仓库根目录的 analysis_options.yaml。
- 新依赖须说明用途、Android/iOS 支持情况、许可、维护状态和可能的替代方案；避免为单个简单控件引入不成比例的依赖。
- 生成文件应注明来源并加入 analyzer 排除项；手写文件不得加入忽略规则来压制未处理的分析问题。
- 统一使用 `logger` 包并通过 GetX 注入。按 wholesale 的懒求值消息与 `[ClassName]` 标签约定记录：trace 仅跟踪细节，debug 记录诊断信息，info 记录关键正常流程，warning 记录可恢复或用户/服务商拒绝，error 记录操作失败，fatal 仅用于应用启动等无法继续的错误。日志等级须符合事件严重程度，不按 dev/正式环境切换过滤策略。
- 请求和响应摘要由 Dio interceptor 记录方法、脱敏 URL、状态码与耗时；禁止记录请求/响应正文、请求头、API Key、照片二进制、完整提示词、服务商原始异常文本或未脱敏的 query。日志只输出到控制台及应用私有目录，不上传。
- 修改架构或本地数据格式时，同步更新 docs/SYSTEM_DESIGN.md 和实现计划。

