import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/theme_provider.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: GameApp()));
}

class GameApp extends ConsumerWidget {
  const GameApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkModeProvider);
    final color = ref.watch(themeColorProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Game Giveaway',
      theme: AppTheme.light(color),
      darkTheme: AppTheme.dark(color),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const MainScreen(),
    );
  }
}