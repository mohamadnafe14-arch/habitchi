import 'package:habitchi/app/theme/app_palette.dart';
import 'package:habitchi/features/habits/data/habit_options.dart';
import 'package:material_ui/material_ui.dart';

/// Maps stable habit option keys to visual values.
abstract final class HabitVisual {
  static IconData icon(String key) {
    return switch (key) {
      HabitIconKeys.bolt => Icons.bolt,
      HabitIconKeys.book => Icons.menu_book,
      HabitIconKeys.heart => Icons.favorite_border,
      HabitIconKeys.leaf => Icons.eco,
      HabitIconKeys.sparkle => Icons.auto_awesome,
      HabitIconKeys.water => Icons.water_drop_outlined,
      _ => Icons.check_circle_outline,
    };
  }

  static Color color(String key) {
    return switch (key) {
      HabitColorKeys.purple => AppPalette.primary,
      HabitColorKeys.green => AppPalette.neonGreen,
      HabitColorKeys.blue => const Color(0xFF42A5F5),
      HabitColorKeys.orange => const Color(0xFFFFA726),
      HabitColorKeys.pink => const Color(0xFFF06292),
      _ => AppPalette.primary,
    };
  }
}
