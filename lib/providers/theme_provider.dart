import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class IsDarkModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void setDarkMode(bool enabled) => state = enabled;
}

final isDarkModeProvider = NotifierProvider<IsDarkModeNotifier, bool>(
  IsDarkModeNotifier.new,
);

class ThemeColorNotifier extends Notifier<Color> {
  @override
  Color build() => Colors.deepPurple;

  void setThemeColor(Color color) => state = color;
}

final themeColorProvider = NotifierProvider<ThemeColorNotifier, Color>(
  ThemeColorNotifier.new,
);
