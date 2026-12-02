# 第三方素材、商标与依赖许可清单

> 核对日期：2026-11-26
>
> 本文是工程合规记录，不是法律意见，也不替代权利人或专业法律顾问的授权确认。

## 使用边界

- 公开可访问不等于允许复制、再分发、商用、改编、发送给第三方模型或用于训练。
- 代码许可、图片/字体许可、AI 服务条款和商标许可是四类不同权利；其中一项许可不能替代另一项。
- 只要资源未明确授权，就不得把它复制进仓库、打包进安装包或作为“可自由使用”的素材继续分发。
- 新增、替换或升级资源与依赖时，必须同步更新本文和 `README.md`，并保留来源、作者/权利方、许可、获取日期和限制。

## 本项目原创内容

当前仓库根目录没有 `LICENSE`、`NOTICE` 或其他项目级开放源代码许可。除非权利人另行添加明确许可，否则不要把本仓库公开可见理解为已授权复制、修改、分发、商用或再许可本项目原创代码、文案和图稿。

未来若决定开源本项目原创代码，应由权利人单独添加 `LICENSE`。项目级许可证不能覆盖第三方代码、图库图片、厂商 Logo、字体或 AI 生成服务的输出条款。

## 图库与远端素材

### PoseWear

| 项目 | 现状 |
| --- | --- |
| 上游代码 | `atuizz/posewear` 的代码采用 MIT；该许可不覆盖图片素材。 |
| 人像 | 作者 `@agi_aibusi`，标注 CC0 1.0。作者希望不要原样批量转载；即使 CC0 不强制署名，也应保留来源并避免批量复制。 |
| 姿势、深度姿势、服装、动画服装 | 作者 `ギア / @giaaibusi`。上游说明商用与转载请向作者确认；当前目录记录为“未注明；再使用前需联系作者”。 |
| 项目使用方式 | 图片不复制进仓库或安装包，应用在运行时从上游加载；目录项保留来源、作者、许可和成人标记。 |
| 必须遵守 | 在取得明确许可前，不得把姿势、深度姿势、服装或动画服装图片作为可再分发素材，也不得把它们当作已获商用或模型提交授权的资源。 |

**发布阻断项：** 当前 `CatalogAsset.imageMayBeSentToProvider` 的默认值为 `true`，PoseWear 条目没有逐项覆盖该值。取得书面许可前，发布版本应将这些条目显式设为不可发送、从相关生成流程排除，或停止使用对应素材；仅依赖代码默认值不能证明已经获得许可。取得许可的内容至少要明确覆盖：应用展示、商业发布、缓存/再分发，以及向用户配置的图像服务商提交。

上游参考：

- <https://github.com/atuizz/posewear/blob/main/README.md>
- <https://posewear.pages.dev/>

### AI Costume 男装

| 项目 | 现状 |
| --- | --- |
| 上游代码 | `lwmxiaobei/ai-costume` 的代码采用 MIT；该许可不覆盖图片。 |
| 图片 | `output/menswear-1200/`、预览图及对应压缩预览采用 CC BY-ND 4.0。 |
| 作者 | `lwmxiaobei (@linxiaobei888)` |
| 图片来源 | <https://ai-costume-zh.lwmlxy520.workers.dev/> |
| 许可 | <https://creativecommons.org/licenses/by-nd/4.0/> |
| 项目使用方式 | 只从公开 GitHub raw 路径加载，不复制进仓库；详情页显示作者、来源和许可链接；保持完整画幅，不裁切；标记 `imageMayBeSentToProvider: false`，试穿时只使用双语文字描述。 |

署名必须保留作者、来源和许可链接，并保留随附的版权与免责声明。可以制作改编版本供自己使用，但不得分享或公开发布裁切、滤镜、合成、重绘等改编版本；不得增加额外法律或技术限制。若未来改变展示方式、增加导出分发或发送图片给模型，必须先重新评估许可。

上游参考：

- <https://github.com/lwmxiaobei/ai-costume>
- <https://github.com/lwmxiaobei/ai-costume/blob/main/ASSETS_LICENSE.md>

## 本地图稿

`assets/icons/` 中的产品图标、Android/iOS 启动图标，以及 `design/` 中的界面设计图稿均由本项目使用 Codex 内置 imagegen 技能生成；`docs/ICON_ASSETS.md` 记录了生成日期和用途，未声明引用外部图库。

- “AI 生成”不自动等于无版权、无商标或无服务条款风险；商业使用前仍须核对生成服务当时的输出与商业使用条款。
- 设计稿中的厂商标记只是界面示意，不是可自由使用的官方 Logo 资源；公开仓库或发布设计稿时仍需遵守对应品牌规范。
- 这些图稿没有在本清单中重新授权给第三方；项目级许可证决定前，不应单独复制或再分发。

## 服务商品牌 Logo

`assets/providers/` 当前包含 50 个 SVG 和 2 个 WebP。所有厂商名称与图形标识归各厂商或其权利人所有，只可用于识别用户实际配置的服务商，不表示合作、认证、赞助或背书。

2026-11-25 对本地 SVG 进行路径数据比对，结果如下：

- 除 `meta.svg`、`modal.svg`、`qwen.svg`、`runpod.svg` 外，其余 46 个 SVG 的全部 `<path>` 数据与 `@lobehub/icons-static-svg@1.106.0` 中的文件完全一致。Lobe Icons 仓库采用 MIT；该许可只覆盖图标文件和代码，不授予任何品牌商标权。
- `modal.svg` 与 Simple Icons 的 Modal 图标路径一致。Simple Icons 仓库采用 CC0，但其免责声明明确说明单个图标可能有独立许可；Modal 图标的单独许可仍需核验。
- `meta.svg`、`qwen.svg` 的本地来源未能从现有记录确认；补记官方来源或替换前不得宣称其为官方资产。
- `runpod.svg` 与 Runpod 当前官方 Brand Kit 的 Logo 不一致；应替换为官方当前文件，或从公开版本移除。
- `agnes.webp` 的来源证据指向 Agnes AI 官方站点图片 <https://agnes-ai.com/images/biglogo.png>；需补充下载日期并核对品牌规范。
- `segmind.webp` 的本地来源未记录；Segmind 官方站点提供 <https://www.segmind.com/logos/providers/segmind.svg>，发布前应改用可核实文件或移除。

通用限制：

- 不要把 Lobe Icons、Simple Icons 或其他图标库的许可当作厂商商标授权。
- 不得拉伸、裁切、改色、加阴影/描边、重排元素、重绘或添加文字；不要暗示应用获得厂商认证或合作。
- 发布前为每个文件补齐 `sourceUrl`、权利方、许可、品牌规范链接和下载日期。无法补齐的文件应替换为通用 `provider` 图稿或移除。
- Runpod 品牌规范明确说明：使用品牌不表示合作或背书，且应按官方文件使用，不得改变形状、颜色、组成或添加效果。参考 <https://www.runpod.io/brandkit> 与 <https://brand.runpod.io/brand.json>。

## Dart 与 Flutter 依赖

以下为 2026-11-25 按 `pubspec.lock` 锁定的直接依赖。许可证 ID 已用本地包内 `LICENSE` 文件核对；完整依赖树以 `pubspec.lock` 和各包 `LICENSE` 为准。

| 包 | 锁定版本 | 范围 | 许可证 |
| --- | --- | --- | --- |
| `dio` | 5.11.1 | 运行时 | MIT |
| `dio_cache_interceptor` | 4.0.7 | 运行时 | Apache-2.0 |
| `easy_refresh` | 3.5.1 | 运行时 | MIT |
| `extended_image` | 10.1.0 | 运行时 | MIT |
| `flutter_svg` | 2.5.0 | 运行时 | MIT |
| `flutter_secure_storage` | 11.2.0 | 运行时 | BSD-3-Clause |
| `gal` | 3.0.1 | 运行时 | BSD-3-Clause |
| `get` | 4.7.3 | 运行时 | MIT |
| `image_picker` | 1.2.4 | 运行时 | Apache-2.0 |
| `logger` | 2.8.0 | 运行时 | MIT |
| `native_cutout` | 0.4.0 | 运行时 | MIT |
| `path_provider` | 2.1.6 | 运行时 | BSD-3-Clause |
| `shared_preferences` | 2.5.6 | 运行时 | BSD-3-Clause |
| `tdesign_flutter` | 1.1.0 | 运行时 | MIT |
| `freezed_annotation` | 3.1.0 | 运行时 | MIT |
| `json_annotation` | 4.12.0 | 运行时 | BSD-3-Clause |
| `share_plus` | 13.3.1 | 运行时 | BSD-3-Clause |
| `screenshot` | 3.0.0 | 运行时 | MIT |
| `permission_handler` | 13.0.2 | 运行时 | MIT |
| `photo_view` | 0.15.0 | 运行时 | MIT |
| `build_runner` | 2.16.2 | 开发 | BSD-3-Clause |
| `flutter_gen_runner` | 5.15.0 | 开发 | MIT |
| `flutter_lints` | 6.0.0 | 开发 | BSD-3-Clause |
| `freezed` | 4.0.3 | 开发 | MIT |
| `json_serializable` | 6.15.2 | 开发 | BSD-3-Clause |
| Flutter SDK（`flutter`、`flutter_test`、`integration_test`） | 当前 SDK | 运行时/开发 | Flutter SDK 自身许可及其随附第三方 notices |

注意：

- 上述许可证 ID 不是全部相同的“开源许可证”；MIT、BSD-3-Clause 和 Apache-2.0 的通知、版权声明和再分发义务必须分别满足。
- 传递依赖同样受各自许可约束，不能只看直接依赖；新增或升级依赖后应重新检查 `pubspec.lock`。
- Flutter 构建会在 `flutter_assets/NOTICES.Z` 中汇总参与构建的包和第三方组件许可。当前 Android 和 iOS 构建产物中可见该文件，但应用没有“开源许可”或 `showLicensePage` 入口；只打包 notices 不代表用户可查阅，也不代表所有原生依赖已核验。
- `native_cutout` 只在生成后于设备本地执行主体分割，不上传图片。Android 依赖 Google Play Services 按需下载 ML Kit Subject Segmentation 模型；iOS 使用 Vision，需要 iOS 17+ 真机。Google ML Kit/Google Play Services 和 Apple Vision 的系统组件与数据处理条款需在发布前按最终目标系统版本复核。
- 发布前应补充应用内第三方许可页面，并确认 release APK/AAB 和 IPA 中的 notices 可访问且完整。

## 发布前核验清单

- [ ] 决定本项目原创内容的授权方式；若开源，添加根 `LICENSE`，不要用第三方许可证顶替。
- [ ] 取得 PoseWear 非人像图片的书面商用/再分发/模型提交许可，或移除相关展示与提交路径并显式设置 `imageMayBeSentToProvider: false`。
- [ ] 保持 AI Costume 的作者、来源、CC BY-ND 4.0 链接可见；确认没有裁切、滤镜、合成改编或图片提交给生成服务商。
- [ ] 为 `assets/providers/` 每个文件建立来源与商标使用记录；无法核实的替换或移除，确认没有暗示厂商合作或背书。
- [ ] 复核新增/升级的 Dart、Android 和 iOS 依赖许可，确认没有与发布方式冲突的 copyleft、通知或商业条款。
- [ ] 加入应用内第三方许可入口，并在 release APK/AAB、IPA 中核验 `NOTICES.Z` 与人工维护的素材/商标清单。
- [ ] 核对 imagegen 服务的商业使用条款，并检查设计稿中的厂商标识。
- [ ] 由权利人或专业法律顾问复核上述待定项；未完成的阻断项不得对外宣称“完全合规”。

## 变更规则

新增资源或依赖时，先记录再合并：

1. 保存原始来源 URL、作者/权利方、许可名称与链接、获取日期和使用范围。
2. 判断是否需要署名、是否允许商用/改编/再分发，以及能否发送给外部服务商。
3. 无法确认时默认不复制、不打包、不对外分发，先使用有明确授权的替代资源。
4. 更新 `pubspec.yaml`、FlutterGen、本文和 `README.md`，并补充相应测试或人工验收记录。

## 附录：Lobe Icons MIT 许可

适用于 `assets/providers/` 中与 Lobe Icons 路径一致的图标文件；不适用于其中的厂商名称、商标或品牌标识权。

```text
MIT License

Copyright (c) 2023 LobeHub

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```
