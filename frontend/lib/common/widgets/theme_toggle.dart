import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';

class ThemeToggle extends ConsumerWidget {
  const ThemeToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark =
        ref.read(ThemeModeNotifierProvider).themeMode == ThemeMode.dark;
    return IconButton(
      onPressed: () {
        ref.read(ThemeModeNotifierProvider.notifier).toggleTheme();
      },
      icon: isDark ? Icon(Icons.light_mode_outlined,color: isDark ? Colors.white : Colors.black,) : Icon(Icons.dark_mode_outlined,color: isDark ? Colors.white : Colors.black,),
    );
  }
}

