# 质量与 lint 约定

## 静态分析

根目录的 analysis_options.yaml 引入官方 flutter_lints 推荐集合，并加上以下规则：

- avoid_dynamic_calls：限制无约束的 dynamic 调用。
- avoid_print：避免把调试输出带入成品。
- prefer_single_quotes：统一 Dart 字符串格式。
- unawaited_futures：明确标注有意不等待的异步任务。

生成文件按后缀从分析中排除；手写源码不得整体忽略 lint。Flutter 官方推荐在 pubspec 中添加 flutter_lints，并在工程根目录用 analysis_options.yaml 引用它。

## 开发命令

完成 Flutter 工程骨架和依赖安装后使用：

    dart format .
    dart run build_runner build
    flutter analyze
    flutter test --reporter expanded

CI 可将格式差异和 analyzer error 作为阻断项。warning/info 只有在明确记录原因并提交最小范围修复/抑制时才能例外。

## 代码评审清单

- 页面状态、路由、主题切换和国际化统一使用 GetX；不并行引入第二套状态管理、路由、主题或文案国际化框架。
- 每个 `Obx`/`GetX` 的构建闭包都必须在同步构建期间直接读取所订阅的 Rx；`ListView`/`GridView` 的延迟 `itemBuilder` 中读取的 Rx 不会被外层 Obx 订阅，列表内的选中态应在单项 Widget 内各自建立 Obx。
- 人像卡片没有角度选择状态时，主图不可包在不读取 Rx 的 `Obx` 中；Widget 回归测试需覆盖无角度的人像卡片，并检查 `tester.takeException()`。
- PoseWear 人像目录的 `sec / len / st / rk` 是筛选事实来源，分别映射为参考分区、发长、发型与热门；不得根据标题推断半身/全身或性别。
- 图库搜索与服务商搜索共用 `PoseWearSearchField`；在 360 dp 窄屏尺寸输入/清除内容时不能出现布局异常，48 dp 搜索壳内的 `EditableText` 垂直居中。
- 所有 GetX 路径常量和 `GetPage` 注册集中维护在 `lib/core/app/routes/`；页面通过 `AppRoutes` 引用路径，不在 feature 页面写路由字符串。
- 持久化对象和 API/catalog DTO 使用 Freezed + json_serializable；嵌套 Freezed DTO 通过生成代码解析，调用模型 `fromJson`/`toJson`，不在仓储中手写对象字段 Map。生成文件为 `*.freezed.dart`/`*.g.dart`，修改模型后运行 `dart run build_runner build`。
- Widget 使用 TDesign 控件与主题 token；如有控件不在 TDesign 范围内，先评估适配 Android/iOS 的第三方 UI 插件。
- 所有产品图标必须由 imagegen 技能绘制。应用 UI 不使用 Flutter `Icon`、`Icons`、`IconData`、TDesign 字体图标或其他图标字体；仅使用 `assets/icons/` 的本地 SVG/WebP，并由 FlutterGen 从 pubspec assets 自动生成 `Assets.icons.*` 强类型引用。首版用 `ExtendedImage.asset` 显示 FlutterGen 资源，不需要 SVG 渲染依赖。原生启动图标也直接使用 imagegen 图稿；Android API 26 及以上使用带纯黑背景层的 WebP adaptive icon，旧版使用 192×192 WebP；iOS AppIcon 使用 imagegen 绘制的 1024 PNG 并由单尺寸 asset catalog 静态引用。禁止手工维护资源路径表或使用图稿生成脚本；新增/删除 WebP 后运行 `dart run build_runner build`。
- 根 `pubspec.yaml` 使用 `uses-material-design: true`，满足 TDesign Flutter 和其依赖 `easy_refresh` 对 Material Design 资源的声明。该开关仅用于依赖资源打包；代码审查仍须确认产品界面不使用 Material/TDesign 图标字形。
- 图标审核时检查所有产品图稿来自 imagegen、`lib/` 不含 `Icon(`、`Icons.`、`IconData` 或 `TIcons`，并检查所有资源路径均来自生成的 `Assets.icons.*`；TInput 清除/密码开关、TTag 图标/关闭符号、TDialog 关闭按钮和 TCell 箭头等入口显式关闭，依赖组件如有内置图标选项则传入本地 WebP。
- 产品图片展示使用 `extended_image` 的 `ExtendedImage.asset`/`ExtendedImage.memory`，不要重复实现图片的解码/呈现状态。用户选择照片的预览须在 Widget 释放时清理缓存；远程目录图片由 controller/repository 请求，使用 `dio_cache_interceptor` 的有界 LRU 内存缓存（当前 16 MiB 总量、3 MiB 单项上限、7 天），Widget 不直接使用 `ExtendedImage.network` 或其他网络图片控件。所有内容图片使用 `BoxFit.contain`，不得裁切素材或生成结果；装饰性图标、App Logo 和海报排版中的非内容图片不受此条影响。
- 全屏图片查看统一调用 `PoseWearImageViewer`：目录图片先经 controller/repository 读取原图并回退缩略图，灵感/试穿及导出面板预览直接传内存字节，随后交给 `photo_view` 的 `PhotoViewGallery`。必须验证多图左右切换、双指缩放后的实际比例、平移、双击缩放、单击图片返回和系统返回；查看器不显示关闭按钮。全屏查看失败时显示 TDesign Toast 并保留原页面状态。
- 每个 CatalogAsset 保留来源、作者、许可、署名、成人标记、性别和图片提交策略。AI Costume 男装图片采用 CC BY-ND 4.0：只按原样显示，生成请求只可包含其服装文字描述；不得把该来源图片作为试穿或灵感的参考图片发送给模型。该站点图片 Worker 要求同源 `Origin`/`Referer`，不得伪造请求头或代理绕过限制；应用从公开 GitHub raw 图片路径读取。
- 统一使用 `logger`，所有日志采用闭包懒求值和 `[ClassName]` 标签。trace/debug 用于必要的流程诊断，info 用于正常业务节点与请求/响应摘要，warning 用于可恢复或被拒绝的操作，error 用于服务端/本机执行失败，fatal 用于阻止启动的错误；取消等预期情况记 debug。项目不按开发/正式环境切换日志配置。
- Dio 请求/响应日志仅含方法、已脱敏 URL、状态码、耗时和错误类型；不记录 headers、请求/响应正文、API Key、用户照片二进制、完整提示词、服务商原始异常文本或堆栈。日志只进入控制台和应用私有目录，不上传。
- GetX controller 保持应用/feature 状态与交互职责，通过 use case/repository 处理异步和持久化，不直接访问 HTTP、凭据或文件系统。
- 所有异步路径处理加载、空、错误、取消和重试状态。
- 灵感页在应用进程启动后仅在存在 `isReady` 图像服务商时发起新生成；抽取三组互不重复的非成人素材参考，立即显示三页占位，并行发起三个独立请求，并按 adapter 的最大参考图能力分别限制每套图片数量。底部导航切换不得触发重生成，也不得读取旧快照。某套完成不得阻塞其他页面的更新。没有服务商时不产生网络生成请求；目录引用图片不能与用户本机照片混淆，错误和日志均不包含提示词或图片字节。
- 素材库标题行搜索入口只进入独立跨分类搜索路由；素材库分类/细分筛选不得受搜索框残留关键词影响。灵感默认提示词必须要求真实 Alpha 透明背景；试穿提示词和文本提示词优化执行“未指定背景则透明，显式指定则遵循用户描述”的统一规则，结果视图不得再包固定白色或灰色画布。服务商返回图片后必须经 `BackgroundRemovalService` 在设备端抠图：灵感三套全部处理，试穿跳过显式自定义背景；失败回退原图并记 warning，不得把抠图失败误报为生成失败。
- 删除服务商等破坏性二次确认优先使用 TDesign `TDialog` 与 destructive `TDialogAction`，不自制重复对话框。
- 交互动效使用 [ANIMATION_SPEC.md](ANIMATION_SPEC.md) 中的 token；通过 `MotionTokens.shouldReduce(context)` 处理 Android `disableAnimations` 与 iOS `reduceMotion`，检查快速重复操作和路由返回。
- 图片操作限制大小，并在页面销毁/任务取消时释放临时资源。
- API Key、用户照片、完整提示词和服务商原始响应不写入日志。
- 多厂商预设只包含非敏感信息；API Key 单独输入并由安全凭据 adapter 管理，不进入预设导入/导出、普通配置文件或编译产物。
- 服务商配置页优先自动读取可用模型目录，并用 TDesign 底部弹出面板多选启用；测试 Gemini 分页模型目录、OpenRouter `output_modalities` 与 OpenAI 兼容 `/models`。模型目录请求失败时显示本地化原因并保留手动输入；输出能力与图片输入能力分开保存，不能把返回的聊天模型推断为图像生成模型。表单顺序固定为 Base URL、API Key、模型配置；所有输入框获得焦点时显示完整圆角边框。API Key 必须放认证请求头，不能出现在 URL、日志、响应正文摘要或持久化普通配置中。
- 模型选择 UI 必须根据 `output_modalities`、`architecture.output_modalities`、嵌套 `modalities.output`、模型类型、生成方法和核实过的模型系列显示文本、图片、视频 TTag；不能把“输入支持图片”误写成“输出支持图片”。测试需覆盖三种标签、能力未声明、图片 adapter 禁用非图片模型，以及 360 dp 窄屏弹出面板无溢出。
- 默认文本模型和默认生图模型分别从“已启用且能力匹配”的模型中选取；设置页必须显示当前值、模型 ID 和能力标签，模型能力或配置失效时自动回退。测试覆盖无效 selection 被拒绝、纯文本模型不能启用识图优化、删除或禁用模型后默认项重算，以及 360 dp 窄屏设置页无布局异常。
- 提示词优化开关只在默认文本模型配置完成且支持图片输入时启用。灵感和试穿开启后都必须先调用 `PromptOptimizationGateway`，再调用生图模型；灵感三套分别优化，生图模型不接收参考图时仍可用目录描述优化文本。优化失败必须回退原始提示词并继续生图，日志只记录 provider/model 标识、调用结果和耗时，不记录完整提示词或图片字节。
- OpenCode Go 的 `deepseek-v4.1-flash` 是文本输出、图片输入模型，测试必须确认它能进入默认文本模型和提示词优化候选，但不能进入生图模型候选。文本编排与图像生成必须是两个显式选择、两个独立能力检查；任一阶段失败都保留可理解状态，不能把 DeepSeek 描述成像素图生成器。
- 验证供应商目录逐家添加和自定义 endpoint 流程：重复的 providerId/endpoint 不得重复创建或覆盖 API Key、模型选择和自定义配置；不得出现默认批量添加全部供应商的入口。只有完成必要凭据、区域和图像能力配置的 provider 才能标记为可用。
- 每个图像服务商都有独立 adapter 和能力声明；评审时根据该厂商官方文档核对 Base URL、图像端点、参考图格式、异步行为及区域限制。
- Agnes AI 接入要核对其图像模型专用文档和移动客户端 Key 政策；不能只凭 OpenAI 风格兼容说明推断图像接口格式。
- Android/iOS 插件只从 `core/platform` 统一 service interface 访问，feature 不直接依赖平台通道。
- GetX `Translations` 同时维护简体中文和英文；若 TDesign 控件使用单独的 locale 配置，也要同步维护。
- 试穿流程由人物、服装、姿势、描述、确认五步组成；人物照缺失时禁用继续并阻断生成，服装/姿势和描述可跳过。确认页卡片可横向滚动，点击卡片打开 TDesign 底部来源选择；描述可编辑，模型弹出面板只列出已启用且配置完成、支持图片输出的具体模型，并显示文本、图片、视频或识图能力标签。最近使用模型有效时优先恢复，否则采用设置页默认生图模型。
- 确认页的内容必须从 AppBar 下方顶部开始排列；`AnimatedSwitcher` 使用填满可用区域的顶部对齐 Stack，Widget 测试应检查“已选素材”的顶部坐标，防止内容再次被垂直居中。标题栏重来按钮使用 28 px 的 `Assets.icons.restart` 与 48×48 触控区，不显示旧的“编辑步骤”文字。
- 人物/服装/姿势前三个步骤及确认页空素材卡片使用同一 `Assets.icons.questionPlaceholder`；无输入素材时不得渲染按类别制作的样例人物、服装或姿势。选中后预览必须显示实际用户选择的图片。Widget 测试应覆盖三个空步骤、问号占位语义和图片选择后的更新。
- 试穿结果页只显示一张生成图且不套灰色外部容器；生成成功不自动保存。分享使用主题色填充 TDesign `TButton`，保存使用幽灵样式，两者都先选择成图或海报格式；分享随后调用系统面板，保存仅在确认后直接写系统图库。导出面板必须显示“不建立应用内历史”。最终图、导出预览和参考缩略图都必须能打开全屏并点击图片返回。测试应检查两种格式的分享与保存路径、全屏预览、确认后才写入、海报输出，以及代码中没有生成历史页面、结果仓库或应用私有图片归档。结果路由替换工作台，返回直接回试穿前页面。
- 最近使用模型以 `profileId + modelId` 写入 `StudioPreferencesRepository` 对应的本机偏好，不保存 API Key；重进工作台验证恢复上次选择，无有效历史值或该模型已停用时使用设置中的默认生图模型，再回退第一个可用模型。
- 灵感和试穿 AI 生成等待应使用共享 `ImageGenerationPlaceholder`：浅色主题为白色系平色圆角画布与深色点阵，深色主题为黑灰画布与浅色点阵；固定点阵每颗点逐点旋转高亮，右下角显示品牌蓝预估百分比胶囊。高亮必须改变每颗点自身的透明度，不能在画布上覆盖扫描光或渐变光带。进度来自 GetX controller 的客户端估算，灵感三套分别推进且某套成功只把该页设为 100%，试穿单请求同样在成功前封顶 94%。界面与文档不得声称是服务商真实任务进度，失败/超时/取消不得显示完成。测试须覆盖明暗画布/点阵色向、三个请求同时启动、三页初始 loading、独立替换、切换加载页和试穿单请求渐进封顶。
- AI 生成点阵画布及胶囊从当前 TDesign 明暗 token 派生，并保持独立 `RepaintBoundary`；普通图片解码、目录列表和参考卡继续使用全局 TDesign `TSkeletonThemeData`。`MotionTokens.shouldReduce(context)` 生效时冻结点的亮度分布并停止数字位移动画，保留当前主题下的静态点阵、百分比及屏幕阅读器“图像生成预估进度”语义。
- App 以 edge-to-edge 绘制透明系统栏并随主题设置系统图标亮度；页面不得依赖 `SafeArea` 自动布局，按需读取 `MediaQuery.viewPadding` 手工预留顶部/底部/横向区域，并让 Scaffold 页面背景覆盖系统栏。
- 二级页面的返回栏使用 `PoseWearAppBar` 放入 `Scaffold.appBar`；UI 验收需确认返回图稿位于左侧、标题几何中心与屏幕中心对齐，并且 Android 系统返回/iOS 返回路径仍有效。
- Catalog 卡片优先读取目录缩略图，失败时回退到原图；详情按来源支持加载原图并回退到目录缩略图。PoseWear 角度图片的缩略图须来自目录 DTO，不能手动构造 URL。AI Costume 缩略图与原图地址按公开仓库相对文件名解析，不能访问其同源保护的 Worker 图片路径。
- 首页圆形试穿入口用 FlutterGen 强类型引用 `Assets.icons.tryOnEntry`，直接进入 `/studio`；按钮、图稿容器与导航胶囊在固定 56 logical px 高的同行中垂直居中。第三个导航项使用 `Assets.icons.settings` 与“设置”标签，图像和标签视觉中心对齐。底栏手动读取 `MediaQuery.viewPadding` 处理系统边距，不套 `SafeArea`；设置根页面保留导航和试穿按钮，进入 `/settings/ai`、`/studio` 或 `/studio/result` 后必须隐藏它们。
- “我的”页面与 `/settings` 二级路由均已移除。灵感、素材库、设置三个根页面的标题都必须从行首开始；设置第三个 Tab 直接嵌入 `SettingsPage`，不得通过隐藏底栏的内部路由模拟。Widget 测试需检查设置页标题键和导航入口，设计稿与 `design/README.md` 使用同步后的 [设置.png](../design/设置.png)。
- 灵感缺省页至少验收两种状态：完全未配置 provider 时显示短说明和配置入口；已有配置但不可用时保留简短提示并隐藏添加入口。不得读取、写入或迁移当天的灵感快照；应用进程每次启动自动生成新的三套，底部导航切换复用当前控制器内存结果且不重复请求。检查本地图稿比例、透明边缘和实际 Android/iOS 小尺寸效果。
- 本机抠图验收需覆盖：灵感三套成功生成后都返回 PNG；试穿空描述或无自定义背景的普通描述会调用抠图；显式“夜晚城市街头”等背景要求不调用抠图；模型下载不可用或分割失败时原图仍显示且生成流程保持成功。Android 冷启动应在后台请求 ML Kit 模型，并等待 Play Services 报告真正可用后再分割；首次安装实际验收不能只依据 `downloadModel()` 的返回值。iOS 仅在 17+ 真机验收；不得上传待处理图片。
- 首页左侧导航胶囊占可用宽度约 54%，TDesign capsule 选中滑块呈椭圆并使用 `elastic` 内建动画；系统减少动态效果时动画时长为零，布局仍保留左导航、弹性空白和右侧试穿按钮。
- 素材库成人向内容开关使用 TDesign `TSwitch`、默认关闭，并位于姿势/服装的 TDesign `TPopover` 筛选浮层内；取消或点击外部不提交，点“完成”后才应用，不得触发年龄确认弹窗。灵感页自动选取素材时始终排除成人向条目。
- 素材详情包含来源、作者、许可和成人内容标记。
- 素材详情有真实多角度数据时使用 TDesign `TSwiper`，页码和左右切换覆盖在媒体区；1–3 个角度选项在轮播下方等宽排列，超过 3 个时固定宽度横向滚动且末端无空白；点击角度按钮、滑动轮播或左右按钮都更新同一个 GetX 角度状态。没有角度数据时不得构造伪角度。
- 素材详情和素材卡片不得显示收藏按钮，也不得通过浏览详情写入最近浏览记录。应用不提供素材收藏、最近浏览、提示词组合或生成历史状态；搜索与筛选只保留当前 GetX controller 内存状态。
- 应用不得为素材收藏、最近浏览、提示词组合或生成历史新增 SQLite、SharedPreferences 或文件存储。素材库保持无状态浏览；不得重新引入 `CatalogStateRepository`、`PromptMixController` 或相关页面。
- 素材库姿势、服装、人像三个 Tab 的无结果状态分别使用 `library_empty_pose.webp`、`library_empty_outfit.webp`、`library_empty_portrait.webp`，在 216 dp 圆角容器中以 `PoseWearArtwork` 完整显示；错误状态仍保留可执行重试。
- 素材库主 Tab 左对齐，姿势、服装和人像筛选按钮均位于同一行右侧并从按钮锚点弹出，各自维护草稿与已提交状态。白模和深度图按同一姿势 ID 合并，显示模式只是媒体切换；姿势 `line/cat`、人像 `sec/len/st/rk` 与服装真实性别/分类都只允许精确值匹配。每个选项必须显示基于其他条件计算的数量，测试需确保标题含“针织外套裙装”等词不会产生未支持的筛选分类。
- 服装目录支持女装/男装筛选；AI Costume 的 `imageMayBeSentToProvider` 必须为 false，Studio 只把双语服装描述加入 prompt，不持有该来源的输入图片。
- 实现通用 UI 或 Android/iOS 平台能力前，先检查 TDesign 和现有第三方库/插件；适配时通过本项目 interface 封装，不重复实现已有能力。
- 只有不存在合适依赖或候选不满足产品、隐私/安全、无障碍或双平台要求时才手写自定义功能，并记录检索过的库、未采用原因和自定义范围。
- 新增依赖说明用途、Android/iOS 适配情况、维护状态、许可、平台特例和可能的替代方案；直接导入的包必须作为直接依赖声明，不依赖传递依赖暴露 API。
- TDesign Flutter SDK 约束或 API 有变化时，搭建/升级时核对官方文档与迁移说明。
- 更新数据 schema、路由、缓存规则或 provider 协议时同步更新系统设计文档。

## 手工平台验收矩阵

每个阶段至少在以下手机形态检查导航、图库、工作台、图片选择/保存与错误显示：

- Android 小屏手机和大屏手机。
- iOS 小屏 iPhone 和大屏 iPhone。
- 横竖屏、安全区、系统返回、照片授权和应用前后台切换。

动画验收另外检查 Android「移除动画」、iOS「减少动态效果」、触控操作、屏幕阅读器语义和系统返回。完整标准见 [动效规范](ANIMATION_SPEC.md)。

特定移动平台因插件或系统能力无法完成的动作要显示原因和替代操作；不得将不支持静默当成成功。项目以 `flutter analyze` 作为代码提交前的静态检查，运行与 UI 验收由用户执行。设置页是第三个根导航页面，保留悬浮导航和试穿入口；灵感标题与设置标题位于各自页面行首。真实供应商 Key、平台分享/相册权限、iOS 主体分割和触控行为仍需使用实际账户与设备验收。

