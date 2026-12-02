# ImageGen 图标资产

PoseWear 的所有 UI 与原生应用图标均由内置 `image_gen` 工具绘制。本地 UI 图标保存在 `assets/icons/`，以 WebP 格式打包。FlutterGen 根据 `pubspec.yaml` 自动生成 `lib/gen/assets.gen.dart`，UI 通过 `Assets.icons.*` 的 `AssetGenImage` 强类型引用资源。透明白色图稿运行时按 TDesign 语义 token 着色；App Icon 使用完整留边的黑底白色时尚女性剪影，并保留其黑白外观。

## 生成来源与共同风格

- 工具：Codex 内置 `image_gen`（imagegen 技能）；未使用 CLI/API 模式。
- 日期：首批图标 2026-11-23；App Icon 自适应安全区版本、问号占位图、灵感缺省插画、试穿入口插画和素材筛选图 2026-11-24；三个素材分类缺省插画、全屏入口图、灵感轮播箭头及两枚灵感操作图 2026-11-25。“我的”导航图、收藏、浏览历史和提示词组合图稿已随对应功能或页面删除。
- 来源与作者：在本任务中为 PoseWear 生成，无外部素材或第三方图标库。
- UI 图标 prompt 共性：单个、居中、透明画布、TDesign 风格、适合手机小尺寸阅读；常规单色图标用白色轮廓或剪影并按主题着色。问号占位图保留柔和蓝色圆环和问号，不做主题染色；灵感缺省插画与试穿入口是复杂的全彩图稿，不做单色染色。主设置 Tab 复用 `settings.webp`，不再维护“我的”导航图。每项使用下表中的独立 subject 方向。
- 应用标志：基于既有黑底白色女性侧脸与肩胸剪影，用 imagegen 调整主体比例，让头发、脸、耳饰、肩部和上半身完整收在画布内；黑色背景覆盖到画布边缘，不添加文字或装饰。
- 强引用：Dart UI 资源由 FlutterGen 的 `Assets.icons.*` 与 `PoseWearGlyph`/`PoseWearBrandMark` 引用；Android manifest 的 `@mipmap/ic_launcher` 在 API 26 及以上解析为 adaptive icon，旧版使用 WebP；iOS AppIcon 由 `Contents.json` 静态引用。
- 生成工具：`flutter_gen_runner`（MIT，开发依赖）与 `build_runner`（BSD-3-Clause，开发依赖）；两者仅在开发时生成 Dart 引用，不进入应用运行时，也不绘制或修改图稿。新增/替换资产后运行 `dart run build_runner build`。FlutterGen 按资源名提供具名 `AssetGenImage` getter，避免手写路径字符串。

## 服务商品牌 Logo

供应商选择页应显示对应厂商、聚合平台或网关的品牌 Logo，避免用通用两字母占位。品牌 Logo 与本项目绘制的通用 UI 图标分开管理：使用可核实来源的官方 SVG/WebP 资源，不通过 imagegen 重绘商标；逐项记录 source URL、作者/权利方、许可和署名要求。资源放入本地目录并通过 FlutterGen 生成强类型引用，界面不得使用字体图标、Unicode 字符或远程 Logo URL。当前 `design/服务商选择.png` 中的标记仅供排版示意，不等同官方 Logo。

各文件的来源、许可、商标限制和待核验项统一记录在 [第三方许可清单](../THIRD_PARTY_NOTICES.md)。图标库许可不授予商标权；未完成逐项核验的 Logo 不得直接用于公开发布。

| 资源 | 独立 subject prompt |
|---|---|
| `app_mark.webp` | 黑底满铺、完整显示的白色时尚女性侧脸与上半身剪影、长发和耳饰；人物缩进 Android adaptive icon 安全区，四周保留充足黑色边距，避免系统遮罩裁掉轮廓。 |
| `sparkle.webp` | 居中的四角星，凹弧边，四个尖角均匀。 |
| `search.webp` | 放大镜，圆形镜片和短斜柄。 |
| `filter.webp` | 三条不同旋钮位置的圆角水平调音滑杆，居中、透明画布；用于素材库筛选入口，不采用通用漏斗或字体图标。 |
| `grid.webp` | 四个等大的圆角方格，2×2 均匀排列。 |
| `walk.webp` | 全身行走人物，头、躯干和四肢轮廓易辨，呈自然迈步姿势。 |
| `portrait.webp` | 人像头像剪影，圆头和肩胸轮廓。 |
| `seated_pose.webp` | 坐姿人物剪影，直立躯干和弯曲双腿。 |
| `garment.webp` | 正面短袖 T 恤剪影，领口、衣身和袖子清晰。 |
| `motion.webp` | 三条向前弯曲的平行运动线。 |
| `arrow_outward.webp` | 指向右上方的斜箭头，带清晰箭头尖端。 |
| `chevron_right.webp` | 单个向右折角，由两条等长线组成。 |
| `info.webp` | 圆圈内的小写 i，圆点和竖线居中。 |
| `shield.webp` | 对称盾牌内含对勾。 |
| `settings.webp` | 六齿圆角齿轮和中央开口。 |
| `theme_mode.webp` | 圆角设备轮廓内的太阳与月牙组合，用于主题设置入口。 |
| `theme_preview_system.webp` | 浅色与深色半区并置的窗口缩略图，用于“跟随系统”主题选项。 |
| `theme_preview_light.webp` | 浅蓝窗口、深色标题点和蓝色内容条的浅色主题缩略图。 |
| `theme_preview_dark.webp` | 深蓝窗口、浅色标题点和蓝色内容条的深色主题缩略图。 |
| `language.webp` | 线描地球与双语对话气泡组合，用于语言设置入口和语言弹层头部。 |
| `ai_support.webp` | 芯片、网络节点与连接小圆的紧凑组合，用于 AI 支持入口。 |
| `link.webp` | 两个对角交叠的圆角链环。 |
| `check.webp` | 一笔短左下段接长右上段的对勾。 |
| `add.webp` | 两条等宽圆角直线组成的加号。 |
| `add_photo.webp` | 风景照片框、山形和太阳，右下角加号。 |
| `close.webp` | 两条等宽圆角斜线组成的叉号。 |
| `download.webp` | 向下箭头指向水平托盘。 |
| `back.webp` | 带水平尾杆的左向返回箭头。 |
| `lock.webp` | 正面挂锁，圆角锁梁、锁身和钥匙孔。 |
| `provider.webp` | 一个中心节点连接三个小圆节点，表示图像服务商网络。 |
| `question_placeholder.webp` | 柔和蓝色的圆形轮廓中放置一个居中的问号；抽象表示“尚未选择”，不暗示人物、服装、姿势或素材分类。透明 WebP，不着色。 |
| `inspiration_empty.webp` | 复杂的透明背景时尚编辑插画：蓝色礼服、搭配灵感卡片、布料样本和少量闪光，作为灵感页缺省状态主视觉；保留完整主体并以 `PoseWearArtwork` 全彩图显示，不做主题着色。 |
| `library_empty_pose.webp` | 透明背景的复杂姿势缺省插画：白色人台、多层动作残影、简洁地面阴影和少量蓝色编辑标记；主体完整居中，以 `PoseWearArtwork` 在素材库姿势 Tab 的 216 dp 容器中全彩显示。 |
| `library_empty_outfit.webp` | 透明背景的复杂服装缺省插画：蓝色礼服、服装裁切卡、布料样本与少量闪光；主体完整居中，以 `PoseWearArtwork` 在素材库服装 Tab 的 216 dp 容器中全彩显示。 |
| `library_empty_portrait.webp` | 透明背景的复杂人像缺省插画：蓝发女性胸像与淡紫丝质披肩，柔和高光、简洁编辑构图；主体完整居中，以 `PoseWearArtwork` 在素材库人像 Tab 的 216 dp 容器中全彩显示。 |
| `fullscreen.webp` | 透明背景的白色全屏图标：四个圆角角框围合中心镜头/焦点标记，轮廓比系统图标更精致；运行时以 `PoseWearGlyph` 按 TDesign 文字色着色，用于素材详情媒体区。 |
| `carousel_previous.webp` | 透明背景的白色左向折角箭头，圆角描边、比例接近 iOS 轮播控制，居中并保留充足透明边缘；用于灵感主图左侧 44 dp 圆形按钮。 |
| `carousel_next.webp` | 透明背景的白色右向折角箭头，与上一枚采用相同线宽、圆角和视觉尺寸；用于灵感主图右侧 44 dp 圆形按钮。 |
| `inspiration_try_on.webp` | 透明背景的复杂白色线描插画：礼服衣架、全身镜和少量闪光，表达“用这套搭配试穿”；在主题色按钮中与文字按共同内容行垂直居中。 |
| `inspiration_regenerate.webp` | 透明背景的复杂白色线描插画：首尾相连的循环箭头环绕两套服装卡并带少量闪光，表达“再生成一套”；在描边按钮中与文字按共同内容行垂直居中。 |
| `try_on_entry.webp` | 复杂的透明背景穿搭插画：蓝色礼服置于衣架上，配全身镜与小型闪光，传达“试穿/搭配”入口；用于 56×56 圆形按钮中的 38×38 图像盒，`PoseWearArtwork` 居中显示且不做主题着色。 |

## 平台图标

- Android：`mipmap-anydpi-v26/ic_launcher.xml` 为 API 26 及以上定义 adaptive icon，背景色固定为纯黑，前景图 `mipmap-xxxhdpi/ic_launcher_foreground.webp` 为 432×432 lossless WebP；`mipmap-xxxhdpi/ic_launcher.webp` 是旧版 192×192 lossless WebP。`AndroidManifest.xml` 的 `icon` 和 `roundIcon` 均引用 `@mipmap/ic_launcher`。
- iOS：`ios/Runner/Assets.xcassets/AppIcon.appiconset/PoseWearAppIcon1024.png` 使用同一 imagegen 图稿缩放为 1024×1024 PNG。`Contents.json` 以 universal 单尺寸槽位强引用，Xcode 生成设备所需规格。
- `LaunchImage.imageset` 是启动画面占位图，不属于图标资源。

App Icon 当前版本使用的 imagegen prompt：`Use case: precise-object-edit. Make the entire woman portrait distinctly smaller so it remains fully visible under Android adaptive icon masks. Keep the same figure and show all hair, face, earring, neck, shoulders and complete upper-bust/clothing outline. Center it within a conservative adaptive-icon safe zone; target about 58–62% of canvas width and 68–72% of canvas height, with balanced generous black margins. Keep the full figure well inside the central circular area. Use a pure opaque black background edge-to-edge; no text, frame, border, gradient, shadow, texture, extra objects, gray background or transparency.`

图标重新设计时使用 imagegen 逐项生成并检查小尺寸观感，替换 WebP 后运行 `dart run build_runner build` 更新 FlutterGen 引用，并核对 Android/iOS 原生静态资源清单。项目不包含或运行图稿绘制/图标制作脚本；资源引用代码由通用 FlutterGen/build_runner 自动生成。
