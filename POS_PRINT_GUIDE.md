# POS 打印功能使用说明

## 功能特性

### ✅ 已实现功能

1. **80mm 热敏小票打印数据生成**
   - 完整的小票格式（店铺名称、订单信息、商品明细、金额汇总）
   - 包含：SKU、数量、单价、小计等所有必需字段
   - 生成标准 ESC/POS 打印命令

2. **本地订单存储**
   - 订单保存在本地 Hive 数据库
   - **不上传到 WooCommerce**（synced: false）
   - 支持按商店、日期范围查询

3. **购物车缓存保护**
   - 应用启动时自动恢复购物车
   - 购物车变更时自动保存
   - 防止闪退或意外关闭导致数据丢失

4. **平台兼容性**
   - **Windows/Mac/Web**: 完整支持（订单保存、缓存保护）
   - **移动平台**: 提供打印数据生成功能（需集成实际蓝牙库）

## 小票格式示例 (80mm)

```
            POS 收银
────────────────────────────────
订单号: A1B2C3D4
时间: 2026-02-28 12:34:56
────────────────────────────────
商品名称      SKU    数量  单价   小计
────────────────────────────────
测试商品       SKU001   2   €45.00  €90.00
────────────────────────────────
商品数量                      2 件
小计                         €90.00
税费                          €9.00
═══════════════════════════════
合计                          €99.00
═══════════════════════════════
支付方式                    现金

感谢您的惠顾！
收银单，请保存
```

## 使用方法

### 1. 所有平台通用功能

1. **正常收银流程**
   - 通过搜索或扫码添加商品到购物车
   - 确认商品和数量
   - 点击「立即结账」
   - 在确认对话框中查看金额
   - 点击「确认支付」

2. **订单自动处理**
   - ✅ 创建本地订单记录
   - ✅ 保存订单到数据库
   - ✅ 清空购物车缓存
   - ✅ 显示订单号和成功提示

### 2. 移动平台（Android/iOS）打印功能

如需实现实际的蓝牙打印，可以集成以下蓝牙库：

**推荐蓝牙库:**
- `flutter_bluetooth_serial` - 仅支持 Android
- `flutter_blue_plus` - 支持 Android/iOS

**集成步骤:**
1. 在 `pubspec.yaml` 中添加蓝牙库依赖
2. 在 `print_service.dart` 中实现实际的蓝牙连接和数据传输
3. 配置平台权限（AndroidManifest.xml / Info.plist）

### 3. Windows/Mac 平台

- 打印功能：仅生成打印数据（不实际发送）
- 订单功能：完整支持（保存、查询）
- 购物车：完整支持（缓存保护）

## 技术说明

### 数据模型

**PosOrder** - 订单对象
```dart
- id: String              // 订单号（时间戳）
- createdAt: DateTime       // 创建时间
- total: String           // 总金额
- subtotal: String        // 小计
- tax: String            // 税费
- items: List<PosOrderItem> // 商品列表
- paymentMethod: String    // 支付方式
- synced: false          // 不上传 WooCommerce
- storeId: String        // 商店ID
```

**PosOrderItem** - 订单商品项
```dart
- name: String      // 商品名称
- sku: String       // SKU编码
- quantity: int     // 数量
- price: String     // 单价
- total: String     // 小计
```

### 存储服务

新增方法：
```dart
// 订单管理
savePosOrder(PosOrder order)
getAllPosOrders()
getPosOrdersForStore(String storeId)
getPosOrdersByDateRange(DateTime start, DateTime end, {String? storeId})
deletePosOrder(String id)

// 购物车缓存
saveCartState(String storeId, Map<String, dynamic> cartData)
getCartState(String storeId)
clearCartState(String storeId)
```

### 打印服务

```dart
// 打印机管理
init() - 初始化服务
getPrinters() - 获取可用打印机（平台相关）
connect(device) - 连接打印机（平台相关）
disconnect() - 断开连接

// 打印功能
printReceipt(order, {storeName}) - 打印小票（返回打印数据）
testPrint({storeName}) - 测试打印
```

**打印数据生成:**
- 使用 `esc_pos_utils_plus` 生成标准 ESC/POS 命令
- 支持 80mm 热敏打印机格式
- 包含完整的店铺、订单、商品、金额信息

## 注意事项

### ⚠️ 重要提示

1. **订单不上传**: 所有 POS 订单只保存在本地，不会同步到 WooCommerce
2. **打印数据**: 所有平台都可以生成打印数据，但实际蓝牙传输需要移动平台
3. **平台限制**: 
   - Windows/Mac: 无蓝牙打印支持，但订单/缓存功能完整
   - Android/iOS: 需要集成蓝牙库才能实际打印

### 🔧 集成蓝牙打印（可选）

如需在移动平台实现实际蓝牙打印：

**1. 添加依赖:**
```yaml
dependencies:
  flutter_bluetooth_serial: ^0.4.0  # Android
  # 或
  flutter_blue_plus: ^1.31.0      # Android/iOS
```

**2. 更新 print_service.dart:**
```dart
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';

// 实现 connect 方法
Future<bool> connect(dynamic device) async {
  _connection = await BluetoothConnection.toAddress(device.address);
  _isConnected = _connection?.isConnected ?? false;
  return _isConnected;
}

// 实现 printReceipt 方法
Future<bool> printReceipt(PosOrder order, {String? storeName}) async {
  final bytes = await _generateReceipt(order, storeName: storeName);
  _connection!.output.add(Uint8List.fromList(bytes));
  await _connection!.output.allSent;
  return true;
}
```

**3. 配置权限:**

Android (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.BLUETOOTH" />
<uses-permission android:name="android.permission.BLUETOOTH_ADMIN" />
<uses-permission android:name="android.permission.BLUETOOTH_SCAN" />
<uses-permission android:name="android.permission.BLUETOOTH_CONNECT" />
```

iOS (`ios/Runner/Info.plist`):
```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>需要蓝牙权限连接打印机</string>
```

## 故障排查

### 问题：结账后没有打印
- 确认打印机已连接
- 检查打印服务日志
- 移动平台需要集成蓝牙库

### 问题：订单没有保存
- 检查 Hive 数据库是否正常初始化
- 查看控制台错误日志

### 问题：购物车数据丢失
- 检查 SharedPreferences 权限
- 查看 `_saveCartToCache` 是否被调用

## 文件清单

新增文件：
- `lib/models/pos_order.dart` - 本地订单模型
- `lib/models/pos_order.g.dart` - Hive 适配器（自动生成）
- `lib/services/print_service.dart` - 打印服务

修改文件：
- `pubspec.yaml` - 添加打印依赖
- `lib/services/storage_service.dart` - 扩展存储服务
- `lib/screens/pos_screen.dart` - POS 界面和结账流程

## 依赖包

```yaml
dependencies:
  esc_pos_utils_plus: ^2.0.1  # ESC/POS 打印命令生成
```

**蓝牙库（可选，移动平台）：**
```yaml
  flutter_bluetooth_serial: ^0.4.0  # Android 蓝牙
  flutter_blue_plus: ^1.31.0       # Android/iOS 蓝牙
```

## 构建状态

✅ Flutter 代码编译通过
✅ 代码生成完成
✅ Windows 构建成功
✅ 无 linter 错误
✅ 跨平台兼容（订单和缓存功能全平台可用）
