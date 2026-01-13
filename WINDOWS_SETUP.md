# Windows 平台快速设置指南

本文档介绍如何在 Windows 平台上运行 WooCommerce 管理器应用。

## 前置条件

### 1. 安装 Visual Studio 2022

#### 下载
访问：https://visualstudio.microsoft.com/downloads/
下载 "Visual Studio Community 2022"（免费）

#### 安装配置
运行安装程序后，**必须**选择以下工作负载：

✅ **使用 C++ 的桌面开发** (Desktop development with C++)

#### 确认包含的组件
在右侧的"安装详细信息"中，确保包含：

- ✅ MSVC v143 - VS 2022 C++ x64/x86 生成工具
- ✅ Windows 10 SDK（或 Windows 11 SDK）
- ✅ C++ CMake 工具
- ✅ 用于 Windows 的 C++ ATL（通常默认包含）

#### 安装时间
根据网络速度，安装时间约为 30 分钟 - 2 小时。

### 2. 验证 Visual Studio 安装

安装完成后，运行：

```powershell
flutter doctor
```

你应该看到：

```
[√] Flutter (Channel stable, 3.x.x, on Microsoft Windows [version ...])
[√] Windows Version (Windows 10 or higher)
[√] Visual Studio - develop Windows apps
    √ Visual Studio 2022 (version 17.x)
    √ Windows 10 SDK
    √ C++ build tools
```

如果看到 `[X] Visual Studio - develop Windows apps`，说明 Visual Studio 未正确安装或缺少必要组件。

## 启用 Windows 桌面支持

### 1. 启用 Windows 桌面平台

```powershell
flutter config --enable-windows-desktop
```

### 2. 验证可用设备

```powershell
flutter devices
```

应该看到：

```
Found 4 connected devices:

  Windows (desktop)      • windows       • windows-x64    • Microsoft Windows [version ...]
  Chrome (web)           • chrome        • web-javascript • Google Chrome ...
  Edge (web)             • edge          • web-javascript • Microsoft Edge ...
```

## 构建和运行应用

### 方式 1：使用构建脚本（推荐）

```powershell
cd C:\Users\mat.DESKTOP-2DGHODD\Desktop\codeboddy\woo_manager_app
.\build_windows.bat
```

脚本会提示：
1. 运行调试版本
2. 运行发布版本
3. 构建可执行文件

### 方式 2：使用 Flutter 命令

#### 运行调试版本
```powershell
cd C:\Users\mat.DESKTOP-2DGHODD\Desktop\codeboddy\woo_manager_app
flutter run -d windows
```

#### 运行发布版本
```powershell
flutter run -d windows --release
```

#### 构建发布版可执行文件
```powershell
flutter build windows --release
```

构建完成后，可执行文件位置：
```
build\windows\x64\runner\Release\woo_manager_app.exe
```

## Windows 平台特性

### 1. 窗口管理
- 应用启动时会显示一个可调整大小的窗口
- 支持最大化、最小化、关闭按钮
- 可以通过拖拽边缘调整窗口大小
- 支持多显示器

### 2. 扫码枪支持
✅ **完全支持 USB/蓝牙扫码枪**

- 无需额外配置
- 在商品页面和扫码页面自动监听扫码枪输入
- 不需要将光标聚焦到特定输入框
- 自动识别扫码枪和手动输入

### 3. 摄像头扫码
- 首次使用摄像头时会自动请求权限
- 支持大多数 USB 摄像头
- 推荐使用外接摄像头进行扫码

### 4. 文件系统
- 应用数据存储在：
  - `%APPDATA%\com.woo_manager.woo_manager_app\`
- 缓存数据存储在：
  - `%LOCALAPPDATA%\com.woo_manager.woo_manager_app\`

### 5. 网络请求
- 支持所有 HTTP/HTTPS 协议
- 自动检测网络状态
- 支持代理设置（使用系统代理）

## 常见问题

### 问题 1: "Unable to find suitable Visual Studio toolchain"

**原因**：未安装 Visual Studio 或未安装必要的工作负载

**解决方案**：
1. 确认已安装 Visual Studio 2022
2. 运行 Visual Studio Installer
3. 点击"修改"
4. 确保选择了"使用 C++ 的桌面开发"工作负载
5. 重新运行 `flutter doctor`

### 问题 2: 编译错误 Cxxxx

**原因**：Visual Studio 组件不完整

**解决方案**：
1. 运行 Visual Studio Installer
2. 点击"修改"
3. 确保安装了：
   - MSVC v143 - VS 2022 C++ x64/x86 生成工具
   - Windows 10 SDK 或 Windows 11 SDK
   - C++ CMake 工具
4. 点击"修改"完成安装

### 问题 3: `flutter devices` 看不到 Windows 设备

**原因**：Windows 桌面支持未启用

**解决方案**：
```powershell
flutter config --enable-windows-desktop
flutter devices
```

### 问题 4: 应用启动后立即崩溃

**可能原因**：
1. Visual Studio 组件不完整
2. Windows SDK 未安装
3. 应用数据损坏

**解决方案**：
```powershell
# 清理应用数据
Remove-Item -Path "$env:LOCALAPPDATA\com.woo_manager.woo_manager_app" -Recurse -Force

# 重新构建
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run -d windows
```

### 问题 5: 摄像头无法使用

**可能原因**：
1. 未授予摄像头权限
2. 摄像头被其他应用占用
3. 摄像头驱动问题

**解决方案**：
1. 确保摄像头未被其他应用使用
2. 检查 Windows 设置 -> 隐私 -> 摄像头权限
3. 更新摄像头驱动程序

### 问题 6: 扫码枪无法识别

**可能原因**：
1. 扫码枪未正确连接
2. 扫码枪配置不是键盘模拟模式
3. 扫码枪未发送回车键

**解决方案**：
1. 确认扫码枪设置为键盘模拟模式（参考 SCAN_GUN_GUIDE.md）
2. 测试扫码枪在记事本中是否能正常输入
3. 确保扫码枪配置了回车键作为结束符

## 性能优化

### 1. 减少启动时间

发布版本启动更快：
```powershell
flutter run -d windows --release
```

### 2. 减小应用体积

可以启用代码压缩和混淆（需额外配置）

### 3. 优化构建速度

```powershell
# 使用增量编译
flutter build windows --release --obfuscate
```

## 分发应用

### 1. 打包可执行文件

```powershell
flutter build windows --release
```

输出位置：
```
build\windows\x64\runner\Release\woo_manager_app.exe
```

### 2. 创建安装包

可以使用以下工具创建安装包：
- Inno Setup（免费）
- NSIS（免费）
- WiX Toolset（免费）

### 3. 分发给其他用户

将整个 `build\windows\x64\runner\Release\` 目录打包：
- 包含 `woo_manager_app.exe` 和所有依赖文件
- 用户可以直接运行 `woo_manager_app.exe`

### 4. 创建便携版

将整个发布文件夹打包为 ZIP 文件：
- 无需安装，解压即用
- 适合临时使用或企业内部分发

## 开发调试

### 1. 热重载

```powershell
flutter run -d windows
```

修改代码后按 `r` 键热重载，按 `R` 键热重启。

### 2. 调试日志

```powershell
flutter run -d windows -v
```

### 3. 性能分析

```powershell
flutter run -d windows --profile
```

然后使用 Flutter DevTools 进行性能分析。

## 下一步

1. ✅ 安装 Visual Studio
2. ✅ 验证安装 (`flutter doctor`)
3. ✅ 启用 Windows 桌面支持
4. ✅ 运行应用
5. ✅ 测试所有功能（商品管理、扫码、扫码枪等）
6. ✅ 构建发布版本
7. ✅ 分发应用

## 技术支持

如果遇到问题：
1. 运行 `flutter doctor -v` 查看详细诊断
2. 查看构建日志中的错误信息
3. 参考 Flutter 官方文档：https://flutter.dev/desktop
4. 检查 Visual Studio 组件是否完整

## 相关文档

- [README.md](README.md) - 项目总体说明
- [SCAN_GUN_GUIDE.md](SCAN_GUN_GUIDE.md) - 扫码枪使用指南
- [BUILD_GUIDE.md](BUILD_GUIDE.md) - 构建指南
