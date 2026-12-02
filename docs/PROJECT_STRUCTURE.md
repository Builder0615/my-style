# 当前目录结构

本文件描述当前 Android/iOS Flutter 首版的真实文件布局。目录按功能分层：`domain` 定义模型与仓储/服务接口，`data` 提供本机实现和远端/平台适配，`controllers` 管理 GetX 状态，`presentation` 组合页面。Widget 不读凭据或文件，也不直接构造 HTTP 客户端。

```text
.
├── assets/
│   ├── icons/                         # imagegen 图稿导出的本地强引用 WebP 图标（含中性问号占位）
│   ├── providers/                     # 服务商对应的本地 SVG/WebP Logo
├── android/                           # Android 应用工程
├── ios/                               # iOS 应用工程
├── design/
│   ├── README.md                       # 页面图索引、选定结果方案与交互说明
│   ├── A方案总览.png
│   ├── 灵感发现.png                # 当前透明主体轮播稿，无旧 Tag、说明或照片渐变层
│   ├── 灵感发现-生成中.png         # 三页独立占位、左右圆形箭头和当前页进度
│   ├── 灵感发现-未配置.png
│   ├── 搜索.png
│   ├── 素材库.png
│   ├── 素材库筛选交互方案-v6.png # 已采用的 18 dp 筛选图稿、分类行间距与真实元数据筛选
│   ├── 素材详情.png
│   ├── 素材详情-轮播.png              # 多角度轮播、角度按钮和全屏入口
│   ├── AI试穿工作台.png
│   ├── AI试穿-人物选择.png
│   ├── AI试穿-服装选择.png
│   ├── AI试穿-姿势选择.png
│   ├── AI试穿-描述输入.png
│   ├── AI试穿-确认汇总.png
│   ├── AI试穿-素材来源选择.png
│   ├── AI试穿-模型选择.png
│   ├── 试穿结果.png
│   ├── 试穿结果方案A.png              # 备选设计，当前未采用
│   ├── 试穿结果方案B.png              # 已采用
│   ├── 试穿结果方案C.png              # 备选设计，当前未采用
│   ├── 设置.png                     # 旧版返回式设置视觉参考；最新根 Tab 结构以代码和设计说明为准
│   ├── AI支持.png                   # 默认文本/生图模型、提示词优化开关与服务商管理
│   ├── 主题选择.png                 # Android 真机截图：TDesign TPopup 与主题预览图
│   ├── 语言选择.png                 # Android 真机截图：双语 TDesign TPopup
│   ├── 服务商选择.png
│   ├── Agnes服务商配置.png          # 多模型启用、能力标签与 API Key 全边框聚焦态
│   └── 自定义服务商配置.png
├── docs/
│   ├── ANIMATION_SPEC.md
│   ├── ART_DIRECTION.md
│   ├── ICON_ASSETS.md
│   ├── IMPLEMENTATION_PLAN.md
│   ├── PROJECT_STRUCTURE.md
│   ├── QUALITY_AND_LINT.md
│   └── SYSTEM_DESIGN.md
├── lib/
│   ├── main.dart                       # 初始化本机依赖并启动应用
│   ├── core/
│   │   ├── app/
│   │   │   ├── app_translations.dart   # GetX 简体中文/英文文案
│   │   │   ├── posewear_app.dart       # GetMaterialApp、主题和命名路由
│   │   │   ├── theme_controller.dart   # GetX 主题/locale 状态
│   │   │   └── routes/
│   │   │       ├── app_routes.dart     # 路由名常量
│   │   │       └── app_pages.dart      # 集中注册 GetPage 和页面过渡
│   │   ├── design_system/
│   │   │   ├── image_generation_placeholder.dart # AI 生图逐点旋转高亮与预估百分比
│   │   │   ├── posewear_app_bar.dart   # 统一 AppBar（左返回、居中标题、主题系统栏色）
│   │   │   ├── posewear_image_viewer.dart # TDesign 全屏图片查看、缩放与单击关闭
│   │   │   ├── posewear_icons.dart     # FlutterGen 资源渲染与语义封装
│   │   │   └── posewear_search_field.dart # TDesign 搜索输入与工具栏垂直对齐
│   │   └── logging/
│   │       ├── app_logger.dart         # logger 控制台/本地文件输出
│   │       └── dio_log_interceptor.dart # 请求/响应脱敏摘要
│   ├── data/
│   │   ├── providers/                  # 厂商预设、凭据仓库和 GenerationGateway
│   │   │   └── adapters/               # 各服务商独立图像生成适配器
│   │   └── settings/                   # SharedPreferences 外观偏好实现
│   ├── features/
│   │   ├── gallery/
│   │   │   ├── domain/                 # 素材模型、目录与本机状态仓储接口
│   │   │   ├── data/                   # PoseWear/AI Costume Freezed DTO、来源适配、目录合并和本机状态仓储
│   │   │   ├── controllers/             # 搜索、筛选、分页与 AI 灵感
│   │   │   └── presentation/            # AI灵感、素材库、独立搜索、详情与卡片
│   │   ├── home/
│   │   │   ├── controllers/             # 主导航与页面选择
│   │   │   └── presentation/            # 首页壳层与悬浮主导航
│   │   ├── settings/
│   │   │   ├── domain/                 # 外观仓储、模型能力/选择、默认模型路由、服务商与模型目录接口
│   │   │   ├── data/                   # Freezed 目录 DTO、Dio 模型目录和 SharedPreferences 模型路由仓储
│   │   │   ├── controllers/             # 服务商搜索、添加、模型读取、默认模型路由与配置状态
│   │   │   └── presentation/            # 设置根页面、供应商目录、独立搜索与配置页
│   │   └── studio/
│   │       ├── domain/                 # GenerationGateway、适配器、照片与结果接口
│   │       ├── data/                   # 最近使用模型偏好的 SharedPreferences 实现
│   │       ├── controllers/             # 选图、提示词、内存结果和导出状态
│   │       └── presentation/            # 分步试穿工作台、确认汇总和结果路由
│   └── gen/
│       └── assets.gen.dart             # FlutterGen 自动生成的强类型资源引用
├── analysis_options.yaml
├── pubspec.yaml
└── README.md
```

图库来源适配器文件：`features/gallery/data/posewear_catalog_repository.dart`、`ai_costume_catalog_repository.dart`；来源合并由 `combined_catalog_repository.dart` 负责。AI Costume 的 Freezed DTO 位于 `ai_costume_catalog_dto.dart`，生成文件为同目录下的 `ai_costume_catalog_dto.freezed.dart` 和 `ai_costume_catalog_dto.g.dart`。

带 JSON 的 Freezed 模型分别在 feature/domain 或 feature/data 声明；`build_runner` 自动生成同目录的 `*.freezed.dart` 和 `*.g.dart`。

## 分层职责

- `core/app` 集中管理 GetX `GetMaterialApp`、主题切换和 `Translations`；`routes/app_routes.dart` 维护所有路径常量，`routes/app_pages.dart` 集中维护页面、路由参数入口和过渡配置。
- `core/design_system` 管理 TDesign token 使用边界、统一 `PoseWearAppBar`、全屏图片查看、WebP 图标渲染/语义封装与 AI 生成等待占位。`PoseWearImageViewer` 将 controller/repository 已读取的图片字节包装为 `MemoryImage` 并打开 `photo_view` 的 `PhotoViewGallery`，由组件处理双指缩放、平移、双击缩放、多图切换和单击关闭，不显示关闭按钮；`showRemote` 按原图到缩略图的回退顺序加载。`ImageGenerationPlaceholder` 用 Canvas 绘制固定点阵，每颗点按绕中心旋转的径向亮度场单独设置透明度；浅色主题使用白色系画布与深色点，深色主题使用黑灰画布与浅色点，右下角胶囊和预估百分比同样从当前 TDesign 主题解析。画布不绘制覆盖式扫描光，点阵属于加载装饰而非产品图标，不新增图稿或路径映射。`Assets.icons.*` 资源强引用由 FlutterGen 自动生成，再由 `extended_image` 的 `ExtendedImage.asset` 显示；任何 Widget 不手工拼接路径。灵感轮播的箭头、带入试穿和再生成图标同样来自强引用资源。系统安全区由页面按 `MediaQuery.viewPadding` 显式处理。
- `core/design_system/provider_model_capability_tags.dart` 统一把模型输出能力映射为 TDesign `TTag`：文本、图片、视频及能力未声明。服务商配置页的模型选择弹出面板和试穿确认页的已配置模型列表复用该组件，不在页面中硬编码标签外观。
- `core/logging` 配置 `logger` 的分级、时间格式、控制台与应用私有目录文件输出，并提供不记录敏感正文/headers 的 Dio 请求摘要拦截器。通过 GetX Bindings 注入同一个 Logger 实例。
- `core/platform/native_cutout_background_removal_service.dart` 实现 `BackgroundRemovalService`，串行调用 Android ML Kit Subject Segmentation 或 iOS Vision；图片只写临时文件并在完成后清理，输出透明 PNG 字节，不接入上传服务。
- `features/*/domain` 定义 feature 模型和仓储/service 接口；部分历史文件从 `data/` 路径 re-export domain 类型，业务类型实际维护在 feature domain。
- `data/providers` 维护非敏感供应商目录、本地凭据仓储、GenerationGateway 实现和每家服务商的请求格式/结果解析。
- `features/settings/domain/provider_model.dart` 定义可持久化的 `ProviderModelConfig`（输出能力、图片输入能力）与模型目录接口；`model_selection.dart` 用 `profileId + modelId` 表示具体模型，`model_routing_preferences.dart` 保存默认文本模型、默认生图模型和提示词优化开关；`SharedPreferencesModelRoutingRepository` 使用 `models.routing.preferences.v1`。`ProviderSettingsController` 只允许从已启用模型选择目标，并在模型能力或配置失效时自动回退。
- `features/settings/data/DioProviderModelCatalogRepository`（文件名为 `dio_provider_model_catalog_repository.dart`）实现实时模型目录读取；Freezed DTO 适配不同模型端点，并把输出模态、模型类型和已核实模型系列归一化为文本、图片、视频能力集合，把图片输入映射为“识图”。凭据由 controller 从安全仓储读取，网络请求使用认证头并经过不记录 header/body 的 Dio 日志拦截器。
- `data/providers/adapters` 每家服务商单独实现 domain `ProviderAdapter`，由 `DirectGenerationGateway` 按 providerId 注册与调度；Dio 和图像响应解析等通用传输辅助由 adapter 基类复用。
- `features/*/controllers` 处理 GetX UI 状态并调用 domain repository/service；Widget 不读取凭据或文件，也不持有 Dio。
- `features/studio` 以人物、服装、姿势、描述、确认五步组织试穿流程；前三步未选择时共用问号占位图，用户选图后展示实际照片。人物照必选，确认页汇总可替换素材、可编辑描述并从启用生图模型中按 `profileId + modelId` 选择。AI Costume 男装素材通过 `StudioController.addCatalogOutfitDescription` 添加文字描述并清除服装图，避免将 CC BY-ND 图像放进生成请求。`StudioPreferencesRepository` 将最近使用的 `ModelSelection` 保存在 SharedPreferences，不存 API Key。存在识图文本模型且开关开启时，`StudioController` 先调用 `PromptOptimizationGateway` 优化提示词，失败回退原始 prompt；像素图始终由本次选择的图像模型生成。
- `features/gallery/data` 包含 PoseWear 与 AI Costume 独立目录适配器及 `CombinedCatalogRepository`。PoseWear 解析静态站点脚本；AI Costume 解析公开 `data.json` 元数据，并从其 GitHub raw 仓库读取图像。Gallery Dio 用 `dio_cache_interceptor` 提供有界 LRU 内存缓存，页面不直接请求网络。应用不持久化素材状态，灵感生成结果也不经过 data repository 持久化；应用进程启动后由 `GalleryController` 重新请求三套，导航切换复用 controller 内存状态。
- `features/gallery/domain/library_filter.dart` 定义白模/深度显示模式、带真实数量的筛选选项以及服装分类强类型值；`features/gallery/presentation/material_library_filter.dart` 组合 TDesign `TPopoverAnchor`、筛选按钮和暂存式筛选表单。姿势筛选显示模式、体系、动态动作分类与视角；人像筛选分区、发长、动态发型与热门；服装筛选性别与类别。Widget 不在标题或提示词中推断分类。
- `CatalogRemoteImage` 在卡片先加载缩略图、失败时回退原图；详情加载原图、失败时回退目录中的缩略图。图库图片仍通过 `GalleryController.loadImage` 与 `ExtendedImage.memory` 呈现。`catalog_image_preview.dart` 把当前素材的多角度原图/缩略图回退和初始角度组装为 `PoseWearRemoteImageSource`，供卡片、搜索、参考区和详情共用。所有内容图片使用 `BoxFit.contain`。
- `gallery_detail_page.dart` 使用 TDesign `TSwiper` 呈现多角度主图；媒体区覆盖左右切换、页码与全屏入口。1–3 个角度在轮播下方以等宽 TDesign 按钮显示真实角度名称，超过 3 个时改用固定宽度横向滚动并移除末端空白。详情不提供收藏按钮，来源、作者、许可、成人标记和带入试穿操作保持单列。
- PoseWear 人像目录无半身/全身或男女分组，素材库人像 Tab 不展示这类子筛选，完整列表直接可见。
- `PoseWearSearchField` 为图库与服务商搜索页共用的 TDesign `TInput` 组合，在 48 dp AppBar 工具栏中保持文字垂直居中；服务商搜索页通过集中路由表注册。
- `features/gallery/data/posewear_catalog_dto.dart` 定义 PoseWear DTO；`ai_costume_catalog_dto.dart` 定义 AI Costume 的 Freezed manifest、item 与多语言关键词 DTO；生成字段解析代码由 json_serializable/build_runner 维护。`GalleryController` 通过 `ProviderSettingsController` 选取默认生图模型，先建立三套互不重复的参考素材和三页占位，再并行调用三次生成；每套可按需要先调用默认识图文本模型优化 prompt，服务商返回后交给 `BackgroundRemovalService` 在设备端抠图。每页独立保存结果、进度和错误，自动灵感排除成人内容与 AI Costume 男装图；这些结果只存活于当前进程，不恢复旧快照。`gallery_page.dart` 使用 `PageView` 展示三套结果，左右两侧垂直中心放置 44 dp 圆形 `TButton`，当前页变化同步更新参考素材。
- `ProviderProfile`、模型路由对象和远程序列化 DTO 使用 Freezed + json_serializable；持久化 JSON 调用模型的 `toJson`/`fromJson`，生成代码不手动编辑。素材目录、收藏、浏览记录与提示词组合不引入本地行模型。
- `features/*/presentation` 组合 TDesign 控件、TDesign 主题 token 和产品专属布局。
- 图片选择通过 `LocalPhotoRepository` 封装 `image_picker`；生成结果只保留在 `StudioController` 内存。分享和保存分别通过 `ResultExportRepository` 调用系统分享面板和系统照片图库，不写入应用私有生成历史。

## 图标资源规则

`pubspec.yaml` 显式声明 `assets/icons/`。`flutter_gen_runner` 按目录内容生成 `lib/gen/assets.gen.dart`；界面将 `Assets.icons.*` 的 `AssetGenImage` 强类型常量传入 `PoseWearGlyph`/`PoseWearBrandMark`，由 `ExtendedImage.asset` 加载本地 WebP。新增/删除资源后运行 `dart run build_runner build`，不要手工维护路径表。试穿页使用 `ExtendedImage.memory` 展示已选照片和生成结果；未选状态使用 `Assets.icons.questionPlaceholder`，不保留按类别制作的示例预览图。所有图标图稿由 imagegen 技能绘制；常规单色图标采用透明白色图层，经 TDesign 主题色着色，问号占位图保留生成的柔和蓝色。当前项目不使用 Flutter `Icon`、`Icons`、`IconData`、TDesign 字体图标或远程图标 URL。TDesign 输入、标签、单元格、对话框和 Toast 的内置图标入口显式关闭或只使用本地图像。原生启动图标也由 imagegen 绘制；Android API 26 及以上使用 `mipmap-anydpi-v26/ic_launcher.xml` 定义 adaptive icon，并以纯黑背景层和 432×432 WebP 前景显示；旧版使用 192×192 WebP，iOS `AppIcon.appiconset/Contents.json` 强引用单尺寸 1024 PNG，由 Xcode 生成其他尺寸。FlutterGen 生成 Dart 资源引用代码，不绘制或修改图稿。

## 日志

`main.dart` 在启动时初始化单一 logger 实例；GetX Bindings 将其注入 controller、repository 与 `DirectGenerationGateway`。日志使用 `[ClassName]` 前缀和闭包懒求值。trace/debug 留给流程诊断，info 记录正常业务节点及 HTTP 请求/响应摘要，warning 用于可恢复或被拒绝的操作，error 用于执行失败，fatal 用于应用启动等无法继续的错误。该纯客户端项目不区分开发/正式环境，也不上传日志；日志写入控制台和应用私有目录的 `logs/posewear.log`，最大 1 MiB 并保留最多 5 个归档文件。Dio 拦截器只记录脱敏 URL、方法、状态码、耗时和错误类型，不记录 headers、正文或原始异常文本。

## 后续扩展边界

- 新增素材目录来源时，为 Catalog 建立独立 `data/domain/presentation` 适配，并验证 source URL、作者、许可证、署名、性别和内容标记；目录图像只在 `imageMayBeSentToProvider` 允许时进入生成请求。AI Costume 图片使用 GitHub raw 路径，不伪造其站点的同源图片请求头。
- 新增本地数据或导入导出时，为每项数据定义版本化 schema 与 repository；API Key 只能进入系统安全凭据存储。当前不新增素材状态数据库。
- 新增服务商时，核对该供应商的图像端点、模型、参考图格式、区域、错误与安全审核规则；禁止只凭 OpenAI-compatible 聊天接口推断图像接口兼容。
- 通用控件先检查 TDesign 和成熟 Android/iOS 插件；自定义实现只覆盖产品规则或库未覆盖的最小部分，并在架构文档中记录原因。
- 不增加账号、云同步、素材收藏、最近浏览、提示词组合、生成图历史、对象存储、遥测或自建图像代理服务。
