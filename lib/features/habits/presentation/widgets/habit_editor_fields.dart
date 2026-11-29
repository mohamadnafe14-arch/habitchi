import 'package:habitchi/features/habits/data/habit_input.dart';
import 'package:habitchi/features/habits/data/habit_options.dart';
import 'package:habitchi/features/habits/presentation/habit_editor_cubit.dart';
import 'package:habitchi/features/habits/presentation/widgets/habit_weekday_picker.dart';
import 'package:material_ui/material_ui.dart';

/// Form fields for creating or editing a habit.
class HabitEditorFields extends StatelessWidget {
  const HabitEditorFields({
    super.key,
    required this.input,
    required this.cubit,
    this.enabled = true,
  });

  final HabitInput input;
  final HabitEditorCubit cubit;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final category =
        input.categoryKey.toHabitCategory() ?? HabitCategory.health;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        TextFormField(
          initialValue: input.name,
          enabled: enabled,
          decoration: const InputDecoration(labelText: 'Name'),
          onChanged: cubit.setName,
        ),
        const SizedBox(height: 16),
        TextFormField(
          initialValue: input.description,
          enabled: enabled,
          decoration: const InputDecoration(labelText: 'Description'),
          maxLines: 3,
          onChanged: cubit.setDescription,
        ),
        const SizedBox(height: 16),
        _dropdown<String>(
          enabled: enabled,
          label: 'Icon',
          value: input.iconKey,
          values: [...HabitIconKeys.all]..sort(),
          onChanged: cubit.setIcon,
        ),
        const SizedBox(height: 16),
        _dropdown<String>(
          enabled: enabled,
          label: 'Color',
          value: input.colorKey,
          values: [...HabitColorKeys.all]..sort(),
          onChanged: cubit.setColor,
        ),
        const SizedBox(height: 16),
        _dropdown<HabitCategory>(
          enabled: enabled,
          label: 'Category',
          value: category,
          values: HabitCategory.values,
          labelOf: (item) => item.label,
          onChanged: (item) => cubit.setCategory(item.key),
        ),
        const SizedBox(height: 20),
        const Text('Repeat on'),
        const SizedBox(height: 8),
        HabitWeekdayPicker(
          enabled: enabled,
          selected: input.weekdays,
          onToggle: cubit.toggleWeekday,
        ),
      ],
    );
  }

  Widget _dropdown<T>({
    required bool enabled,
    required String label,
    required T value,
    required List<T> values,
    String Function(T)? labelOf,
    required void Function(T) onChanged,
  }) {
    final describe = labelOf ?? (item) => '$item';
    return DropdownButtonFormField<T>(
      initialValue: value,
      disabledHint: Text(describe(value)),
      enabled: enabled,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final item in values)
          DropdownMenuItem<T>(value: item, child: Text(describe(item))),
      ],
      onChanged: (item) {
        if (item != null) onChanged(item);
      },
    );
  }
}
