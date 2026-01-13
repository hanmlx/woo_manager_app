# 🚀 快速构建指南

## ✅ 已修复的问题

### 问题1: Java版本不兼容
- **错误**: Unsupported class file major version 65 (Java 21/24)
- **解决**: 升级Gradle到8.5，AGP到8.1.0

### 问题2: Flutter Gradle插件应用方式
- **错误**: You are applying Flutter's main Gradle plugin imperatively
- **解决**: 改用声明式plugins块

---

## 📦 构建步骤

### 1. 清理并安装依赖
```cmd
cd c:/Users/mat.DESKTOP-2DGHODD/Desktop/codeboddy/woo_manager_app

flutter clean
flutter pub get
```

### 2. 生成Hive适配器
```cmd
flutter pub run build_runner build --delete-conflicting-outputs
```

### 3. 构建Debug APK
```cmd
flutter build apk --debug
```

### 4. 构建Release APK (可选)
```cmd
flutter build apk --release
```

---

## 🎯 使用批处理脚本

### 自动修复并构建
```cmd
fix_build.bat
```

### 完整构建流程
```cmd
build.bat
```

---

## 📂 APK输出位置

- **Debug**: `build/app/outputs/flutter-apk/app-debug.apk`
- **Release**: `build/app/outputs/flutter-apk/app-release.apk`

---

## ⚙️ 配置说明

### 当前配置
- **Gradle**: 8.5
- **Android Gradle Plugin**: 8.1.0
- **Kotlin**: 1.9.10
- **compileSdk**: 34
- **minSdk**: 21 (Android 5.0)
- **targetSdk**: 34 (Android 14)
- **Java版本**: 17

### 兼容性
- ✅ Flutter 3.x
- ✅ Java 17/21/24
- ✅ Android 5.0+

---

## 🔍 故障排查

### 构建失败？
1. 检查Flutter版本: `flutter --version`
2. 检查Java版本: `java -version`
3. 清理缓存: `flutter clean`
4. 删除 `android/.gradle` 文件夹

### 依赖下载慢？
使用国内镜像源:
```cmd
set FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
set PUB_HOSTED_URL=https://pub.flutter-io.cn
```

### 编译超时？
增加Gradle内存:
在 `gradle.properties` 中添加:
```properties
org.gradle.jvmargs=-Xmx4G -XX:MaxMetaspaceSize=512m
```

---

## 📱 安装APK到设备

### 方法1: ADB
```cmd
adb install build/app/outputs/flutter-apk/app-debug.apk
```

### 方法2: 直接安装
将APK文件复制到手机，点击安装

---

## ✨ 下一步

构建成功后:
1. 安装APK到Android设备
2. 打开应用
3. 点击设置图标配置WooCommerce连接
4. 开始使用！

---

## 📞 需要帮助？

如果仍有问题，请提供:
1. 完整的错误信息
2. Flutter版本: `flutter --version`
3. Java版本: `java -version`
