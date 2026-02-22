# 多商店管理系统 - 实现说明

## ✅ 已实现的功能

### 1. 多商店管理系统
- 可以添加多个 WooCommerce API 商店配置
- 每个商店有独立的名称、URL、Consumer Key 和 Consumer Secret
- 支持查看、编辑、删除商店

### 2. 商店数据隔离
- 每个商店有独立的产品缓存（使用独立的 Hive Box）
- 商店之间数据完全隔离，互不干扰
- 支持查看每个商店的产品数量

### 3. 零延迟切换
- 切换商店时直接使用本地缓存，不重新加载
- 提供流畅的用户体验
- 切换后自动检查连接状态

### 4. 自动迁移
- 旧的 Config 自动迁移到新的 StoreConfig
- 首次启动时自动检测并迁移
- 无需手动操作，完全向后兼容

## 📁 新增文件

### 模型
- `lib/models/store_config.dart` - 商店配置模型

### 屏幕
- `lib/screens/store_selector_dialog.dart` - 商店选择器对话框
- `lib/screens/store_list_screen.dart` - 商店列表管理界面
- `lib/screens/add_store_screen.dart` - 添加商店界面
- `lib/screens/edit_store_screen.dart` - 编辑商店界面

## 🔧 修改文件

### 核心服务
- `lib/services/storage_service.dart`
  - 新增商店管理功能（添加、获取、更新、删除商店）
  - 新增当前商店管理（获取和设置当前商店ID）
  - 新增商店隔离的产品缓存（每个商店独立的产品Box）
  - 实现旧Config到StoreConfig的自动迁移
  - 保留旧的Config接口以确保向后兼容

### 状态管理
- `lib/providers/app_provider.dart`
  - 新增商店列表管理（_stores）
  - 新增当前商店管理（_currentStore）
  - 新增商店切换功能（switchStore）
  - 新增商店增删改功能
  - 支持零延迟切换（直接加载缓存数据）
  - 更新产品缓存以支持商店隔离

### 主界面
- `lib/main.dart`
  - AppBar 新增商店选择器按钮
  - 点击可快速切换商店
  - 显示当前商店名称

### 设置界面
- `lib/screens/settings_screen.dart`
  - 新增商店管理入口
  - 显示当前商店信息
  - 显示商店数量

### 国际化
- `lib/utils/app_localizations.dart`
  - 新增多商店管理相关的翻译（中英法三语）

## 🎯 使用方式

### 添加商店
1. 进入"设置"页面
2. 点击"管理商店"
3. 点击"添加商店"按钮
4. 填写商店信息（名称、URL、Consumer Key、Consumer Secret）
5. 保存即可

### 切换商店
1. 方式一：点击顶部 AppBar 的商店选择器按钮
2. 方式二：进入"设置" → "管理商店" → 点击商店卡片上的"切换"按钮

### 管理商店
1. 进入"设置" → "管理商店"
2. 查看所有商店列表
3. 点击"编辑"按钮修改商店信息
4. 点击"删除"按钮删除商店（不能删除当前使用的商店）

## 🔄 数据隔离机制

### Hive Box 结构
```
stores              # 商店配置
products_<storeId>  # 每个商店的产品缓存
config              # 旧的配置（已弃用）
products            # 旧的产品缓存（已弃用）
scan_records        # 扫描记录
```

### 商店切换流程
1. 用户选择商店
2. 更新 SharedPreferences 中的 `current_store_id`
3. 打开对应商店的产品 Box (`products_<storeId>`)
4. 立即加载缓存的产品数据
5. 设置新的 API 连接
6. 检查连接状态
7. 通知 UI 更新

## 🌍 多语言支持

支持中文、英文、法文三种语言，所有新界面都有完整的翻译。

## 🚀 性能优化

- 使用 IndexedStack 保持页面状态
- 零延迟切换商店（直接使用缓存）
- 商店列表按最后使用时间排序
- 产品数量显示帮助用户快速了解每个商店的数据量

## 📝 注意事项

1. **向后兼容**：首次启动时，旧的 Config 会自动迁移到新的 StoreConfig
2. **数据安全**：删除商店时会同时删除该商店的产品缓存
3. **限制**：不能删除当前使用的商店
4. **迁移**：迁移成功后旧的 Config 会被删除，避免数据冗余

## 🔄 下一步优化建议

1. 可以添加商店图标/Logo 支持
2. 可以添加商店描述或备注功能
3. 可以添加商店数据的导出/导入功能
4. 可以添加商店使用统计（访问次数、最后同步时间等）
