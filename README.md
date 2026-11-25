# My Style Flutter

My Style 是一款仅面向 Android 和 iOS 手机的穿搭灵感图库与 AI 试穿应用。应用使用 GetX 管理状态、路由、依赖、主题和中英文文案，界面优先采用 TDesign Flutter 控件和主题 token。

## 当前首版

- 灵感页每次打开时，从 PoseWear 素材目录挑选非成人的服装、姿势和人像参考，由用户配置的图像生成服务商生成一套完整搭配并显示参考图。服务商支持图生图时会发送相应目录参考图片；没有服务商配置时显示简洁插画和配置入口；已有配置但当前不可用时只显示简短排查提示，不再显示添加服务商按钮，也不发起生成请求。
- 素材库支持本机收藏、最近浏览、筛选和提示词组合。标题下方的主 Tab 左对齐，姿势/服装 Tab 右侧是独立的圆形筛选按钮；人像没有可靠二级分类，因此保留同样位置的禁用筛选按钮。姿势和服装各自保留独立筛选状态，通过无指向箭头的 TDesign `TPopover` 从按钮位置弹出，取消不提交、完成才应用。姿势使用 PoseWear 清单中的真实“常规/深度”来源与 `cat`/`line` 分类；服装使用来源 `cat` 与明确性别，可从全部、女装、男装中单选，分类可多选。旧版“侧面、日常、针织、外套、裙装”等从标题或提示词推测的分类已删除，横向二级标签条及末端空白也已移除。18+ `TSwitch` 位于筛选浮层内，默认关闭；打开并点完成后显示成人向素材，不弹出年龄确认框。标题行右侧的搜索按钮进入独立搜索页，跨分类搜索，不在素材库标题下常驻搜索框。人像目录直接显示完整列表，不根据标题猜测半身/全身或性别。姿势、服装、人像三个 Tab 的无结果状态分别使用 imagegen 绘制的透明 WebP 大尺寸插画，不退回小图标。图库图片来自 PoseWear 与 AI Costume 远端资源，不打包为本地素材。
- 素材详情按设计稿展示多角度媒体区：有真实多角度数据时，主图通过 TDesign `TSwiper` 左右切换，页码、左右按钮和全屏入口覆盖在媒体区上；1–3 个角度使用等宽按钮，超过 3 个时使用固定宽度按钮横向滚动，末端不留空白；没有角度数据时保持单图。标题右侧使用 imagegen 绘制的空心/实心心形图稿表示收藏状态。所有内容图片使用 `BoxFit.contain` 保持完整画幅，点击主图或全屏按钮通过共享 `PoseWearImageViewer` 进入 `photo_view` 的 `PhotoViewGallery`，支持双指缩放、平移、双击缩放和左右切图；查看器不显示关闭按钮，单击图片或系统返回均可关闭。“添加服务商”和“带入试穿”按钮不再显示前置图标。
- AI 试穿按人物、服装、姿势、描述、确认五步依次展示；人物照片必选，服装/姿势参考和描述可跳过。人物、服装、姿势未选择时统一显示 imagegen 绘制的中性问号占位图，不展示人物、服装或姿势示例图；实际选择后才展示用户选中的图片。每步可上传或从对应素材库选择。确认页内容从 AppBar 下方顶部开始排列，标题栏右侧使用 28 px 重来图稿和 48×48 触控区；确认页显示可横向滚动的素材卡片，点击可从底部动作面板重新上传或回到素材库选择；描述可直接编辑，并可选取已配置且支持生图的模型。模型选择记住上次使用项。仅在用户点击生成时把选定的本机照片、许可允许发送的图库图片及描述发送给对应服务商；AI Costume 男装素材只会把服装文字描述加入提示词，不会把授权图片发送给模型。生成后只在内存中显示结果；用户点保存并确认格式后，原始成图才进入应用私有历史，历史保留最近 50 条，同时将成图或合成海报写入系统照片图库。
- 服务商逐家添加：厂商目录页在标题栏右侧提供搜索按钮，点击进入独立搜索页；可搜索 50+ 厂商、聚合平台及网关/中转预设（包括 Agnes AI、OpenCode Go），或录入自定义图像 API。选择预设后自动填入其公开 Base URL；需账户、项目、地域或自托管地址的服务商保留相应 endpoint 配置入口。配置页会在已有密钥时自动读取模型目录；首次配置可在输入密钥后提交读取，并通过 TDesign 弹出面板选择模型。模型项根据服务商的输出模态、模型类型和已核实模型系列显示“文本”“图片”“视频”标签；已确认的图片 adapter 仍只允许选择图片模型，文本和视频模型可见但不可选，未知模型显示“能力未声明”。模型选择后，能力标签随非敏感 profile 保存，试穿确认页再次选择时仍可辨认。OpenAI 兼容端点尝试读取 `/models`，Gemini 与 OpenRouter 使用各自的模型目录接口。没有目录接口时可手动填写模型 ID。只有有已核实专用 adapter 的服务商可实际生成。删除确认使用 TDesign 居中 `TDialog.show`。
- OpenCode Go 中的 `deepseek-v4.1-flash` 是 Chat Completions 文本模型，输入可以包含图片，但输出模态只有文本；它不能直接返回生成图片。Codex 中选中 DeepSeek 后仍能生图，是因为 Codex 运行时另外提供了一个独立的 imagegen 工具，DeepSeek 负责理解与编排，像素图由实际图像模型生成。My Style 首版是单模型直连生图，不会把文本模型伪装成图像模型，因此会在模型选择中禁用该配置并说明原因。若要复现 Codex 的行为，需要后续增加“文本编排模型 + 图像生成模型”的双阶段流程；OpenCode Console 的图像模型也不会出现在 Go 的 `/models` 列表中，需要单独的 Console Key 和 Images API 配置。
- 每家内置供应商由独立 adapter 对接；首版默认模型为 GPT-Image-2.6 Sunburst、Gemini 3.1 Flash Image、Seedream 5.5、Qwen-Image 3.0 Pro、Stability Core 和 Agnes Image 2.5 Flash，均可在设置中修改。
- 服务商配置与 API Key 分开存储：非敏感配置保存在本机偏好中，Key 使用 Android/iOS 安全凭据存储。
- 设置页使用统一 AppBar 与卡片布局，可切换跟随系统/浅色/深色主题和简体中文/英文，并逐家管理图像生成服务商。

PoseWear 目录清单通过发布站点的静态应用脚本发现并读取，图片从上游图片主机加载；这不是稳定的公开 API，若上游资源路径或脚本格式变化，需要更新适配器。2026-11-24 核对当前清单为姿势 288、深度姿势 288、女装服装 1,407、动画服装 1,760、人像 1,499；默认隐藏 18+ 后，前四类分别显示 98、233、1,068、1,380，人像全部显示。男装目录读取 AI Costume 站点公开的 `data.json` 元数据，当前为 1,200 套，缩略图和原图从其 GitHub 仓库的公开原始文件加载；默认隐藏内衣和性感分类后显示 911 套。应用不请求其要求同源来源头的 `/media/` 或 `/download/` 图片路由，也不伪造来源请求头。素材记录来源、作者、许可和成人标记：人像素材标注 CC0 1.0；PoseWear 姿势/服装未注明再分发许可；AI Costume 图片采用 CC BY-ND 4.0，详情页保留作者 `lwmxiaobei (@linxiaobei888)`、来源和许可链接，图片按原样保持完整画幅展示，不裁切。AI Costume 男装图不发送给生成服务商，带入试穿时仅使用服装文字描述。图片仍为远端内容，不复制到应用仓库。收藏、最近浏览、提示词组合、生成记录、系统分享与照片图库保存已实现；多结果、生成任务取消和 ZIP 导出尚未实现。Stability AI adapter 只处理文生图；阿里云百炼须把账户对应的地域/Workspace endpoint 填入 Base URL。各厂商的可用模型、区域、鉴权、价格和能力以官方文档及用户账户为准。

应用使用 edge-to-edge 系统栏：状态栏与系统导航栏透明，页面背景延伸到系统区域；页面不依赖 `SafeArea` 自动留白，而是读取 `MediaQuery.viewPadding` 手动处理顶部、底部及横向边距。主导航和圆形试穿入口只显示在首页主壳层。左侧胶囊导航和右侧按钮放在固定 56 logical px 的同一行内垂直居中；试穿按钮使用 `Assets.icons.tryOnEntry` 全彩图稿，图片盒和按钮固定尺寸并居中对齐。“我的”使用边距均衡的 `Assets.icons.navMy` 图稿，与 TDesign 导航文字垂直堆叠居中；进入“我的”主页面后，顶部标题固定显示“我的”（英文为“My”）。进入 `/studio` 试穿工作台或 `/studio/result` 结果页后两者都隐藏；试穿入口直接打开工作台，不呈现试穿选中态。

二级页面共用 `PoseWearAppBar` 并放在 `Scaffold.appBar`：返回图稿固定在左侧，标题默认水平居中，AppBar 覆盖顶部状态栏区域。AI 图像生成媒体区使用共享 `ImageGenerationPlaceholder`：浅色主题为白色系圆角画布与深色点阵，深色主题为黑灰圆角画布与浅色点阵；右下角百分比胶囊和品牌蓝数字分别根据 TDesign 明暗 token 校准。画布底色保持平坦，每颗点根据旋转亮度场单独改变透明度，形成绕中心移动的点阵高亮。灵感页按三张图的阶段节点推进，试穿页按单一请求渐进估算。百分比是客户端体验进度，不是服务商真实任务进度，成功前最多显示到 94%，只有请求成功才设为 100%，失败不会伪装完成。普通图片解码、静态列表和参考卡仍使用 TDesign `TSkeletonThemeData`；减少动态效果时冻结点亮度分布并保留静态百分比。灵感结果、图库参考、搜索缩略图、素材卡主图、已选试穿照片、生成结果、生成历史图片，以及保存面板中的成图、海报预览和参考缩略图均可进入同一全屏查看流程；装饰性图标和应用 Logo 不进入图片查看器。

## 运行

需要满足 [TDesign Flutter 当前 SDK 要求](https://pub.dev/packages/tdesign_flutter)。在项目根目录运行：

```sh
flutter pub get
dart run build_runner build
flutter run
```

`build_runner` 会调用 FlutterGen 为 `assets/icons/` 自动生成 `lib/gen/assets.gen.dart` 中的强类型图标引用。更换或新增 WebP 图稿后重新运行生成命令。

## Android 发布构建

Android release 包使用本机 JKS 签名，签名文件与 `android/key.properties` 不会提交到仓库。GitHub Actions 中的 **Android Release Build** 只能在 Actions 页面手动运行，不会因代码推送自动打包；勾选 `publish_release` 时会按 `pubspec.yaml` 当前版本创建或更新对应 GitHub Release，提供签名 APK、AAB 和 SHA-256 校验文件。仓库 Secrets 的配置与本地构建步骤见 [Android 发布构建](docs/RELEASE.md)。

全屏图片手势可在连接的 Android/iOS 设备上单独验收：

```sh
flutter test integration_test/image_viewer_test.dart -d <device-id>
```

分步试穿的页面状态、汇总和模型选择交互见 [AI 试穿设计图及交互说明](design/README.md)：前三步在没有选择素材时使用同一问号图标，照片只有在用户选择后显示；人物照为必选；服装/姿势图片可以跳过；描述为空时使用本地默认提示词；已配置模型按上次选择恢复。生成模型偏好由 `StudioPreferencesRepository` 本机持久化。

试穿结果页已采用方案 B：页面只展示一张最终图，底部并排提供分享和保存；保存面板并排展示「只保存成图」与「保存穿搭海报」预览，用户确认后才保存。分享按钮调用 Android/iOS 系统分享面板；保存操作将所选成图写入系统照片图库，并将原始生成结果存入本机历史。海报由最终图与本次选择的人物、服装、姿势参考组合；历史记录没有参考图时只包含成图。

当前验收：`flutter analyze` 无问题；Flutter 测试 44 项通过，覆盖中文“我的”和英文“My”页面标题、生成占位浅色白底深点、深色黑底浅点与减少动态效果，模型文本/图片/视频能力标签与窄屏模型面板、人像禁用筛选、三个素材 Tab 的分类缺省插画、详情多角度轮播、收藏空心/实心图稿、`PhotoViewGallery` 双指捏合后的实际缩放值、无关闭按钮、单击图片返回、生成后不自动保存、分享调用、单张结果页、保存面板与海报导出路径。Android 11 OnePlus 6T 上的集成测试进一步确认全屏查看器在真实设备触控链路中会因双指捏合提高缩放比例，并在缩放后由单击关闭。2026-11-25 已在同一设备分别核对浅色和深色主题下的真实生成占位，点阵旋转、主题色向和百分比胶囊显示正常，最终安装包已恢复为正式首页入口。结果页与保存面板已通过手机尺寸 Widget 测试；系统分享面板和照片图库写入仍待 Android/iOS 真机验收。2026-11-24 已在同一设备核对分步试穿、素材选择/缩略图回退、确认页模型选择及工作台路由的导航显隐；iPhone 18 Pro（iOS 27.2）模拟器构建、启动和首页截图核对通过。macOS 锁屏期间无法进行 iOS 模拟器触控验收；没有已配对的 iPhone，iOS 真机流程尚未验收。测试期间，灵感页按既定行为使用设备中已有的 Agnes AI 配置自动完成了一次搭配生成；没有手动触发试穿生成。

应用仅提供 Android/iOS 工程配置。使用生成能力前，在设置页逐家添加所需服务商，再分别填写模型和个人 API Key。试穿生成只在用户点击生成时发送其选定的本机照片或图库素材及提示词；灵感页仅在已配置服务商后，自动选取非成人目录参考并发送服务商支持数量内的参考图和提示词。请求都由设备直连用户选中的服务商。不要在源代码或默认配置中放 API Key。

## 图标资源规则

所有产品图标都由 imagegen 技能绘制，图稿以本地 WebP 保存到 `assets/icons/`。FlutterGen 根据 `pubspec.yaml` 自动生成 `Assets.icons.*` 强类型资源引用，UI 通过 `PoseWearGlyph` 与 `PoseWearBrandMark` 加载；透明单色图标通过 TDesign 语义色着色，大尺寸缺省插画通过 `PoseWearArtwork` 保留全彩。收藏使用 `favorite_empty.webp` 与 `favorite_filled.webp`，全屏入口使用 `fullscreen.webp`，三个素材分类缺省图分别使用 `library_empty_pose.webp`、`library_empty_outfit.webp` 和 `library_empty_portrait.webp`。界面不得使用 Flutter `Icon`、`Icons`、`IconData` 或图标字体。App Icon 使用完整留边、黑底满铺的白色时尚女性剪影：`assets/icons/app_mark.webp` 为 256×256 WebP，Android 旧版图标为 192×192 WebP、自适应前景层为 432×432 WebP 并使用独立纯黑背景色，iOS AppIcon 为 1024 PNG。iOS asset catalog 采用单尺寸图标配置，Xcode 负责生成所需规格。禁止图稿生成脚本；FlutterGen 只生成 Dart 资源引用，不生成或修改图稿。

## 日志

使用 `logger` 包，以标签和懒求值消息记录日志。日志写入控制台与应用私有目录的 `logs/posewear.log`，文件达到 1 MiB 后轮换并保留最多 5 个归档文件。应用为纯客户端，不按开发/正式环境切换日志配置，也不上传日志。Dio 请求日志只包含脱敏 URL、方法、状态和耗时，不包含请求/响应正文或 headers；API Key、照片二进制和完整提示词不得进入任何日志。

## 依赖

- `get`：GetX 状态、路由、依赖绑定、主题与国际化。
- `tdesign_flutter`：TDesign 控件与主题 token。
- `image_picker`：系统照片选择器。
- `dio`：服务商 HTTPS 请求。
- `flutter_secure_storage`：服务商 API Key 的平台安全存储。
- `shared_preferences`：主题、语言和服务商非敏感配置。
- `path_provider`：访问应用私有目录以保存生成结果。
- `share_plus`：通过 Android `ACTION_SEND` / iOS `UIActivityViewController` 分享最终生成图；Android/iOS，BSD-3-Clause，Flutter Community 持续维护。项目使用 `SharePlus.instance.share`；手工构造原生 Intent 或 iOS Activity Controller 是替代方案，不采用自建平台通道。
- `gal`：将用户确认的成图或海报写入系统照片图库，并由插件处理 Android/iOS 照片库权限；Android API 24+、iOS 13+，BSD 3-Clause，仍在维护。当前使用 3.0.1；Android 实现不应用 Kotlin Gradle Plugin，因此满足 Flutter Built-in Kotlin 的前向兼容要求。应用仍显式声明 Android 10 及以下的 `WRITE_EXTERNAL_STORAGE` 权限，并保留 `compileSdk 37`。
- `screenshot`：将方案 B 的离屏海报 Widget 捕获为 PNG；MIT，支持 Android/iOS，当前版本 3.0.0。该包最近一次发布距今约两年；捕获范围限于固定尺寸海报，未来 Flutter 渲染 API 不兼容时可改用 `RenderRepaintBoundary`，但需自行维护离屏绘制生命周期。
- `permission_handler`：保留用于后续 Android/iOS 系统权限接入；Android/iOS，MIT，Baseflow 维护。当前使用 13.0.2，Android 工程将 `compileSdk` 设置为 37。照片图库保存权限当前由 `gal` 独立处理。
- `dio_cache_interceptor`：为图库 Dio 请求提供有上限的内存 LRU 缓存（16 MiB 总量、单条 3 MiB、最多保留 7 天）；图库 Widget 通过 controller/repository 取图，不直接发网络请求。该包支持 Android/iOS、Apache-2.0 且为纯 Dart；替代方案包括 `flutter_cache_manager` 或 `ExtendedImage.network`，当前实现选择 Dio interceptor 以保持数据层边界。
- `extended_image`：使用统一的资源/内存图片显示组件；选中照片预览在控件卸载时清理图像缓存。
- `photo_view`：全屏图片使用 `PhotoViewGallery` 处理双指缩放、平移、双击缩放和左右切图；单击图片关闭，不显示关闭按钮。MIT，支持 Android/iOS，纯 Dart，当前使用 0.15.0。
- `logger`：统一分级日志、控制台和本地滚动日志输出。
- `freezed_annotation`、`json_annotation`：Freezed 模型与 JSON 映射的运行时注解。
- `freezed`、`json_serializable`、`build_runner`（开发依赖）：为服务商配置、生成记录以及 PoseWear/AI Costume 目录 DTO 生成不可变模型和 `fromJson`/`toJson` 代码。
- `flutter_gen_runner`、`build_runner`（开发依赖）：按 `pubspec.yaml` 自动生成资源强引用；仅在开发构建时运行。

持久化模型和远端目录对象使用 Freezed + json_serializable；生成的 `*.freezed.dart` 与 `*.g.dart` 不手工编辑。新增或修改序列化模型后运行 `dart run build_runner build`。

服务商目录拉取参考 [Magpie 的模型发现与选择流程](https://usemagpie.ai/docs/zh/start)：模型列表由用户已配置的服务端接口返回，不内置易过期的全量清单。Gemini 的分页模型目录使用 `x-goog-api-key` 请求头，OpenRouter 使用 `/images/models` 及返回的输出模态；其余兼容服务优先尝试 `/models`。Stability AI 当前适配器固定使用 Core 生成端点，该接口不提供通用模型清单，因此配置页保留手动字段。API Key 只放入请求头，不进入 URL、日志或普通偏好存储。即使服务商目录返回某模型，也不会据此启用未实现的生成 adapter。

## 文档

- [实现计划与首版范围](docs/IMPLEMENTATION_PLAN.md)
- [系统设计](docs/SYSTEM_DESIGN.md)
- [AI Costume 男装图库](https://github.com/lwmxiaobei/ai-costume) 与 [图片许可说明](https://github.com/lwmxiaobei/ai-costume/blob/main/ASSETS_LICENSE.md)
- [当前目录结构](docs/PROJECT_STRUCTURE.md)
- [视觉方向和图标约定](docs/ART_DIRECTION.md)
- [ImageGen 图标资产清单](docs/ICON_ASSETS.md)
- [动效规范](docs/ANIMATION_SPEC.md)
- [质量与 lint](docs/QUALITY_AND_LINT.md)
- [Android 发布构建](docs/RELEASE.md)
- [所有页面 UI 设计图](design/README.md)
- [Agent 协作约定](AGENTS.md)
