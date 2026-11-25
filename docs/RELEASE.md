# Android 发布构建

## 签名材料

Android release 构建从本机 `android/key.properties` 读取签名配置，keystore 位于 `android/app/upload-keystore.jks`。这两个文件均被 `.gitignore` 排除，不得提交到公开仓库。

`android/key.properties` 的格式如下，值不得写入文档或日志：

```properties
storeFile=upload-keystore.jks
storePassword=<store password>
keyAlias=<key alias>
keyPassword=<key password>
```

发布密钥、别名和口令需要离线备份。丢失签名密钥后无法用同一应用包名发布可覆盖安装的更新。

## GitHub Actions

工作流 `.github/workflows/android-release.yml` 只能通过 Actions 页面的 **Run workflow** 手动启动，不会在推送代码时自动运行。

仓库 Secrets 需要配置：

- `ANDROID_KEYSTORE_BASE64`：JKS 文件的 Base64 文本。
- `ANDROID_KEYSTORE_PASSWORD`：keystore 口令。
- `ANDROID_KEY_ALIAS`：签名密钥别名。
- `ANDROID_KEY_PASSWORD`：签名密钥口令。

普通手动构建时保持 `publish_release=false`，只生成并保留 Actions artifact。发布构建时勾选 `publish_release=true`，工作流会根据 `pubspec.yaml` 的版本生成 `v<version>` 标签；如果 Release 尚不存在则创建，否则更新 Release 并覆盖上传同一版本的产物。

发布产物包括：

- 通用签名 APK：`my-style-v<version>.apk`
- Google Play AAB：`my-style-v<version>.aab`
- SHA-256 校验文件：`SHA256SUMS.txt`

工作流会先运行代码生成、静态分析和 Flutter 测试，再构建并验证 APK 签名。签名材料和 `key.properties` 只临时存在于该次 Actions 运行器中。

## 本地构建

本机已有签名材料时，可直接运行：

```sh
flutter pub get
dart run build_runner build
flutter analyze
flutter test --reporter expanded
flutter build apk --release
flutter build appbundle --release
```

输出位于 `build/app/outputs/flutter-apk/app-release.apk` 和 `build/app/outputs/bundle/release/app-release.aab`。

当前 Actions 只构建 Android 产物。iOS 构建需要 macOS、Xcode 和 Apple Developer 签名配置。
