# Zukunft

一款使用 Flutter 构建的 Android 虚拟终端模拟器。

## 功能特性

- **本地终端**: 通过原生 PTY 在 Android 设备上运行本地 Shell
- **SSH 连接**: 通过 SSH2 协议连接远程服务器
- **xterm-256color**: 支持 256 色的完整终端仿真
- **多会话**: 支持多个终端会话，可切换标签页
- **虚拟键盘**: 屏幕修饰符键（Ctrl、Alt、Esc、Tab、方向键）
- **主题**: 多种终端主题（Monokai、Dracula、Nord、Solarized Dark、Gruvbox）
- **自定义**: 可调节字体大小和主题

## 界面预览

应用采用深色主题 UI，包含：

- 用于管理多个连接的会话抽屉
- 完整 xterm 兼容性的终端视图
- 用于特殊按键输入的虚拟键盘栏

## 架构设计

```
lib/
├── backend/
│   ├── shell_backend.dart      # 抽象 Shell 接口
│   ├── local/                  # 本地 PTY 实现
│   │   ├── pty_channel.dart    # Platform Channel 封装
│   │   └── local_pty_backend.dart
│   └── ssh/                    # SSH 实现
│       ├── ssh_shell_backend.dart
│       ├── ssh_connection_config.dart
│       ├── ssh_key_manager.dart
│       └── ssh_known_hosts.dart
├── session/                    # 会话管理
│   ├── models/
│   ├── cubit/                  # 状态管理 (flutter_bloc)
│   └── repository/
├── ui/                         # 展示层
│   ├── screens/
│   └── widgets/
└── core/                       # 主题和常量
```

## 依赖项

- `xterm` - 终端仿真 widget
- `dartssh2` - 纯 Dart SSH2 客户端
- `flutter_bloc` - 状态管理
- `shared_preferences` - 设置持久化
- `google_fonts` - 等宽字体

## 构建

```bash
# 获取依赖
flutter pub get

# 构建 Debug APK
flutter build apk --debug

# 构建 Release APK
flutter build apk --release
```

## 使用说明

1. **本地终端**: 点击菜单 → "New Local Shell" 启动本地终端会话
2. **SSH**: 点击菜单 → "New SSH Connection" 添加 SSH 服务器
3. **多会话**: 使用抽屉在不同会话之间切换
4. **特殊按键**: 使用虚拟键盘栏输入 Ctrl、Alt、Esc 等
5. **设置**: 配置字体大小和终端主题

## 系统要求

- Android 7.0 (API 24) 或更高版本
- SSH 连接需要网络权限

## 许可证

MIT 许可证
