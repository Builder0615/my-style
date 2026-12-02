# 实现计划

## 产品目标

把 PoseWear 项目中的姿势、服装、人像素材图库和 AI 试穿工作台规划为 Android/iOS Flutter 手机应用。以触控、系统安全区、单手操作和系统返回为设计基础；产品范围仅包含手机应用。

## 首版实现状态

当前工程为 `0.0.2+2`，包含 GetX 应用外壳、TDesign 主题与主要页面、双语文案、PoseWear 与 AI Costume 远端目录、AI 灵感生成、照片选择/试穿/结果保存流程、多服务商设置、`extended_image` 图片展示、`photo_view` 全屏手势查看、Freezed/json_serializable JSON 模型和统一 logger。应用不提供“我的”页面、素材收藏、最近浏览、提示词组合或生成图历史，也不保存远端图片副本；移除本地素材状态后不再依赖 SQLite。首页第三项直接打开 `SettingsPage` 根页面，与灵感和素材库共用悬浮导航及右侧试穿入口；`/settings/ai` 仍是独立二级路由。所有产品图标由 imagegen 技能绘制，应用内图标以 `assets/icons/` 下本地 WebP 通过 FlutterGen 自动生成的 `Assets.icons.*` 强类型引用加载；Flutter 与 TDesign 内置图标字形不用于产品 UI。姿势、服装、人像三个素材 Tab 使用三张独立的大尺寸透明 WebP 缺省插画。素材详情支持 TDesign `TSwiper` 多角度轮播、媒体区页码与左右切换、轮播下方角度按钮，以及共享 `PoseWearImageViewer` 全屏查看。所有内容图片使用 `BoxFit.contain`，点击主图可进入由 `PhotoViewGallery` 处理双指缩放、平移、双击缩放和左右切图的查看器；单击图片或系统返回关闭，查看器不显示关闭按钮。“添加服务商”和“带入试穿”按钮不显示前置图标。试穿页使用 `ExtendedImage.memory` 展示选中照片和生成结果。AI 图像生成等待使用共享点阵媒体占位：浅色主题为白色系画布与深色点阵，深色主题为黑灰画布与浅色点阵；右下角百分比和光点亮度按 TDesign 语义色调整。灵感页为三套结果各维护独立进度，成功前最高 94%，只有该套成功响应才到 100%；试穿单请求采用相同封顶规则。App Icon 使用完整留边的黑白时尚女性剪影。首页主壳层底部由左侧 TDesign 圆角胶囊、右侧独立圆形试穿按钮和填充剩余空间的 `Spacer` 组成；进入 `/studio` 或 `/studio/result` 后两者都隐藏。配置好可用服务商后，灵感页并行生成三套独立搭配；无服务商或未就绪时显示对应缺省状态。素材库提供无状态筛选、搜索和详情浏览。设置页的主题弹层使用 TDesign `TPopup`，语言弹层使用双语选项和圆角取消按钮。应用日志写入控制台及应用私有目录，不分开发/正式环境、不上传；Dio 记录脱敏请求摘要。

PoseWear 发布站点的静态应用脚本提供五类目录清单；2026-11-24 当前数量为姿势 288、深度姿势 288、女装服装 1,407、动画服装 1,760、人像 1,499。AI Costume 提供 1,200 条 AI 虚构男装服饰目录，默认成人过滤后为 911。后者的服装图片不含人物或脸型，采用 CC BY-ND 4.0；应用保持完整画幅原样展示、不裁切，带入试穿时只把双语文字描述加入提示词，不会把图片交给生图服务商。卡片先加载缩略图，详情再加载原图；图片由 GalleryController/CatalogRepository 读取并用 ExtendedImage.memory 展示，Dio 使用 16 MiB LRU 内存缓存（单项上限 3 MiB，最多 7 天）。两套目录都不是稳定 API，需关注上游脚本、JSON 和图片路径变化。PoseWear 人像标注 CC0 1.0；PoseWear 姿势/服装未注明再分发许可；AI Costume 保留作者、来源及许可链接。图片未复制进应用。三套灵感结果及独立生成状态、系统分享及照片图库保存已实现。生成结果只在当前 GetX controller 内存中存在，保存只写系统照片图库；应用不提供收藏、最近浏览、提示词组合或生成历史。任务取消、ZIP 导出和离线目录尚未实现。

系统 UI 使用 edge-to-edge 透明状态栏与导航栏；每个页面按 `MediaQuery.viewPadding` 显式处理顶部、底部和横向边距，并由页面背景覆盖系统区域。二级页统一使用 `PoseWearAppBar` 放入 `Scaffold.appBar`，返回图稿在左、标题居中；普通骨架和 AI 生成等待都按 TDesign 浅色/深色主题 token 调整，浅色使用白底深点、深色使用黑底浅点，并保留预估百分比。

## 功能范围

### 图库

- 姿势、深度姿势、服装、动画服装、人像五类目录。
- 灵感页在应用进程每次启动时使用已配置的图像生成服务商，根据目录中的非成人服装、姿势和人像资料并行生成三套互不重复的完整造型参考图；支持图生图的 adapter 每套接收不超过能力上限的对应目录参考图片。灵感结果不写每日快照或其他持久化缓存，只保留在 GetX controller 的当前进程内存中；切换底部导航不重复请求，下次冷启动或用户主动再生成才创建新三套。未指定其他背景时，灵感和试衣统一请求带真实 Alpha 通道的透明背景，服务商返回后由设备端主体分割再次生成透明 PNG；抠图失败回退服务商原图。灵感主图区只保留透明主体、左右箭头和页码，不显示旧 Tag、说明文字、灰色画布或渐变浮层。请求开始即显示三页 loading 占位，每页独立更新结果与错误。没有任何服务商配置时显示图稿、简短说明和配置入口；已有配置但不可用时显示精简排查提示且隐藏配置入口，生成失败时提供重试。
- 素材库保留分类计数和渐进加载；主 Tab 左侧排列，姿势、服装和人像页在右侧显示 48 dp 圆形筛选触控区，内部使用 18 dp 筛选图稿，分类控件行与资源列表之间保留 8 dp 缓冲。筛选通过无指向箭头的 TDesign `TPopover` 锚定弹出，三类 Tab 各自维护状态，切换 Tab 时关闭当前浮层但不丢失其他条件。每个条件显示基于其他已选条件计算的数量；取消和外部点击不提交，完成才应用，重置清空当前 Tab 条件并关闭 18+。姿势按原始 ID 合并白模与深度为同一组，筛选“显示模式、姿势体系、动作分类、拍摄视角”；人像筛选“参考分区、发长、发型、热门”；服装筛选男女装与季节/主题分类。所有标签只匹配上游精确字段，不搜索标题或提示词；水平二级筛选条和列表末端空白已移除。标题行右侧搜索按钮打开独立的跨分类搜索页，只有 20 dp 搜索图稿参与 Hero，可变宽输入框本体在目标路由首帧直接按最终宽度布局。中英文搜索和热门搜索已实现；排序尚未实现。
- 素材详情、各角度切换、来源/作者/许可说明、提示词查看与复制。
- 应用不提供收藏、最近浏览、提示词组合或生成图历史；素材库与详情页保持无状态浏览，不写本地素材 ID 数据库。
- 成人内容默认隐藏；素材库把 TDesign `TSwitch` 放在筛选浮层内，只有点击“完成”才提交显示/隐藏，取消或点击外部不改当前结果，也不弹出年龄确认对话框。灵感自动选取始终排除成人向素材；内容安全最终仍由模型服务商负责。
- 中文与英文界面、浅色与深色主题、应用内详情路由和系统返回恢复。

### AI 试穿工作台

- 选择或上传人物照、服装参考和姿势参考；支持从目录直接带入素材。
- 前三步的未选择状态统一使用中性问号占位图，不展示人物、服装或姿势样例；用户选中图片后切换为真实输入预览。确认页未选素材卡片沿用同一占位图并显示未选择状态。
- 可编辑提示词并选择人物、服装和姿势参考图；预设人物、风格、画幅和输出语言选择尚未实现。
- 将各输入图和提示词按服务商需要转换为统一请求。
- 生图 API 提供可扩展的厂商预设目录，采用类似 Magpie 的「导入供应商预设」流程；厂商列表标题栏右侧的搜索按钮进入独立搜索页，目录页不显示分类筛选和说明块。选择预设会自动带入公开 Base URL；只有需要项目、地域、账号或自托管地址时才留给用户补充。API Key 与模型仍由用户配置。
- 设置页每次只添加一家：用户从可搜索的多厂商预设目录选择一个 provider，或进入自定义 API 表单。预设目录参考 Magpie 的单家添加流程，目标为 50+ 厂商、聚合平台和网关/中转选项；目录示例包括 Agnes AI、OpenCode Go、OpenRouter、Vercel AI Gateway。只有核实支持图像生成/编辑的具体模型才启用对应能力，网关名称本身不构成能力保证。
- 选择预设后只添加该 provider；重复 providerId 与 endpoint 应阻止重复创建且保留已有凭据、模型和自定义配置。自定义 endpoint 独立创建，不隐式导入其他预设。
- Provider 目录与模型能力分离：只为已核实支持图像生成/编辑接口的模型启用相应能力；不能把通用聊天 provider 标签当作图像能力保证。模型清单可来自厂商接口，预设仍可由本地版本化目录扩充。
- 首批直连适配器包括 OpenAI Images、Google Gemini、火山方舟 Seedream、阿里云百炼 Qwen-Image、Stability AI、Agnes AI，以及自定义 OpenAI-compatible endpoint。目录不以首批厂商为限；只有核实厂商确有图像生成/编辑接口后才加入预设。
- 每个厂商保留独立 adapter；请求从 Android/iOS 客户端直接发送到所选厂商，不经 Magpie 等第三方统一网关或 PoseWear 后端。Agnes AI 作为用户选中的供应商 endpoint，不充当 PoseWear 的网关。兼容 OpenAI 的厂商也要逐一核验图像端点、参考图格式和异步任务能力，不能只因聊天 API 兼容就假定生图协议相同。
- Agnes AI 作为单独供应商预设接入。当前 Agnes Image 2.5 Flash 官方模型文档列出 `POST /v1/images/generations`、模型 ID `agnes-image-2.5-flash`、Bearer 鉴权、`size`/`ratio` 和 `extra_body.image` Data URI 参考图输入；适配器按该模型文档独立构造请求。模型能力、价格和账户授权仍以厂商当前资料为准。
- Agnes AI 官方文档提示不要在前端客户端代码中暴露 API Key。该移动端直连方案只接受用户主动输入的个人 Key，并通过 Android Keystore/iOS Keychain 插件保存；不在预设、导入数据、日志或编译产物中包含 Key。发布前需复核厂商当前安全政策和移动端调用要求，并向用户说明设备端 Key 的风险。
- 阿里云百炼的图像模型、API Key 和 endpoint 必须匹配地域；新建 Workspace 可使用 Workspace 专属域名。首版允许编辑完整 Base URL；地域备注不会自动改写请求地址。
- 试穿每次生成一张最终结果，结果只保留在当前应用进程内存；生成完成后不自动保存。灵感页额外提供三套可轮播结果，每套独立生成。结果页已按方案 B 实现，主题色填充分享按钮和幽灵样式保存按钮都会先选择成图或穿搭海报格式；最终图、导出预览和参考缩略图都可进入共享全屏查看。用户确认后，所选成图或合成海报直接写入系统照片图库，界面明确说明不建立应用内历史。生成取消、ZIP 下载和前后对比尚未实现。网络、鉴权、额度、审核拒绝和不支持的输入均映射为双语错误提示。
- 对正常时尚试穿描述提供中性化表达辅助；不修改请求以绕过服务商安全审核。

### 平台交互

| 能力 | Android | iOS |
|---|---|---|
| 选择人物/服装图片 | 系统照片与文件选择器；按系统授权范围读取 | 系统照片与文件选择器；按系统授权范围读取 |
| 保存结果 | 用户确认格式后直接把成图或海报写入系统照片图库，不建立应用内历史 | 用户确认格式后通过系统照片授权把成图或海报写入照片图库，不建立应用内历史 |
| 浏览图库 | 双列卡片、左侧悬浮圆角导航、右侧圆形试穿入口、触控筛选 | 双列卡片、左侧悬浮圆角导航、右侧圆形试穿入口、触控筛选 |
| 试穿工作台 | 单列分步流程与固定主操作按钮 | 单列分步流程与固定主操作按钮 |
| 返回行为 | 系统返回键/手势回退当前应用路由；退出试穿页恢复原主导航选择 | 页面返回与系统边缘返回手势；退出试穿页恢复原主导航选择 |
| 凭据 | Android 平台安全凭据存储 | iOS Keychain 安全凭据存储 |

## GetX、TDesign 与插件优先策略

首轮工程基线采用 GetX（pub 包名 `get`）管理 feature 状态、依赖绑定、应用路由、主题切换和中英文界面文案；UI 使用腾讯 [TDesign Flutter](https://tdesign.tencent.com/flutter/overview)，优先采用其控件和主题 token。所有产品图标由 imagegen 技能绘制；应用内使用本地 WebP，由 FlutterGen 自动生成 `Assets.icons.*` 强类型引用并通过 `PoseWearGlyph` 显示，不调用 Flutter 图标字形。GetX 路径常量与 `GetPage` 页面表分别集中维护在 `lib/core/app/routes/app_routes.dart` 和 `app_pages.dart`；feature controller 调用 domain repository/interface，不让 Widget 访问凭据或文件。

| 依赖 | 规划用途 | Android/iOS 与许可 | 采用规则 | 替代与边界 |
|---|---|---|---|---|
| [`get`](https://pub.dev/packages/get) | GetX 状态、路由、依赖绑定、主题和国际化 | Android/iOS；MIT；pub.dev 当前版本在实现时解析 | 按项目约定统一使用 GetX controller、命名路由、Bindings、`Translations`、locale 和 theme API。 | 不并行引入另一套状态、路由、主题或文案国际化框架。 |
| [`tdesign_flutter`](https://pub.dev/packages/tdesign_flutter) | TDesign 控件和主题 token | Android/iOS；MIT；腾讯维护；当前文档要求 Flutter ≥3.32.0、Dart ≥3.8.0 | 通用控件先查 TDesign 是否已有适用实现；升级前阅读迁移指南并核对 SDK 约束。图标字形不用于应用 UI。 | TDesign 缺少适配控件时评估成熟的移动 Flutter 组件库；仍不适用才做最小产品组合。 |
| [`extended_image`](https://pub.dev/packages/extended_image) | 展示本地资源、内存照片和生成结果；提供图片加载/错误状态、网络缓存及缩放等能力 | Android/iOS；MIT；FlutterCandies 经验证发布，pub.dev 当前稳定版 10.1.0（2026-11 核验），上游 changelog 持续维护；纯 Flutter/Dart，不含平台通道 | 图标用 FlutterGen `AssetGenImage.path` 强引用并交给 `ExtendedImage.asset`；用户照片和结果用 `ExtendedImage.memory`，选中照片 widget 卸载时清理内存图像缓存。 | Flutter `Image` 可满足基础显示，`cached_network_image` 聚焦远程缓存；本项目用 `extended_image` 统一本地资源和内存图像能力，不重复手写图片状态/缓存组件。 |
| [`native_cutout`](https://pub.dev/packages/native_cutout) | 在设备本地把生成结果的主体与背景分割，输出透明 PNG | Android API 24+ 当前工程可运行，使用 Google Play Services ML Kit Subject Segmentation；iOS 编译兼容 iOS 13、运行时要求 iOS 17+ 真机；MIT；0.4.0（2026-11 核验）；当前版本仍应用 KGP，Flutter 会显示未来 Built-in Kotlin 兼容警告 | 通过 `BackgroundRemovalService` 封装，生成成功后在后台串行调用；图片不离开设备。Android 在 App 启动时预热并等待模型真正可用，不可用或处理失败时保留原图并记录 warning。 | 自行实现分割会重复系统/ML Kit 能力；依赖单一云抠图 API 会泄露结果并增加费用/密钥。当前使用系统原生插件，并保留可替换接口。 |
| [`dio_cache_interceptor`](https://pub.dev/packages/dio_cache_interceptor) | 图库 Dio 请求的 HTTP 缓存，供目录仓储获取网络图片字节 | Android/iOS；Apache-2.0；纯 Dart；pub.dev 当前稳定版 4.0.7（2026-11 核验），上游持续维护 | 仅接入图库 Dio；使用 `MemCacheStore`，总量 16 MiB、单项 3 MiB、最长 7 天；页面通过 GalleryController/Repository 取图片，UI 不发网络请求。 | `flutter_cache_manager` 可提供文件缓存；`ExtendedImage.network` 可自行加载网络图，但会把请求放到 Widget。当前方案选择 Dio interceptor，以满足分层并限制图库缓存占用。 |
| [`logger`](https://pub.dev/packages/logger) | 分级业务日志、控制台与应用私有文件输出 | Android/iOS；MIT；纯 Dart，无平台通道；pub.dev 当前版本 2.8.0 | 项目统一注入 logger，使用懒求值消息、类名标签和显式日志等级；Dio 请求只记录脱敏摘要。 | `package:logging` 可作为较底层替代；本项目选 logger 以使用 wholesale 的等级、printer 和 file output 约定。 |
| [`flutter_gen_runner`](https://pub.dev/packages/flutter_gen_runner) | 从 pubspec assets 自动生成 `Assets.icons.*` 强类型引用 | 开发依赖，MIT；生成结果用于 Android/iOS Flutter App，无运行时平台代码；pub.dev 当前锁定 5.15.0 | 生成 `lib/gen/assets.gen.dart`；新增/删除资源后运行 build_runner。 | 手写路径常量可替代，但会重复维护资源映射并失去生成器提供的名称检查，因此不采用。 |
| [`freezed_annotation`](https://pub.dev/packages/freezed_annotation) 与 [`json_annotation`](https://pub.dev/packages/json_annotation) | Freezed 模型及 JSON 序列化注解 | Android/iOS Dart 运行时依赖；MIT | domain/data 的持久化与目录 DTO 声明 `fromJson`/`toJson`，生成文件不手改。 | 手写模型/字段映射可行，但会重复并易错；不采用。 |
| [`freezed`](https://pub.dev/packages/freezed) 与 [`json_serializable`](https://pub.dev/packages/json_serializable) | 自动生成不可变模型、拷贝能力与 JSON 映射 | 开发依赖；MIT；只在开发机/CI 生成 Dart 代码 | 通过 `build_runner` 生成 `*.freezed.dart` 与 `*.g.dart`；嵌套目录角度和清单 DTO 也走生成解析。 | 手写 `fromJson`/`toJson` 是替代方案，但需自行维护字段映射，不采用。 |
| [`build_runner`](https://pub.dev/packages/build_runner) | 运行 FlutterGen、Freezed 和 json_serializable 生成器 | 开发依赖，BSD-3-Clause；只在开发机/CI 上运行；pub.dev 当前锁定 2.16.2 | 执行 `dart run build_runner build`；生成代码提交于仓库，`.dart_tool` 保持为构建缓存。 | 直接调用生成器 CLI 会分散生成流程；当前采用 package 内 build_runner。 |
| [`image_picker`](https://pub.dev/packages/image_picker) | 从系统照片选择器选取人物/参考图 | Android/iOS；Apache-2.0（插件依赖的许可另行复核）；Flutter 团队维护 | 经 repository 封装；生成前展示照片和发送目标。 | 需要通用文件浏览时再评估系统文件选择插件；当前首版只支持照片选择。 |
| [`dio`](https://pub.dev/packages/dio) | HTTPS 服务商请求、上传和结果下载 | Android/iOS；MIT；Dart 社区维护 | 经 GenerationGateway/适配器封装；不记录 Key、完整提示词、照片或原始服务商响应。 | 仅在 HTTP 层缺少必要能力时评估 `package:http` 等成熟 Dart 库；不手写传输层。 |
| [`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage) | 服务商 API Key 平台安全存储 | Android/iOS；BSD-3-Clause；当前包维护方 `steenbakker.dev` | 由 repository 封装；Android 使用加密凭据存储，iOS 使用 Keychain；发布前按官方迁移要求复核。 | 若平台兼容或许可不满足，评估其他双平台安全凭据插件；不得退化为明文偏好/文件。 |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | 主题、语言和非敏感 provider profile | Android/iOS；BSD-3-Clause；Flutter 团队维护 | 只存可重建的简单配置；不存 API Key、图片、收藏、浏览记录、提示词组合或生成结果。 | 需要复杂结构化状态时再评估专门数据库；当前产品范围不需要。 |
| [`path_provider`](https://pub.dev/packages/path_provider) | 取得日志目录与本地抠图临时文件目录 | Android/iOS；BSD-3-Clause；Flutter 团队维护 | 文件目录访问封装在 platform/service；生成结果不写入应用私有图片历史。 | 写入系统相册和分享使用 `gal`、`share_plus`；不自行实现平台通道。 |

表中版本、平台支持、许可与维护信息以链接所指的上游资料为准，升级依赖时重新核对。实现每项功能前先检查 TDesign 和适配 Android/iOS 的成熟第三方包/插件；检查能力、许可、维护状态、隐私/安全、无障碍和双平台兼容性后优先采用。只有没有合适依赖或候选无法满足产品规则时才写最小范围的自定义实现，并记录检索结果、未采用原因和替代方案。素材许可校验、生成请求编排和服务商协议属于项目业务逻辑。

日志使用等级约定：trace/debug 只写低频诊断，info 记录正常业务进展与请求/响应摘要，warning 记录可恢复失败、用户配置问题和服务商拒绝，error 记录服务端错误及非预期操作失败，fatal 只用于应用无法继续启动等情况。取消选图等预期取消使用 debug。所有日志只发往控制台和应用私有 `logs/posewear.log`，文件 1 MiB 轮换、保留 5 份，不接入日志上传、遥测或崩溃平台。禁止输出 API Key、照片二进制、完整提示词、请求/响应正文、headers 或服务商原始异常内容。

GetX 的 `ThemeController` 管理当前浅色/深色/跟随系统设置：使用 `TThemeBuilder.light/dark` 基于 TDesign token 构建主题，通过 `Get.changeTheme` 或 GetX 管理的 `GetMaterialApp.themeMode` 切换；语言切换使用 GetX `Translations` 与 locale 更新。TDesign 组件本身所需的独立 locale/主题配置，按 TDesign 官方说明同步设置。当前 TDesign Flutter 文档要求的 Flutter/Dart SDK 版本须在工程搭建前核对。

## 交付阶段

### 阶段 0：工程骨架和设计系统

状态：已建立 Android/iOS 工程、GetX 应用外壳、TDesign 主题、主要页面、翻译、imagegen 图标 WebP、FlutterGen 强类型资源引用及 logger 文件/控制台日志。2026-11-24 已在 Android 11 OnePlus 6T 完成试穿流程和导航 UI 核对；iPhone 18 Pro（iOS 27.2）模拟器构建、启动和首页截图核对通过。macOS 锁屏阻止了本轮 iOS 触控验收，且当前没有已配对 iPhone。

- 生成 Android/iOS Flutter 工程目录。
- 为每项首发能力检查官方 SDK 或成熟第三方包/插件，记录用途、Android/iOS 支持、许可、维护状况和替代项；只将实际直接导入的包声明为直接依赖。
- 加入 GetX 路由、feature controller 与 Bindings、TDesign 明暗主题、手机尺寸适配、GetX `Translations` 和 lint。
- 建立移动端 app shell；使用 TDesign 控件和主题 token 组成共享卡片、按钮、筛选、空/错/加载状态。只有组件库没有合适实现的产品专属组合才写自定义 Widget。
- 使用 TDesign 控件和 GetX 路由已有的选中反馈/页面过渡；仅对组件库未覆盖的产品专属动效按[动效规范](ANIMATION_SPEC.md)补充，并适配系统减少动态效果偏好。
- 以 [A 方案全部页面 UI 设计图](../design/README.md) 对照信息结构与流程，控件外观和主题遵循 TDesign，先完成可点通的 Flutter 页面骨架。

完成标准：Android 和 iOS 手机均能启动到首页骨架；小屏与大屏手机保持移动端导航和单列工作台；主题和中英文切换可用；关键交互过渡遵循动效规范，系统减少动态效果偏好生效。

### 阶段 1：目录数据和图库

状态：实现了五类 PoseWear 远端目录和 AI Costume 1,200 条男装目录、素材详情、独立跨分类搜索，以及灵感页 AI 完整搭配参考图。PoseWear 目录通过静态应用脚本发现 manifest；AI Costume 读取站点公开 `data.json`，图片从其 GitHub 仓库的公开 raw 缩略图/原图路径加载。AI Costume 图片采用 CC BY-ND 4.0，作者、来源和许可信息显示在详情中；图片保持完整画幅原样展示、不裁切，带入试穿时只加入双语服装文字描述，不会发给图像服务商，也不作为自动灵感参考。男装筛选与女装筛选已加入服装分类。该数据不包含人物或男性面部；内衣和性感分类默认按成人向隐藏。两套目录图片均未复制进应用，远端目录也不是稳定 API，需跟随上游变更维护。三个素材 Tab 分别使用 imagegen 绘制的姿势、服装、人像大尺寸缺省插画；素材详情使用多角度轮播，主图和全屏入口进入 `PhotoViewGallery`。收藏、最近浏览和提示词组合已移除。排序、导入导出和离线目录尚未实现。

- 明确每个上游素材库的授权、署名、更新和下载约束。
- 定义版本化 CatalogAsset schema 和目录清单导入工具。
- 实现目录加载、筛选、排序和详情路由；目录图片请求和 Dio LRU 缓存已封装在 repository/controller，UI 通过 `ExtendedImage.memory` 展示，不直接使用 `ExtendedImage.network`。`CatalogGender` 区分女装/男装，`imageMayBeSentToProvider` 依据来源许可限制图片提交。所有内容图片以 `BoxFit.contain` 保持完整画幅；多角度详情由 `TSwiper` 切换，并通过共享 `PoseWearImageViewer` 打开 `PhotoViewGallery` 全屏查看。
- 以独立 `AiCostumeCatalogRepository` 接入公开目录数据，使用 `CombinedCatalogRepository` 合并多来源并允许部分来源暂不可用；男装缩略图优先用于卡片，原图用于详情。应用不伪造 AI Costume Worker 的同源请求头，而从其公开 GitHub raw 文件加载图片。
- 灵感页在应用进程启动时检查本地可用 provider；未配置时显示配置引导，有可用 provider 时从非成人目录挑选三组服装、姿势和人像参考，并行生成三套透明背景完整造型参考图。结果只存在当前会话，不恢复旧快照；生成结束后通过 `BackgroundRemovalService` 在设备端抠图，失败则保留原图。灵感结果区仅保留透明主体、左右箭头和页码；支持图生图的 adapter 对每套只接收不超过自身能力上限的目录图片；三张结果可轮播，每套的参考素材与对应结果同步，并可带入后续试穿。
- 素材库标题行搜索按钮打开跨分类搜索路由；输入只影响搜索页，不改变素材库当前分类结果。
- 不提供收藏、最近浏览、提示词组合和生成图历史；素材库只用于当前会话浏览和带入试穿。

完成标准：PoseWear 五类素材和 AI Costume 男装可搜索浏览；女装/男装筛选、成人内容过滤和坏链/来源错误状态可用；用户能查看素材来源、作者和许可。AI Costume 的 CC BY-ND 图片只原样显示，模型请求只接收用户选中素材的文字描述。

### 阶段 2：试穿工作台

状态：实现了系统照片选择器、图库素材带入、人物/服装/姿势/描述/确认五步流程、前三步的共用中性问号占位图、提示词编辑、确认页具体模型选择、最近使用模型记忆和单次内存生成。人物照片为必选，服装和姿势为可选，描述为空时使用本地化默认提示词。确认页内容从标题栏下方顶部排列，右侧为 28 px 重来图稿和 48×48 触控区。模型选择列出所有已启用且配置完成、支持图片输出的 `profile + model` 组合；没有最近使用项时采用设置页默认生图模型。开启提示词优化且默认文本模型支持识图时，人物、服装和姿势参考先交给文本模型产出详细提示词，再由本次生图模型生成；优化失败回退原始提示词。生成请求开始后，工作台显示 Codex imagegen 风格的点阵媒体占位和预估百分比，生成按钮保留但禁用；成功前进度最多到 94%，成功后才设为 100%。试穿结果已采用方案 B：单张最终图、顶部返回、主题色填充分享按钮和幽灵样式保存按钮；分享和保存都先选择成图或穿搭海报，只有用户确认后才把所选格式写入系统照片图库，明确不建立应用内历史。海报包含本次选择的人物/服装/姿势参考。图片尺寸转换、任务取消、ZIP 导出尚未实现。工作台 `/studio` 与结果 `/studio/result` 是独立 GetX 路由，不显示首页底部导航胶囊或圆形试穿按钮；从首页试穿入口点击后直接进入工作台。生成成功时用结果路由替换工作台，返回直接回到试穿前页面。Widget 测试核对默认文本模型优化、具体生图模型选择、确认页顶部坐标和重来图标尺寸、单图排版、分享格式选择、保存面板、确认后导出、路由返回栈、三个素材步骤的中性占位及生成中的点阵/百分比禁用态；Android/iOS 系统分享与照片图库写入仍待真机验收。

- 建立选择素材与本地图片输入的统一模型。
- 用单独页面依次选人物、服装、姿势和可选描述；确认页横向浏览素材卡片并可通过 TDesign 底部动作面板修改，每张素材卡片支持上传或素材库重选。
- 确认页从已启用且配置完成、支持图片输出的 `profile + model` 中选择；使用 `StudioPreferencesRepository` 保存最近选择的 `ModelSelection`，未保存或已失效时优先使用设置中的默认生图模型，再回退第一个可用模型。
- 图片尺寸、格式转换、压缩和预览先检查现成图像处理 package/plugin；通过 service 封装，生成前展示将发送到哪家服务商。
- 多人/多参考图、服务商配置、确认页模型选择与本机最近使用偏好已实现；画幅选择尚未实现。
- 做出手机单列分步布局；适配不同高度、刘海屏和系统手势区，不扩展成桌面多栏工作台。

完成标准：用户按步骤选择输入；人物照缺失时不能进入生成；生成前可在确认页检查或替换素材、编辑描述和模型；上次模型选择在再次进入时恢复；超时和服务商错误有可理解反馈。取消任务仍是后续项。

### 阶段 3：服务商适配与结果管理

状态：实现了 50+ 服务商预设目录、逐家添加、自定义 endpoint、API Key 安全存储、独立生成 adapter，以及按配置读取动态模型目录和多选启用。已有凭据的服务商配置页自动加载；首次添加时输入密钥后提交即可读取，失败或不支持目录接口时可手动输入模型 ID。Gemini 使用分页模型目录、OpenRouter 使用生图模型目录、Anthropic 使用 Models API，其他兼容服务尝试 `/models`；目录把输出模态、模型类型和已核实模型系列归一化为文本、图片、视频 TTag，并把图片输入能力单独映射为“识图”。配置页可同时启用多个模型，默认文本/生图模型只能从启用项中选择。未核实的 provider 仍不会启用图像生成 adapter，但其中已核实的识图文本模型可以用于提示词编排。目录含 Agnes AI、OpenCode Go 等直连/中转预设；OpenCode Go 的 DeepSeek 等文本模型可以理解图片但只输出文本，因此进入默认文本模型和提示词优化候选，生图像素仍由独立图像模型输出。文本编排与图像生成使用两个显式模型选择、两个独立能力检查；编排失败回退原始提示词。设置与模型路由偏好保存在 `models.routing.preferences.v1`。系统分享及成图/海报照片图库保存已实现；生成结果不进入应用内历史。ZIP 导出和任务取消尚未实现，adapter 也尚未按平台和账户逐项验收。

- 建立本地版本化 ProviderCatalog/ProviderRegistry，提供数十家厂商/聚合平台的非敏感预设；用户逐家添加单个预设，也可录入自定义 OpenAI-compatible Base URL。API Key 与预设元数据分开保存。
- OpenAI、Gemini、Seedream、阿里云百炼 Qwen-Image、Stability AI、Agnes AI 和自定义 OpenAI-compatible endpoint 已按 providerId 注册独立 adapter；底层网络使用 Dio，不手写网络传输。扩展新服务商时先检查官方 SDK/成熟 Dart 包及其 Android/iOS、许可和维护情况。
- Agnes AI adapter 使用 Base URL `https://apihub.agnes-ai.com/v1`、Bearer 鉴权和模型 `agnes-image-2.5-flash`，请求 `POST /images/generations`；参考图放在 `extra_body.image`，响应按 `data[].url` 或 `data[].b64_json` 解析。协议以 [Agnes Image 2.5 Flash 官方文档](https://www.agnes-ai.com/en/docs/agnes-image-25-flash)为依据。
- 统一鉴权、请求体、响应解析、错误码、超时、取消和结果图片下载；系统分享、照片图库写入和海报 Widget 捕获分别通过 `share_plus`、`gal` 与 `screenshot` 封装。
- Android/iOS 客户端直接连接用户选择的服务商；GenerationGateway 只是 app 内部统一接口，不是远端网关，不引入转发代理或自建图片生成后端。
- 生成结果只保留内存；分享和保存直接通过系统能力交付，不建立本机生成历史。前后对比和 ZIP 下载尚未实现。

完成标准：用户可搜索预设目录并逐次添加一家服务商，也可输入自定义兼容 Base URL；不得出现一次添加全部供应商的操作；API Key 与非敏感预设分开保存。各 adapter 按官方文档验证文生图/参考图编辑、模型能力、鉴权错误、限流、审核拒绝和超时；任务取消仍待实现；生成结果不建立应用内历史。

### 阶段 4：Android/iOS 完善与发布准备

状态：Android 11 OnePlus 6T 已完成本轮手工 UI/流程核对；iPhone 18 Pro（iOS 27.2）模拟器已构建并核对首页，试穿路由等 iOS 触控验收待 macOS 解锁后继续，iOS 真机验收待连接 iPhone。服务商模型能力及账户配置仍需逐项核验。

- 在 Android/iOS 分别审查图片选择与保存、系统返回、权限说明、安全凭据、缓存和安全区布局。
- 逐页核对统一 AppBar 的左侧返回与居中标题、edge-to-edge 背景和手动安全区留白；在浅色/深色主题下检查普通骨架与 AI 生成预估进度的对比度。
- 检查应用内路由恢复、网络切换、后台/前台生命周期、离线资源与大图内存。
- 完成图标、应用名称、隐私说明、素材致谢、打包配置和发布清单。

完成标准：Android/iOS 的核心图库与生成路径都能走通；平台差异或不支持的能力给出明确提示，不静默失败。

## V1 范围边界

- 不做用户账号、素材收藏、最近浏览、提示词组合、生成图历史、对象存储、付费墙、服务端图片存储或模型代理计费。
- 不将 API Key 硬编码在客户端；只使用 Android/iOS 平台安全凭据存储。
- 不复制未明确许可的第三方素材。公开可访问与可再分发、可商用是不同许可问题。
- 不自行承诺生成安全审核；最终策略和结果由用户所选服务商决定。

## 参考资料

- [PoseWear 功能、服务商与素材许可说明](https://github.com/atuizz/posewear/blob/main/README.md)
- [PoseWear 视觉样式参考](https://github.com/atuizz/posewear/blob/main/src/style.css)
- [AI Costume 男装图库与数据说明](https://github.com/lwmxiaobei/ai-costume)
- [AI Costume 图片授权说明](https://github.com/lwmxiaobei/ai-costume/blob/main/ASSETS_LICENSE.md)
- [Flutter 官方推荐 lint 包](https://docs.flutter.dev/release/breaking-changes/flutter-lints-package)
- [GetX `get`](https://pub.dev/packages/get)
- [TDesign Flutter](https://tdesign.tencent.com/flutter/overview)
- [tdesign_flutter](https://pub.dev/packages/tdesign_flutter)
- [GetX 国际化](https://pub.dev/packages/get#internationalization)
- [TDesign Flutter 自定义主题](https://tdesign.tencent.com/flutter/custom-theme)
- [image_picker](https://pub.dev/packages/image_picker)
- [dio](https://pub.dev/packages/dio)
- [shared_preferences](https://pub.dev/packages/shared_preferences)
- [path_provider](https://pub.dev/packages/path_provider)
- [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage)
- [Magpie 多厂商预设与自定义 URL](https://usemagpie.ai/docs/zh/start)
- [Magpie 图像 API 适配说明](https://usemagpie.ai/docs/zh/images)
- [Agnes AI API 概述](https://www.agnes-ai.com/zh-Hans/docs/overview)
- [Agnes AI 快速开始](https://www.agnes-ai.com/zh-Hans/docs/quickstart)
- [Agnes Image 2.5 Flash API](https://www.agnes-ai.com/en/docs/agnes-image-25-flash)
- [Agnes 官方模型目录](https://github.com/AgnesAI-Labs/AgnesAI-Models)
- [OpenAI 图像生成官方指南](https://developers.openai.com/api/docs/guides/image-generation)
- [Gemini 图像生成官方指南](https://ai.google.dev/gemini-api/docs/image-generation)
- [火山方舟 Seedream 图片生成 API](https://docs.volcengine.com/docs/ark/image-generation-api?lang=en)
- [Google Gemini 图片生成 API](https://ai.google.dev/gemini-api/docs/image-generation)
- [OpenAI Images API](https://developers.openai.com/api/reference/resources/images)
- [阿里云百炼 Qwen-Image API 参考](https://help.aliyun.com/zh/model-studio/qwen-image-generation-and-editing-api-reference)
- [Stability AI API 参考](https://platform.stability.ai/docs/api-reference/)

