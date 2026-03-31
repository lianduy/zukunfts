# Zukunft

A virtual terminal emulator for Android, built with Flutter.

## Features

- **Local Shell**: Run a local shell on your Android device using native PTY
- **SSH Connection**: Connect to remote servers via SSH2 protocol
- **xterm-256color**: Full terminal emulation with 256-color support
- **Multiple Sessions**: Support multiple terminal sessions with tab switching
- **Virtual Keyboard**: On-screen modifier keys (Ctrl, Alt, Esc, Tab, Arrow keys)
- **Themes**: Multiple terminal themes (Monokai, Dracula, Nord, Solarized Dark, Gruvbox)
- **Customizable**: Adjustable font size and theme

## Screenshots

The app features a dark theme UI with:

- Session drawer for managing multiple connections
- Terminal view with full xterm compatibility
- Virtual keyboard bar for special key input

## Architecture

```
lib/
├── backend/
│   ├── shell_backend.dart      # Abstract shell interface
│   ├── local/                  # Local PTY implementation
│   │   ├── pty_channel.dart    # Platform channel wrapper
│   │   └── local_pty_backend.dart
│   └── ssh/                    # SSH implementation
│       ├── ssh_shell_backend.dart
│       ├── ssh_connection_config.dart
│       ├── ssh_key_manager.dart
│       └── ssh_known_hosts.dart
├── session/                    # Session management
│   ├── models/
│   ├── cubit/                  # State management (flutter_bloc)
│   └── repository/
├── ui/                         # Presentation layer
│   ├── screens/
│   └── widgets/
└── core/                       # Theme & constants
```

## Dependencies

- `xterm` - Terminal emulator widget
- `dartssh2` - Pure Dart SSH2 client
- `flutter_bloc` - State management
- `shared_preferences` - Settings persistence
- `google_fonts` - Monospace fonts

## Build

```bash
# Get dependencies
flutter pub get

# Build debug APK
flutter build apk --debug

# Build release APK
flutter build apk --release
```

## Usage

1. **Local Shell**: Tap the menu → "New Local Shell" to start a local terminal session
2. **SSH**: Tap the menu → "New SSH Connection" to add an SSH server
3. **Multiple Sessions**: Use the drawer to switch between sessions
4. **Special Keys**: Use the virtual keyboard bar for Ctrl, Alt, Esc, etc.
5. **Settings**: Configure font size and terminal themes

## Requirements

- Android 7.0 (API 24) or higher
- Internet permission for SSH connections

## License

MIT License
