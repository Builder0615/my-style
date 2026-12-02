# My Style

> 面向 Android 与 iOS 手机的穿搭灵感和 AI 试穿应用。浏览穿搭参考，选择人物、服装与姿势，再连接自己配置的 AI 服务商生成试穿效果。

[![Latest release](https://img.shields.io/github/v/release/Builder0615/my-style?display_name=tag)](https://github.com/Builder0615/my-style/releases/latest)
[![Flutter](https://img.shields.io/badge/Flutter-3.47.7-02569B?logo=flutter)](https://flutter.dev)
[![Platforms](https://img.shields.io/badge/platform-Android%20%7C%20iOS-brightgreen)](#平台与下载)

[下载最新 Android 版本](https://github.com/Builder0615/my-style/releases/latest) · [产品功能](#产品功能) · [隐私与数据](#隐私与数据) · [本地构建](#本地运行与构建) · [项目文档](#项目文档)

## 应用预览

<table>
  <tr>
    <th>AI 服务与模型配置</th>
    <th>试穿前确认</th>
    <th>生成结果与导出</th>
  </tr>
  <tr>
    <td><img src="design/AI支持.png" alt="AI 服务商和模型设置页面预览" width="260"></td>
    <td><img src="design/AI试穿-确认汇总.png" alt="选择人物、服装和姿势后的确认页面预览" width="260"></td>
    <td><img src="design/试穿结果方案B.png" alt="生成结果及导出方式页面预览" width="260"></td>
  </tr>
</table>

以上图片用于说明界面与交互：AI 支持、试穿确认和结果页为设计稿；人物与服装图片仅是图稿示例，不代表应用内置图库或真实模型输出。最新导航和功能范围以当前代码及[设计说明](design/README.md)为准。

## 产品功能

| 功能 | 体验 |
| --- | --- |
| 穿搭灵感 | 展示三套可切换的搭配结果；配置好可用的图像模型后并行生成，重新打开应用或手动刷新可获得新方案。 |
| 素材库 | 浏览姿势、服装与人像参考，使用分类筛选、跨分类搜索、详情和多角度图片查看。 |
| AI 试穿 | 按人物、服装、姿势、描述和确认的流程准备输入；人物照片必选，服装、姿势和描述可选。 |
| AI 服务商 | 配置自选服务商或兼容接口，分别指定文本模型和图片生成模型；启用识图文本模型后可选择提示词优化。具体图片生成功能取决于已实现的服务商适配器和模型能力。 |
| 结果导出 | 预览结果，使用系统分享；确认后保存成图或穿搭海报到系统照片图库。 |
| 个性化 | 简体中文/英文界面、跟随系统/浅色/深色主题，支持 Android 与 iOS 的手机布局。 |

### 生成流程

1. 选择一张人物照片，并按需加入服装、姿势参考和文字描述。
2. 选择已配置的图片生成模型；可选地先用支持识图的文本模型整理描述。
3. 点击生成后，所选输入按服务商接口要求发送给你配置的服务商。没有指定背景时，应用会尝试生成透明背景，并在设备端执行主体分割。
4. 预览结果后选择分享，或确认保存到系统照片图库。

设备端显示的生成百分比是客户端估算，不是服务商提供的实时任务进度。

## 平台与下载

GitHub Release 提供签名 Android APK、Google Play AAB 和 SHA-256 校验文件：

- [下载 APK（Android 安装包）](https://github.com/Builder0615/my-style/releases/latest/download/my-style-v0.0.2.apk)
- [下载 AAB（Google Play 发布包）](https://github.com/Builder0615/my-style/releases/latest/download/my-style-v0.0.2.aab)
- [查看 SHA-256 校验文件](https://github.com/Builder0615/my-style/releases/latest/download/SHA256SUMS.txt)
- [查看所有版本与更新说明](https://github.com/Builder0615/my-style/releases)

当前 Release 不提供可直接安装的 iOS 包。iOS 版本需要在 macOS/Xcode 中使用 Apple 开发者签名配置构建。

## 开始使用

1. 从 [最新 Release](https://github.com/Builder0615/my-style/releases/latest) 下载 APK 并安装。
2. 打开应用，在“设置 → AI 支持”中添加你选择的服务商，填写 Base URL、API Key，并启用模型。
3. 分别选择默认文本模型和图片生成模型。图片输入能力不等于图片输出能力；只有已实现适配器支持的模型可用于生成。
4. 进入“灵感”浏览搭配，或点击试穿入口，选择照片并开始生成。

API Key 由 Android/iOS 平台安全凭据存储管理。模型调用可能产生服务商费用，使用前请查看相应服务条款和隐私政策。

## 隐私与数据

- 应用不要求账号，不提供云同步或应用内生成历史。
- 本机照片只会在用户发起生成时，按选择发送给当前配置的 AI 服务商。
- API Key 不放在普通设置数据、日志或请求 URL 中；日志不记录照片、完整提示词、请求/响应正文或服务商原始异常文本。
- 灵感和试穿结果只保留在当前应用进程内存。用户确认保存后，图片写入系统照片图库。
- 素材目录与图片按各自来源加载；详情中记录的作者、许可和图片提交规则见素材元数据与[第三方许可清单](THIRD_PARTY_NOTICES.md)。

## 技术结构

项目按功能分层组织：Presentation 处理界面与交互，Domain 保存业务规则和接口，Data 实现仓储及服务商适配。GetX 集中管理状态、路由、依赖、主题与中英文文案；Widget 通过控制器调用用例或仓储。不同图像服务商统一接入 GenerationGateway。

主要技术：

- Flutter / Dart，目标平台为 Android 与 iOS 手机。
- GetX 与 TDesign Flutter，用于状态、路由、国际化、主题和组件。
- Dio、独立服务商适配器与 GenerationGateway，用于模型目录和图像生成。
- flutter_secure_storage，用于 API Key；shared_preferences 只保存非敏感偏好。
- extended_image、photo_view，用于图片展示和全屏查看。
- FlutterGen、Freezed、json_serializable，用于强类型资源和数据模型。

## 本地运行与构建

需要 Flutter 3.47.7（Dart 3.13.5）及 Android Studio 或 Xcode 的对应平台工具链。

~~~sh
flutter pub get
dart run build_runner build
flutter analyze
flutter build apk --release
flutter build appbundle --release
~~~

Android release 需要本机的 android/key.properties 和 android/app/upload-keystore.jks 签名材料；这两个文件已加入 .gitignore，不要提交到 Git。iOS 构建还需要 Xcode 与 Apple 签名配置。详细步骤见 [Android 发布构建说明](docs/RELEASE.md)。

## 项目文档

- [实现计划与首版范围](docs/IMPLEMENTATION_PLAN.md)
- [系统设计](docs/SYSTEM_DESIGN.md)
- [项目结构](docs/PROJECT_STRUCTURE.md)
- [视觉方向](docs/ART_DIRECTION.md)
- [动效规范](docs/ANIMATION_SPEC.md)
- [质量与 lint](docs/QUALITY_AND_LINT.md)
- [Android Release 流程](docs/RELEASE.md)
- [第三方素材、商标与依赖许可](THIRD_PARTY_NOTICES.md)
- [界面设计图与交互说明](design/README.md)

## 素材、许可与贡献

仓库当前为 public，但根目录没有项目级 LICENSE；公开可见不代表原创代码、文案或图稿已获再分发授权。第三方图片、Logo、代码和依赖适用各自许可，请先阅读[第三方许可清单](THIRD_PARTY_NOTICES.md)。其中记录了仍需权利人确认的素材范围；本项目不宣称所有第三方素材已获商用、再分发或模型提交授权。

欢迎通过 Issue 讨论缺陷与改进建议。提交代码前请遵循 [AGENTS.md](AGENTS.md) 与 [质量规范](docs/QUALITY_AND_LINT.md)。
