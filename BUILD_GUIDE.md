# APK构建完整指南

## 前置条件

### 1. 安装Flutter
```bash
# 下载Flutter SDK
# 访问 https://docs.flutter.dev/get-started/install

# 验证安装
flutter doctor
```

### 2. 配置Android环境
```bash
# 安装Android Studio
# 配置Android SDK (API 21+)
# 接受Android许可证
flutter doctor --android-licenses
```

## 构建步骤

### 第一步: 准备项目

```bash
cd c:/Users/mat.DESKTOP-2DGHODD/Desktop/codeboddy/woo_manager_app

# 安装依赖
flutter pub get

# 生成Hive适配器
flutter pub run build_runner build --delete-conflicting-outputs
```

### 第二步: 配置签名 (Release版本)

#### 1. 创建密钥库
```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

#### 2. 创建key.properties文件
在 `android/` 目录下创建 `key.properties`:
```properties
storePassword=你的密钥库密码
keyPassword=你的密钥密码
keyAlias=upload
storeFile=../upload-keystore.jks
```

**重要**: 将 `key.properties` 添加到 `.gitignore` 以避免泄露密钥！

### 第三步: 构建APK

#### Debug版本 (测试用)
```bash
flutter build apk --debug
```

#### Release版本 (发布用)
```bash
flutter build apk --release
```

#### App Bundle (Google Play用)
```bash
flutter build appbundle --release
```

### 第四步: 查找生成的文件

```
Debug APK: build/app/outputs/flutter-apk/app-debug.apk
Release APK: build/app/outputs/flutter-apk/app-release.apk
App Bundle: build/app/outputs/bundle/release/app-release.aab
```

## 常见问题

### 问题1: 构建时提示签名错误
**解决**: 确保 `key.properties` 文件存在且路径正确

### 问题2: 依赖下载失败
**解决**: 
```bash
flutter clean
flutter pub cache repair
flutter pub get
```

### 问题3: 构建失败提示Kotlin错误
**解决**: 确保项目使用Kotlin 1.8+
编辑 `android/build.gradle`:
```gradle
ext.kotlin_version = '1.8.22'
```

### 问题4: 应用无法连接网络
**解决**: 检查 `AndroidManifest.xml` 中的权限配置:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
```

## 优化APK大小

### 1. 启用代码混淆
在 `android/app/build.gradle` 中:
```gradle
buildTypes {
    release {
        minifyEnabled true
        proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
    }
}
```

### 2. 压缩资源
在 `android/app/build.gradle` 中:
```gradle
android {
    buildTypes {
        release {
            shrinkResources true
        }
    }
}
```

### 3. 按架构构建 (减小APK体积)
```bash
# 仅构建ARM架构
flutter build apk --release --target-platform android-arm64

# 构建特定架构
flutter build apk --release --split-per-abi
```

## 安装APK到设备

### 方法1: 通过ADB
```bash
# 连接设备
adb devices

# 安装APK
adb install build/app/outputs/flutter-apk/app-release.apk

# 或安装Debug版本
adb install build/app/outputs/flutter-apk/app-debug.apk
```

### 方法2: 直接安装
将APK文件复制到Android设备，使用文件管理器打开安装

## 发布到Google Play

### 1. 创建Google Play开发者账号

### 2. 上传App Bundle
```bash
flutter build appbundle --release
```

### 3. 填写应用信息
- 应用名称: WooCommerce管理器
- 描述: 本地WooCommerce管理工具
- 分类: 工具
- 截图: 准备至少2张截图

### 4. 上传签名密钥
使用 `upload-keystore.jks`

## 版本管理

### 修改版本号
编辑 `pubspec.yaml`:
```yaml
version: 1.0.0+1
```

格式: `主版本.次版本.修订版本+构建号`

## 测试清单

构建前确保:
- [ ] 所有功能正常工作
- [ ] 在不同Android版本测试 (5.0, 6.0, 10, 11, 12, 13, 14)
- [ ] 测试离线模式
- [ ] 测试扫码功能
- [ ] 测试网络异常情况
- [ ] 检查内存泄漏
- [ ] 验证权限请求流程

## 自动化构建脚本 (可选)

创建 `build.sh`:
```bash
#!/bin/bash
echo "开始构建APK..."
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter build apk --release
echo "APK构建完成！"
echo "位置: build/app/outputs/flutter-apk/app-release.apk"
```

使用:
```bash
chmod +x build.sh
./build.sh
```

## 性能优化建议

1. **减小APK大小**:
   - 使用 `split-per-abi` 按架构分割
   - 启用ProGuard混淆
   - 压缩图片资源

2. **提高应用性能**:
   - 使用 `const` 构造函数
   - 避免不必要的rebuild
   - 使用ListView.builder而非ListView

3. **减少内存使用**:
   - 释放未使用的资源
   - 使用ListView的缓存机制
   - 及时清理Controller

## 安全建议

1. **保护密钥**:
   - 不将 `key.properties` 提交到版本控制
   - 不在代码中硬编码敏感信息
   - 使用环境变量存储密钥

2. **API安全**:
   - 验证所有网络请求
   - 使用HTTPS
   - 实现错误处理

3. **数据安全**:
   - 加密敏感数据
   - 使用安全的本地存储
   - 遵循最小权限原则
