class SessionConfig {
  final double fontSize;
  final String themeName;
  final String fontFamily;

  const SessionConfig({
    this.fontSize = 14.0,
    this.themeName = 'monokai',
    this.fontFamily = 'JetBrains Mono',
  });

  SessionConfig copyWith({
    double? fontSize,
    String? themeName,
    String? fontFamily,
  }) {
    return SessionConfig(
      fontSize: fontSize ?? this.fontSize,
      themeName: themeName ?? this.themeName,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }
}
