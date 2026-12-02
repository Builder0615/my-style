# 系统设计

## 1. 设计决策

- 运行形态：无账号的 Flutter 手机客户端，仅部署到 Android 和 iOS。
- 业务数据：V1 不建立素材收藏、最近浏览、提示词组合或生成图历史数据库；主题、语言、服务商非敏感配置和模型路由留在 storage adapter 中，API Key 使用平台安全凭据存储。远端图片、生成图和完整提示词不进入本地业务存储。
- 目录内容：`CombinedCatalogRepository` 合并 PoseWear 与 AI Costume 两个独立来源，单个来源不可用时保留另一来源的目录。PoseWear 仍解析静态应用脚本和五类 JSON 清单；AI Costume 读取站点生成的公开 `data.json` 元数据，并从其 GitHub 仓库的公开 raw 文件读取男装图像。两者均不是稳定的正式 API，需跟随上游资源变化维护。目录项记录来源、作者、许可、成人标记和性别；AI Costume 图片采用 CC BY-ND 4.0，完整画幅原样展示、不裁切，进入试穿时仅使用文字描述。
- 图片生成：支持多个厂商预设与自定义兼容 API 地址；用户选择/导入预设并配置自己的凭据。客户端通过内部 GenerationGateway 统一调用。
- 服务连接：Android/iOS 客户端直连用户选择的图像服务商；GenerationGateway 只是进程内抽象，不是网络网关。不建设自有生成后端或平台代理。

## 2. 系统上下文

```mermaid
flowchart LR
  U[用户] --> UI[Flutter Android/iOS 手机应用]
  UI <--> LS[本机存储接口]
  LS --> VAULT[Android Keystore / iOS Keychain]
  LS --> LOCAL[资料库素材 ID、设置与缓存]
  UI --> CAT[PoseWear 与 AI Costume 静态目录/图像资源]
  UI -->|HTTPS + 用户 API Key + 用户照片、许可允许的目录图片或文字描述| AI[用户选择的厂商图像 API]
```

Flutter 应用没有 PoseWear 或 AI Costume 业务后端。试穿生成仅在用户点击生成时发送已选择的本机照片、许可允许的图库图片和描述；AI Costume 男装图片不会发给生成服务商，手动选择时只把服装文字描述加入提示词。自动灵感仍从非成人目录中选择三组互不重复、现有且可发送的参考素材，并按模型能力限制每组数量。AI Costume 图片从 GitHub raw 地址读取，不对其站点 `/media/` 或 `/download/` 路由伪造 `Origin`/`Referer`。生成请求只直达用户配置的服务商；应用不接收、不保存请求副本。

## 3. 逻辑组件

### 应用外壳

- `GetMaterialApp` 注册 GetX 初始页面、初始 Binding、TDesign 浅色/深色主题和 GetX 翻译表。所有路径常量集中在 `core/app/routes/app_routes.dart`，所有 `GetPage`、路由参数解析和过渡配置集中在 `core/app/routes/app_pages.dart`；feature 页面只引用路径常量。`PoseWearBindings` 注册本机仓库和 feature controller。`ThemeController` 在启动时先读取偏好并注入 GetX，避免首屏主题闪烁。页面路由和系统返回由 GetX 路由管理。
- `AppLogger` 在启动阶段初始化单一 `logger` 实例，并由 GetX Bindings 注入 controllers、repositories 和 `DirectGenerationGateway`；应用不按开发/正式环境切换过滤策略。
- 每个 feature 的 `GetxController` 管理该 feature 的展示状态并调用 use case/repository；GetX Bindings 负责控制器与依赖的生命周期。Widget 通过 GetX 状态观察更新 UI，不直接触碰数据源或平台插件。
- 首版 `HomeShellPage` 将发现、素材库和设置入口放入靠左的 TDesign `TTabBarStyle.capsule`，胶囊宽度约占可用宽度 54%，图像图标置于标签上方；右侧独立圆形试穿 `TButton` 使用全彩图稿 `Assets.icons.tryOnEntry`。固定 56 logical px 高的同一行使胶囊与按钮垂直居中；试穿图稿在 38×38 图片盒和 56×56 按钮内居中。第三个入口使用 `Assets.icons.settings` 并与“设置”标签中心对齐；“我的”页面、对应图标与旧 `/settings` 二级路由均已移除。间隔由 `Spacer` 填充。底栏不包 `SafeArea`，由主壳层读取 `MediaQuery.viewPadding` 手动加入底部和横向系统边距。胶囊选中态使用 TDesign 椭圆背景指示器和内建 elastic 拉伸/收缩动画。发现页选中「灵感」，素材库选中「素材库」，设置根页面选中「设置」；三个根页面标题都从行首开始。从试穿入口打开 `/studio` 后，工作台和 `/studio/result` 结果页都作为完整独立路由覆盖 `HomeShellPage`，不显示底部主导航或圆形试穿按钮，也没有试穿选中态；返回时由 GetX 返回先前主页面状态。搜索、详情、`/settings/ai` 和服务商选择/配置二级路由同样隐藏主导航。发现页仅显示左对齐标题，不放搜索按钮；素材库和服务商目录标题栏右侧的搜索按钮分别打开独立的全库/厂商搜索路由。素材库页把三个主分类 Tab 放进左对齐的整行分段控件，每一类右侧紧邻 48 dp 圆形筛选触控区，内部图稿为 18 dp，控件行与资源列表之间保留 8 dp。只有 20 dp 搜索图稿在两个搜索路由间使用 Hero；目标搜索框本体不参与 Hero，首帧直接获得最终 AppBar 宽度，避免初始约束冲突。
- GetX `ThemeController` 管理跟随系统/浅色/深色模式，并更新由 TDesign token 构建的主题；通过 `Get.changeTheme` 与 GetX 管理的 `GetMaterialApp.themeMode` 实现，不另建状态管理方案。TDesign 的 `TThemeBuilder.light/dark` 生成应用主题，组件级样式只用公开的 `T*ThemeData` 或构造参数。
- 应用使用 `SystemUiMode.edgeToEdge`，状态栏与系统导航栏保持透明，系统图标颜色随 GetX 当前主题切换。页面背景绘制到系统区域内，页面通过 `MediaQuery.viewPadding` 显式补入所需的顶部、底部及横向留白，不用 `SafeArea` 隐式改写布局。独立二级页面将共享的 `PoseWearAppBar` 放进 `Scaffold.appBar`，使用 Flutter `AppBar` 的系统顶部 inset 行为、本地 SVG/WebP 返回图稿和居中标题；试穿步骤的返回动作由 controller 决定是回到上一步还是退出工作台。
- 全局浅色/深色主题均包含 TDesign `TSkeletonThemeData`。普通图片解码、静态列表和参考卡占位从当前主题的容器背景与描边 token 推导；AI 图像生成媒体区改用共享 `ImageGenerationPlaceholder`，浅色主题使用白色系平坦画布与深色点阵，深色主题使用黑灰画布与浅色点阵，右下角胶囊和品牌蓝预估百分比分别由 TDesign 语义 token 推导。每颗点按旋转径向亮度场单独计算透明度，高亮焦点绕中心移动，画布底色不叠加扫描光。`GalleryController` 为三套灵感结果分别维护进度；请求开始就创建三页占位，每套成功时只把自己的页面从预估值推进到 100%，不等待其他套。`StudioController` 对单一请求渐进估算。所有请求在成功前最多到 94%，失败/取消保留未完成值。该百分比是客户端体验反馈，不是服务商任务进度。无障碍减少动态效果时冻结点的亮度分布和百分比位移动画，保留当前主题下的静态画布、数字与进度语义。
- GetX `Translations` 集中管理简体中文/英文文案，并通过 GetX locale 更新切换。若 TDesign 内置组件另有 locale 配置，随当前版本文档同步设置。
- `DioLogInterceptor` 记录每个请求/响应的 HTTP 方法、脱敏 URL、状态码、耗时和错误类型；不记录 headers、请求/响应 body、API Key、完整提示词或原始异常文本。
- `PoseWearGlyph`、`PoseWearArtwork` 和 `PoseWearBrandMark` 将 FlutterGen 生成的 `AssetGenImage` 交给 `extended_image`；试穿页用 `ExtendedImage.memory` 显示选择的照片和生成结果。`PoseWearImageViewer` 只接收已由 controller/repository 取得的内存字节，统一通过 `photo_view` 的 `PhotoViewGallery` 提供双指缩放、平移、双击缩放和多图切换；单击图片或系统返回关闭，查看器不显示关闭按钮。
- `MotionTokens` 在 `core/design_system` 集中管理确有需要的自定义动效；TDesign 控件与 GetX 路由先使用其已有交互/过渡，避免重做组件库动画。自定义过渡在 presentation 层同时响应 Android `disableAnimations` 与 iOS `reduceMotion`。具体数值和组件行为见 [动效规范](ANIMATION_SPEC.md)。

### Catalog

- `CatalogRepository` 提供素材和图片字节的统一读取接口。`PoseWearCatalogRepository` 通过上游首页发现带 hash 的应用脚本，再解析 poses/depths/costumes/anime/portraits 清单；`AiCostumeCatalogRepository` 用 Freezed DTO 解析站点 `data.json`，并按数据内的图片文件名从 GitHub raw 仓库读取原图和缩略图。`CombinedCatalogRepository` 并发加载两者，记录来源失败并返回成功来源的素材；所有素材图片仍通过同一个 Catalog Dio 请求。
- `CatalogAsset` 把来源字段映射为标题、双语提示词、分类、可用的服装性别元数据、缩略图/原图 URL、作者、许可、署名、成人标记和图片提交策略。姿势额外保存 `poseNumber / poseLine / poseCategory` 与按 `CatalogPoseRenderMode` 索引的 `poseMediaByRender`；仓储按相同原始 ID 合并白模 `poses` 与深度 `depths`，每种模式各自保留缩略图、原图和五角度数据。人像额外保存 `portraitSection / portraitHairLength / portraitHairStyle / isPopular / isFeatured`，直接来自 `sec / len / st / rk / rc`，不根据标题推断半身/全身或性别。PoseWear 人像标注 `CC0 1.0`；PoseWear 姿势/服装未注明再分发许可；AI Costume 男装标注 `lwmxiaobei (@linxiaobei888)` 与 `CC BY-ND 4.0`，完整画幅原样展示、不裁切。男装原图不会送给生成服务商，也不复制到仓库；自动灵感排除这批服装，手动带入时只附加双语文字描述。内衣与性感分类标记为成人向。
- 页面通过 `GalleryController.loadImage` 调用 `CatalogRepository.fetchImage` 获取目录图片字节，再交给 `ExtendedImage.memory` 呈现；Widget 不直接发网络请求。图库卡片先请求缩略图，失败时回退至原图；详情和试穿中允许提交的 PoseWear 素材仍先请求原图，失败后回退到目录缩略图。AI Costume 图片通过 GitHub raw URL 读取，不请求其要求同源的 `/media/` 和 `/download/` Worker 路由。图库 Dio 的内存 LRU 上限为 16 MiB、单项 3 MiB、最长 7 天。
- `GalleryController` 在本机内存中按 60 条分页，并为姿势、服装和人像分别维护当前筛选状态。姿势的显示模式只切换同一资产的 `model/depth` 媒体；“全部/全身单人・标准系/上半身单人/全身单人・性感系/双人缠绵”来自 `line`，“动作分类”动态来自当前体系下的 `cat`，拍摄视角统一为正面、俯视、仰视、侧面和斜侧。人像的参考分区来自 `sec`，发长来自 `len`，发型来自 `st`，热门来自 `rk`。服装筛选组合明确性别与来源季节/主题分类。每个选项按其他已选条件计算真实数量；姿势数量单位为图片张数，卡片和列表总数为姿势组数。筛选匹配只比较来源结构化字段或 `CatalogAsset.tags` 的完整值，不使用标题、提示词或子串推断。`MaterialLibraryFilterPopover` 使用 TDesign `TPopoverAnchor`/`TPopoverController` 锚定在筛选按钮下方，并关闭指向箭头；面板最高为屏幕高度 72%，内容独立滚动。草稿在用户点“完成”时一次提交，取消/外部点击不提交，重置会清空当前分类条件并关闭 18+。成人内容开关位于同一个浮层内并参与提交，18+ 状态与已选条件数共同决定按钮激活样式和角标。灵感生成始终排除成人向条目。搜索只在独立搜索路由应用，搜索页从素材库入口打开并跨分类查询；图库与服务商搜索共用带紧凑 `TInputThemeData` 的 `PoseWearSearchField`，在 48 dp 工具栏内保持文字垂直居中。素材收藏、最近浏览和提示词组合已移除，打开详情不写入任何持久化状态。
- 有可用图像服务商时，GalleryController 在应用进程启动后从非成人目录生成三组互不重复的服装、姿势和人像参考，并立即初始化三页占位后通过 `Future.wait` 并行请求三套结果。每次冷启动都会重新请求；不读取旧灵感快照，底部 Tab 切换只复用当前 GetX controller 的内存状态。每套使用设置中的默认生图模型，按自身目录元数据构造完整穿搭提示；`GenerationGateway.maximumReferenceImagesFor` 告知该 provider 每套可接收的目录参考图数量。开启提示词优化且默认文本模型支持识图时，每套独立调用 `PromptOptimizationGateway`，把该套参考图、角色和草稿交给文本模型，在收到详细提示词后再调用生图 adapter；即使目标生图模型不接收参考图，文本优化仍可只依据目录描述执行。优化失败回退原始提示词，三套的优化和生成互不串行阻塞；生成成功后的本机抠图在 service 内串行，避免并发占用原生分割引擎。结果页使用 `PageView` 支持手势切换，左右两侧各有一个 44 dp TDesign 圆形按钮并固定在媒体区域垂直中心；首尾页禁用对应箭头，程序化切页在减少动态效果时改为直接跳页。AI Costume 男装不参与自动灵感，也不上传其图片；试穿中手动选择男装时只把本地化描述写入 prompt。
- `PoseWearAngleDto`、`PoseWearCatalogItemDto`、`AiCostumeCatalogManifestDto`、`AiCostumeCatalogItemDto`、清单 envelope、`ProviderProfile` 和模型路由对象使用 Freezed + json_serializable；`fromJson`/`toJson` 由 `build_runner` 生成，输出为 `*.freezed.dart`/`*.g.dart`。生成图历史与素材状态模型已移除。

CatalogAsset 最少包括 id、kind、titleZh、titleEn、category、gender、tags、promptZh、promptEn、thumbnailUrl、imageUrl、angles、sourceUrl、author、license、attribution、maturity 和 imageMayBeSentToProvider；姿势另有 `poseNumber / poseLine / poseCategory / poseMediaByRender`，人像另有 `portraitSection / portraitHairLength / portraitHairStyle / isPopular / isFeatured`。

### Studio 与 Generation

- `StudioController` 管理工作流步骤和状态：人物图、服装图、姿势图、可选描述、选中生成模型、生成参数与结果。Presentation 顺序为人物、服装、姿势、描述、确认；人物照片缺失时不能进入生成，服装/姿势可跳过，空描述使用本地化默认提示词。AI Costume 男装目录项通过 controller 将描述附加到提示词并清除已选服装图，确保其授权图片不会进入 GenerationRequest。
- 前三步的空状态由一个 imagegen 绘制的通用问号 WebP 呈现；不根据人物、服装或姿势类别展示示例图片/图标。用户选择后再以所选图像替换占位，确认页的空素材卡片复用同一资源。图标通过 `Assets.icons.questionPlaceholder` 强类型引用，避免把示例素材混入用户输入。
- 确认页用可横向滚动的素材卡片汇总选择结果；内容从 AppBar 下方顶部开始排列，`AnimatedSwitcher` 使用填满可用高度的顶部对齐 Stack，不能按内容高度垂直居中。标题栏右侧使用 `PoseWearIconButton` 承载 28 px `Assets.icons.restart`，保留 48×48 触控区。点击卡片打开 TDesign `TActionSheet`，由用户选择系统照片上传或从对应目录重选。生成描述在汇总页仍可编辑；模型选择列出所有已启用、配置完成且模型能力包含图片输出的 `profile + model` 组合，切换后通过 `StudioPreferencesRepository` 持久化 `ModelSelection`。最近使用项优先，没有有效历史值时才使用设置中的默认生图模型。
- 结果页只显示一张生成图，不添加灰色外部底盒，并保留返回、分享、保存操作。分享使用主题色填充的 TDesign `TButton`，保存使用幽灵样式；两者都先打开同一格式面板选择“成图”或“穿搭海报”，分享在用户选择后交给 Android/iOS 系统分享面板，保存仅在用户确认后把所选格式写入系统照片图库，并明确说明不建立应用内历史。成功生成不会自动保存；结果只保留在当前 `StudioController` 内存。生成成功时用 `/studio/result` 替换 `/studio`，因此返回直接回到试穿前页面。
- 生成开始时 `StudioController` 将 `generationProgress` 从约 3% 渐进提升并封顶 94%，媒体区显示点阵与百分比，底部生成按钮保持可见但禁用。服务商返回成功后，如果用户没有明确要求其他背景，controller 继续在设备端抠图；只有 `BackgroundRemovalService` 完成，或失败后确认回退原图时，才将进度设为 100%，随后页面切换到结果路由。服务商错误或超时停在当前预估进度，不显示成功状态。
- ImagePreparationService 读取用户选择的图片，限制像素和文件大小，生成所需编码；过程数据优先保留在内存。
- ProviderCatalog 保存随应用发布的、可扩展的非敏感厂商预设；设置页每次选择并添加一家，也可创建自定义图像 API endpoint。预设只含 providerId、显示名、公开 Base URL、协议类型及默认模型，不含 API Key。厂商目录页只显示标题、搜索入口、供应商 Logo 列表与自定义 API 入口；搜索进入独立路由。已确认的公开地址随预设填入：OpenCode Go、Vercel AI Gateway、ModelScope 与百度千帆分别依据[官方 OpenCode 端点文档](https://opencode.ai/docs/console/harnesses/)、[Vercel AI Gateway API 文档](https://vercel.com/docs/ai-gateway/sdks-and-apis)、[ModelScope API-Inference 说明](https://www.modelscope.cn/headlines/article/436665)和[百度千帆 OpenAI SDK 接入文档](https://cloud.baidu.com/doc/qianfan-docs/s/Fm9l6ocai)。需要用户项目/区域/账号/自托管参数的地址不能猜测，保留可编辑配置。目录目标覆盖 50+ 厂商、聚合平台和网关/中转服务；目录数量不代表每家都有图像模型。
- 单家添加按 providerId 与 endpoint 幂等处理：若已存在则打开或提示现有 profile，不覆盖用户凭据、模型选择或自定义 endpoint。每个 provider 独立配置；不提供一次添加全部预设的入口。
- Provider 预设名录与图像模型能力分开：只有经官方文档核实的图像生成/编辑模型才展示相应能力；不得因 provider 支持聊天 API 就推断其支持图片生成。
- ProviderProfile 保存用户自己的 endpoint、`hasApiKey` 状态和多个 `ProviderModelConfig`。每个启用模型分别保存 ID、显示名、文本/图片/视频输出能力和图片输入（识图）能力；旧版单模型 profile 首次读取时从 `model + modelCapabilities` 迁移为单条启用项。安全存储键由 profile id 派生，API Key 本体单独写入平台安全凭据 adapter，不能进入配置导入/导出内容或普通设置文件。
- `DirectGenerationGateway` 通过 providerId 注册表选择独立 ProviderAdapter，具体实现位于 `data/providers/adapters/`。首批包含 OpenAI Images、Google Gemini、火山方舟 Seedream、阿里云百炼 Qwen-Image、Stability AI、Agnes AI 与自定义兼容端点；后续预设按厂商图像 API 官方文档持续增加。
- 服务商预设可提供初始模型建议，例如 OpenAI `gpt-image-2.6-sunburst`、Gemini `gemini-3.1-flash-image`、Seedream `doubao-seedream-5-5-261028`、Qwen `qwen-image-3.0-pro`、Stability `core`、Agnes `agnes-image-2.5-flash`。真实可用性以账户目录或用户手动模型 ID 为准。`ProviderSettingsController` 另外维护应用级默认文本模型和默认生图模型，二者均为指向已启用项的非敏感 `ModelSelection(profileId, modelId)`，默认模型失效时自动回退到可用启用项。
- ProviderAdapter 按服务商生成鉴权头、端点、请求体与解析结果。可复用 HTTP 和低层编码工具，但厂商适配器、协议差异和错误映射彼此隔离；不能因为聊天端点兼容 OpenAI 就假定图像生成/编辑端点、异步任务或参考图字段相同。
- `ProviderModelCatalogRepository` 独立负责获取服务商实时模型目录，`ProviderSettingsController` 在进入已有凭据的配置页时自动读取；首次配置时，用户提交新填的 API Key 后立即尝试读取，也可手动刷新。Widget 不持有 Dio、不读取安全凭据；controller 优先使用本次编辑期间的内存密钥，否则经 `ProviderRepository` 读取已保存密钥。Freezed + json_serializable DTO 解析 OpenAI 兼容 `data`、Gemini `models` 和 OpenRouter 图片模型目录结构。
- 模型发现按厂商接口区分：OpenAI 兼容端点与多数 Bearer 服务尝试 `GET /models`；OpenCode Go 使用官方版本化列表 `/v1/models`；Gemini 请求 `GET /models`、通过 `x-goog-api-key` 认证并按 `nextPageToken` 分页；OpenRouter 请求 `GET /images/models` 并读取 `architecture.output_modalities`。Anthropic 使用其 `x-api-key` 和版本头读取 `/models`。Stability AI 当前生成 adapter 固定调用 Core endpoint，未提供模型目录读取，因此继续允许手动配置。
- 实时模型结果只说明该账户或服务端返回了这些 ID，不等同于本应用支持调用它们。目录解析把 `output_modalities`、`architecture.output_modalities`、嵌套 `modalities.output`、模型 `type`、`supportedGenerationMethods` 与核实的模型系列合并为文本、图片、视频输出能力，并把模型元数据或已核实系列中的图片输入映射为“识图”；UI 用 TDesign `TTag` 显示这些标签，未得到依据时显示“能力未声明”。模型启用面板允许多选文本、图片、视频和识图文本模型；默认文本模型候选要求文本输出，默认生图模型候选同时要求 profile 图生图 adapter 已核实且有图片输出能力。OpenRouter 等未接入生成 adapter 的模型仍可启用为文本优化器。空列表、权限拒绝、网络错误和不支持的目录接口都映射成双语提示，并保留手动输入模型 ID。
- OpenCode Go 的 `deepseek-v4.1-flash` 使用 `chat/completions`；其目录元数据把输入声明为文本及多种图片格式，但输出模态只有文本。官方文档同时说明 OpenCode 的图像模型不会出现在 `/models`，需使用 Console Key 调用原生 Images API，或由 `generate_image` 工具选择独立图像模型。My Style 现在把文本编排模型与图像生成模型作为两个独立配置：DeepSeek 等识图文本模型可进入“默认文本模型”和提示词优化候选，生图阶段仍必须选择有图片输出能力和已验证 adapter 的模型，不能把 DeepSeek 标成像素图生成器。`DirectGenerationGateway` 同时实现 `PromptOptimizationGateway`，按服务商协议请求 Chat Completions、Gemini 或 Anthropic 文本接口；优化超时、鉴权、额度或格式失败只回退原始提示词并记录 warning，随后生图阶段仍按正常能力校验执行。
- `SharedPreferencesModelRoutingRepository` 使用 `models.routing.preferences.v1` 保存默认文本模型、默认生图模型和 `optimizePromptWithTextModel` 开关。提示词优化仅当开关开启、默认文本模型配置完成且支持图片输入时生效；灵感和试穿使用同一判定。开关缺少可用识图模型时由 TDesign `TSwitch` 显示禁用态，用户改选纯文本模型后自动关闭，避免保存不可执行状态。
- 模型目录请求使用 HTTPS，API Key 放在认证请求头中，不放入 query；`DioLogInterceptor` 只记录脱敏 URL、方法、状态与耗时，绝不记录 headers 或响应正文。临时输入的密钥只在模型请求期间保留在内存；只有用户保存配置时才写入 Android Keystore/iOS Keychain。
- Agnes AI 适配器使用 Base URL `https://apihub.agnes-ai.com/v1`、Bearer 鉴权和模型 `agnes-image-2.5-flash`，请求 `POST /images/generations`。图片编辑将 Data URI 图片数组放在 `extra_body.image`，并解析 `data[].url` 或 `data[].b64_json`；细节依照对应模型文档，不能从聊天接口格式推断。
- 每个 adapter 声明 `ProviderCapabilities`，当前包含文生图、图生图和最大参考图数量；GenerationGateway 在发请求前拒绝不支持的输入，Studio 用双语错误状态提示用户。
- GenerationGateway 接收标准化 prompt/profile/photo 参数并返回 `Future<GenerationResult>`；请求直接由客户端发送至选定厂商，不经 PoseWear 服务或统一第三方中转。
- 灵感和试穿的本地提示词模板默认要求带真实 Alpha 通道的透明背景，并禁止白色/灰色伪透明底、场景、地面、道具或彩色背板。试穿提示词同时写入条件规则：用户明确描述其他背景或环境时遵循该要求，否则输出透明背景。文本提示词优化系统指令使用同一规则，避免优化阶段把透明背景改写回白底或实景。服务商对 Alpha 的支持不受客户端控制，因此透明流程还会在生成返回后调用 `BackgroundRemovalService`；灵感每套都处理，试穿仅在没有识别到自定义背景要求时处理。抠图失败只记录 warning 并保留服务商原图。
- Gateway 将网络、超时、鉴权、额度、审核拒绝、参数和不支持的输入映射为统一展示状态；任务取消尚未实现。
- 灵感结果只在 `PageView` 中显示透明主体，左右箭头和页内页码为仅有的媒体覆盖控件；不渲染旧 Tag、说明文字或照片渐变层。三套结果及其参考 ID 不写入本地快照，应用进程启动时总是生成新的一组；GetX controller 在底部导航切换期间保留内存结果，避免重复请求。试穿结果同样直接叠加主题页面背景，不套白/灰外部画布。

### LocalStorage

| 数据 | 保存方式 | 默认策略 |
|---|---|---|
| API Key | 每个 provider profile 对应的凭据通过安全存储插件 adapter 使用 Android Keystore / iOS Keychain | 用户主动输入后保存；预设只存 credentialRef；可按供应商移除 |
| 厂商预设与用户配置 | 本机 ProviderCatalog 元数据和非敏感 ProviderProfile | 预设不含密钥；自定义 URL/model 可编辑和删除 |
| 默认模型与提示词优化 | `SharedPreferencesModelRoutingRepository`，键 `models.routing.preferences.v1` | 保存默认文本/生图 `ModelSelection` 和布尔开关；只接受当前已启用模型，失效时自动回退并重写 |
| 主题、语言、筛选偏好 | 本机偏好存储插件 adapter，由 GetX settings controller 调用 | 本地保存 |
| 试穿最近使用模型 | `SharedPreferencesStudioPreferencesRepository` | 保存非敏感 `profileId + modelId`；没有有效历史值时使用默认生图模型，再回退第一个已配置可生成模型 |
| 输入照片 | 内存或平台临时文件 | 不写入数据库，不建立生成历史 |
| 生成结果 | `StudioController` 当前进程内存 | 不自动保存；分享或保存后分别交给系统分享面板和系统照片图库，离开结果后不保证恢复 |
| 灵感结果 | GetX `GalleryController` 当前进程内存 | 应用进程每次启动自动生成三套；不写每日快照、图片副本或其他灵感缓存；底部导航切换复用当前结果，冷启动或用户主动再生成才请求服务商 |
| 目录 HTTP 缓存 | `dio_cache_interceptor` 的 `MemCacheStore` | 16 MiB LRU 上限、每条最多 3 MiB、最多保留 7 天；只在当前进程内缓存，可再下载；不缓存用户照片和生图请求 |
| 诊断日志 | 应用私有 support 目录 `logs/posewear.log` | 控制台与本地文件双输出；单文件 1 MiB，最多保留 5 个归档文件；不上传 |

持久化实现必须封装在 Repository/Storage adapter 后；Android 与 iOS 的安全凭据能力分别通过平台适配器访问。照片和 API Key 不进入应用日志或厂商预设。

## 4. GetX 与 TDesign 职责边界

| 能力 | 首选实现 | 边界 |
|---|---|---|
| 页面状态与依赖生命周期 | GetX `GetxController`、Bindings | Controller 组织状态和调用 use case；业务规则不依赖 GetX。 |
| 路由与返回行为 | GetX 命名路由 | 路由配置统一管理 Android 系统返回和 iOS 页面/边缘返回；图库搜索、服务商搜索及其他二级页面统一注册在 `AppPages`，路由参数使用明确类型。 |
| 主题与语言 | GetX Controller、GetX `Translations`/locale/theme API | GetX 管理所选值和切换；TDesign token 与组件主题负责视觉呈现。 |
| 日志 | `logger` + GetX 注入的 `AppLogger` | trace/debug 用于低频诊断，info 记录正常流程和请求摘要，warning 记录可恢复/拒绝，error 记录失败，fatal 记录无法继续的启动错误；所有消息使用标签和闭包懒求值。 |
| 控件、表单和反馈样式 | TDesign Flutter | 使用现成控件和公开主题参数；TDesign 缺少适用控件时，再评估其他 Android/iOS UI 插件。 |
| 产品图标文件 | imagegen 图稿、FlutterGen 自动生成引用 | `Assets.icons.*` 强类型资源引用由 `flutter_gen_runner`/`build_runner` 从 `pubspec.yaml` 自动生成；`PoseWearGlyph` 通过 `ExtendedImage.asset` 读取本地 WebP 并用 TDesign 语义色着色。TDesign 内置图标入口显式关闭或传入本地图像，不使用 Flutter `Icon`、`Icons`、`IconData` 或图标字体。Android API 26 及以上使用纯黑背景层和 WebP 前景组成 adaptive icon，旧版使用 192×192 WebP；iOS AppIcon 静态引用单张 imagegen 1024 PNG。 |
| 生成图抠图 | `native_cutout`，经 `BackgroundRemovalService` | 服务商返回后完全在设备上运行 Android ML Kit 或 iOS Vision 主体分割，输出透明 PNG；图片不上传。Android 模型按需下载，iOS 需 17+ 真机；模型不可用或处理失败时保留原图并记录 warning。 |
| 页面图片显示 | `extended_image`、`photo_view`、`dio_cache_interceptor` | 均支持 Android/iOS、纯 Dart。`extended_image` 用于常规 asset/memory 图片显示；`photo_view` 只负责全屏双指缩放、平移、双击缩放和多图切换；`dio_cache_interceptor` 在 CatalogRepository 的 Dio 数据层提供 16 MiB 有界 LRU 缓存（Apache-2.0），不在 Widget 中直接请求网络。 |
| 系统相册、文件和凭据 | Android/iOS 插件，经 `core/platform` 封装 | 业务层只依赖本项目定义的 interface，不直接依赖插件 API。 |

每项新功能先检索 TDesign 和适配 Android/iOS 的第三方库/插件，评估功能覆盖、无障碍、隐私/安全、许可、维护和平台差异。没有适合依赖或候选无法满足约束时，才实现最小的自定义部分并记录理由。GetX 与 TDesign 各司其职，不为同一类状态引入第二套状态/路由/国际化框架。

### 4.1 日志与资源代码生成

- 日志由 `logger` 提供，采用 `ProductionFilter` 让所有级别在 Android/iOS 客户端持续生效，不按 build mode 区分；`SimplePrinter` 输出时间和文本等级。
- 输出写入系统控制台及应用私有 support 目录；`AdvancedFileOutput` 使用 `logs/posewear.log`，每个文件上限 1 MiB，最多保留 5 个归档文件。日志不接入云端、遥测或崩溃收集服务。
- 正常业务事件用 info；调试细节用 debug/trace；可恢复、参数/鉴权拒绝用 warning；服务端 5xx、证书与意外错误用 error；阻止应用启动的错误用 fatal。取消操作记录为 debug。
- 资源强引用由 FlutterGen 生成：`dart run build_runner build` 根据 `pubspec.yaml` 中的 assets 生成 `lib/gen/assets.gen.dart`。生成代码不得手改；不使用脚本绘制或生成图标图稿。
- Dio 请求日志只输出 HTTP method、移除所有 query 值的 URL 摘要、状态、耗时和错误类型；body、headers、密钥、图片字节、完整提示词及服务商响应不入日志。

### 4.2 图片展示

- `extended_image` (`^10.1.0`) 用于图片呈现；`PoseWearGlyph`/`PoseWearBrandMark` 使用 `ExtendedImage.asset` 读取 FlutterGen 资源路径，图库列表由 `GalleryController`/`CatalogRepository` 下载字节后使用 `ExtendedImage.memory`，Studio 页面也用 `ExtendedImage.memory` 显示用户选择的照片和生成结果。Widget 不直接访问网络。
- 所有内容图片使用 `BoxFit.contain`，按容器完整显示画幅，不裁切人物、服装、姿势或生成结果。素材详情有多角度数据时由 TDesign `TSwiper` 呈现，左右按钮、`1/N` 页码和全屏按钮覆盖在媒体区上；1–3 个角度标签作为等宽 TDesign 按钮排列在轮播下方，超过 3 个时使用固定宽度按钮横向滚动并移除末端空白，由 `GalleryController.selectedAngleIndices` 保存当前角度。没有角度数据时保持单图。
- `PoseWearImageViewer` 是全屏查看入口：目录图片先由 `GalleryController.loadImage` 读取原图并在失败时回退缩略图，再以 `MemoryImage` 传给 `photo_view` 的 `PhotoViewGallery`；灵感结果、已选试穿照片、生成结果，以及导出面板中的成图、海报预览和参考缩略图直接传内存字节。查看器支持多图左右切换、双指缩放、平移、双击缩放、单击图片关闭和 Android 返回。顶部只保留只读标签与页码，不显示关闭按钮；装饰性图标和品牌 Logo 不进入图片查看器。
- `dio_cache_interceptor` (`^4.0.7`) 给图库 Dio 添加 `MemCacheStore`，设置 16 MiB 总容量、3 MiB 单项上限和 7 天最大缓存时间；网络失败时可使用缓存结果。它只缓存图库 GET 响应，不缓存用户照片或生图请求。该包支持 Android/iOS，Apache-2.0，纯 Dart；文件型 `flutter_cache_manager` 是替代方案，但当前内存缓存可控制占用且无需另加磁盘缓存生命周期管理。
- `native_cutout` (`^0.4.0`) 由 `NativeCutoutBackgroundRemovalService` 封装为 `BackgroundRemovalService`。插件把输入临时文件交给 Android ML Kit Subject Segmentation 或 iOS Vision，输出透明 PNG；服务在 App 启动时后台预热，模型下载完成后持续检查 Play Services 是否真正可用，并在进入分割前共享同一个准备 future。服务内部串行处理多套灵感，避免同时启动多个原生分割任务。Android 离线和下载失败均回退原图；iOS 运行时要求 iOS 17+ 真机。该插件 MIT，不向外部服务上传图片。
- 已选择照片的预览设置 `clearMemoryCacheWhenDispose: true`，在预览 Widget 移除时释放图像缓存。试穿 Controller 在生成操作期间持有用户选定的本机照片或许可允许的图库素材，并只在用户发起生成时发送给所选服务商；灵感 Controller 仅在有可用服务商时自动选取并发送非成人目录参考图。AI Costume 图片策略为 `imageMayBeSentToProvider: false`，图库展示仍可读取图片，但试穿只接收该素材的文字描述。
- 当前图库显示 PoseWear 和 AI Costume 上游的远端目录图片，不将上游图像复制到项目。`CatalogRemoteImage` 通过 `GalleryController.loadImage` 请求数据，并用 `ExtendedImage.memory` 处理显示/解码状态；`dio_cache_interceptor` 提供有界内存 HTTP 缓存。未来若更换目录来源，应继续在数据适配层管理 URL、缓存规则和许可元数据。

## 5. 生成数据流

```mermaid
sequenceDiagram
  participant U as 用户
  participant S as Studio
  participant P as ImagePreparationService
  participant T as 默认文本模型
  participant G as GenerationGateway
  participant A as ProviderAdapter
  participant R as 服务商
  participant C as BackgroundRemovalService
  U->>S: 选择本机照片或图库素材、编辑提示词
  S->>U: 显示默认/本次生图模型和将发送的输入
  U->>S: 点击生成
  S->>P: 校验并压缩选中图片
  P-->>S: 生成临时图片数据
  opt 提示词优化开启且默认文本模型支持识图
    S->>T: 参考图、角色与草稿提示词
    T-->>S: 详细提示词；失败则回退草稿
  end
  S->>G: GenerationRequest(profile + model, prompt, photos)
  G->>A: 选择适配器
  A->>R: HTTPS 请求和用户 Key
  R-->>A: 图片结果/错误
  A-->>G: 统一结果
  G-->>S: 状态、图片或错误
  opt 未明确要求其他背景
    S->>C: 服务商结果、MIME type
    C-->>S: 透明 PNG；失败则返回原图
  end
  S->>U: 在内存中展示最终结果
  opt 用户选择分享或保存
    S->>U: 通过系统分享面板或系统照片图库交付所选成图/海报
  end
```

## 6. 数据与素材更新

1. 导入工具读取获准来源并生成统一目录 schema。
2. 校验 URL、尺寸、双语字段、作者、来源、许可、署名要求及内容分级。
3. 对只有公开访问但许可不明的素材，默认保留来源链接，不复制到仓库或自有 CDN。
4. 发布目录 manifest 的版本号及校验摘要；客户端缓存元数据和适量缩略图。
5. 失效图片显示重试和原始来源链接，不阻塞其他目录内容。

## 7. 安全、隐私与韧性

- API Key 只在用户设备设置，绝不进源代码、埋点或分析日志。
- Agnes AI 官方概述要求不要把 API Key 暴露在前端客户端代码。移动端直连时仅接受用户主动输入的个人 Key，并使用 Keystore/Keychain 存储和脱敏；平台安全存储不能消除设备运行时/逆向提取风险。启用该供应商前需复核其当前移动端调用政策并在设置页说明风险，不得将固定 Key 编译进 App。
- ProviderCatalog 的导入/新增操作只带非敏感供应商信息；API Key 必须单独输入，永不随预设、分享或导出。
- 生成请求包含用户明确选择的照片、素材图、提示词和参数；点击前显示目标服务商与隐私说明。
- 默认不上传照片到 PoseWear 自有存储；生成图不写入应用私有历史。应用不保存素材收藏、浏览记录或提示词组合，删除本地状态不会影响远端图片。
- 提示词改写只改善正常时尚场景表达，不得试图规避模型安全策略。
- 网络层设置超时、取消和有限重试；只有幂等的目录 GET 可以自动重试。生成 POST 不在不透明失败后自动重发以免重复扣费。
- 大图加载采用缩略图优先、尺寸限制和释放临时字节；错误面板展示可执行的下一步，不含敏感数据。

## 8. Android 与 iOS 移动端差异

- 两个平台共用图库、详情、设置和试衣工作台的移动页面。底部左侧 TDesign 圆角胶囊和右侧圆形试穿入口只属于 `HomeShellPage`；设置作为第三个根 Tab 保留这两项，AI 支持等二级路由以及 `/studio`、`/studio/result` 隐藏它们。安全区与系统手势区始终留白。
- 针对窄屏、系统安全区、键盘弹出和横竖屏变化调整内容可见区域；大屏手机维持受限宽度的单列应用壳，不展开为网页式多栏布局。
- Android 使用系统返回键/手势；iOS 使用应用导航返回和边缘返回手势。两者都恢复应用路由与工作台状态。
- 图片选择、分享/保存和安全凭据访问使用各自平台能力，通过 adapter 隔离，不改变业务规则。
- 在 Android 与 iOS 分别检查权限文案、后台/前台生命周期、减少动态效果、照片读写和应用缓存行为。

## 9. 首版范围状态

- 图库当前读取 PoseWear 的五类远端清单和 AI Costume 的公开目录 JSON；男装缩略图/原图从 `lwmxiaobei/ai-costume` GitHub raw 路径读取。AI Costume 这 1,200 张是虚构男装服饰图，不包含人物或男性面部。图片按 CC BY-ND 4.0 保留作者、来源、许可链接，只以原样展示，不发给模型；服装文字描述可进入试穿提示词。内衣与性感分类默认作为成人向过滤。PoseWear 解析使用页面脚本中的 manifest 路径；两套远端目录均需关注上游数据路径变化。
- 试穿用 `image_picker` 接收用户照片，由 `dio` 调用用户选择的服务商；生成结果仅在当前进程内存中显示。用户确认后，所选成图或海报直接写入系统照片图库，不进入 app-private documents 生成历史；系统分享已接入 Android/iOS 系统面板。ZIP 导出和生成任务取消未实现。
- Stability AI adapter 仅支持文生图；带参考照片时明确返回不支持输入。
- Qwen-Image 的 endpoint 与 API Key 必须处于同一地域。Workspace 专属地址由用户在 Base URL 中完整填写，应用不会从地域字段拼接或改写域名。
- 当前应用 UI 图标均由 imagegen 技能绘制并以 WebP 保存，经 FlutterGen 生成的 `Assets.icons.*` 强类型引用、`PoseWearGlyph` 使用 `ExtendedImage.asset` 加载。试穿照片与结果预览使用 `ExtendedImage.memory`。原生 App Icon 使用完整留边的黑白时尚女性剪影；Android API 26 及以上以纯黑色背景层和 WebP 前景组成 adaptive icon，旧版使用 192×192 WebP，iOS AppIcon 使用 1024 PNG 单尺寸配置。FlutterGen 只自动生成资源引用，不生成图稿。TDesign 控件只用于没有显示图标字形的组件配置；输入框显式关闭密码显隐/清除按钮，标签显式关闭图标/关闭符号，对话框关闭内置关闭按钮，单元格关闭内置箭头，Toast 仅显示文字。
- 2026-11-24 已在 Android 11 OnePlus 6T 上核对图库素材带入、同角度缩略图回退、试穿四步、确认页模型选择、TDesign 来源动作面板、独立路由隐藏主导航及返回恢复。iPhone 18 Pro（iOS 27.2）模拟器构建、启动及首页截图核对通过；macOS 锁屏阻止了本轮 iOS 触控自动化，iOS 后续步骤尚未手工操作，且没有已配对 iPhone 做真机验收。进入 Android 灵感页时设备已有的 Agnes AI 配置自动触发并成功完成一笔灵感生成请求；本次没有手动触发试穿生成。服务商模型授权、参数及计费仍需由各自账户逐项确认。

