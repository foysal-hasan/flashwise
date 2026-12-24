import 'package:flashwise/core/core.dart';

import '../cubits/prefs_cubit.dart';
import '../widgets/style.dart';

/// Core settings page with the study preferences on top.
class StudySettingsPage extends StatelessWidget {
  const StudySettingsPage({super.key});

  @override
  Widget build(BuildContext context) => SettingsPage(
    appName: 'FlashWise',
    sections: const [_LimitsSection(), _ReviewSection()],
    privacy: const [
      'Your decks are private. Copying a library deck does not notify anyone.',
      'Answers are used only to plan your next reviews and your stats.',
      'Import and export use the clipboard. Nothing is uploaded elsewhere.',
      'Deleting your account removes every deck, card and answer.',
    ],
  );
}

class _LimitsSection extends StatelessWidget {
  const _LimitsSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    final state = prefs.state;
    return SettingsSection(
      title: 'Daily study',
      children: [
        _Choices(
          title: 'Goal, answers per day',
          values: const [10, 20, 40, 80],
          selected: state.dailyGoal,
          onSelected: (v) => prefs.change(dailyGoal: v),
        ),
        _Choices(
          title: 'New cards per deck',
          values: const [0, 3, 5, 10, 20],
          selected: state.limits.newPerDay,
          onSelected: (v) => prefs.change(newPerDay: v),
        ),
        _Choices(
          title: 'Reviews per deck, at most',
          values: const [20, 50, 100, 200],
          selected: state.limits.reviewsPerDay,
          onSelected: (v) => prefs.change(reviewsPerDay: v),
        ),
      ],
    );
  }
}

class _ReviewSection extends StatelessWidget {
  const _ReviewSection();

  @override
  Widget build(BuildContext context) {
    final prefs = context.watch<PrefsCubit>();
    return SettingsSection(
      title: 'Reviews',
      children: [
        SwitchListTile(
          title: const Text('Show intervals'),
          subtitle: const Text('Next review under each answer button'),
          value: prefs.state.showIntervals,
          onChanged: (v) => prefs.change(showIntervals: v),
        ),
        _Choices(
          title: 'Longest interval',
          values: const [30, 90, 180, 365],
          selected: prefs.state.maxInterval,
          labelOf: spanLabel,
          onSelected: (v) => prefs.change(maxInterval: v),
        ),
      ],
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({
    required this.title,
    required this.values,
    required this.selected,
    required this.onSelected,
    this.labelOf,
  });

  final String title;
  final List<int> values;
  final int selected;
  final ValueChanged<int> onSelected;
  final String Function(int value)? labelOf;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(16, 14, 0, 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 10,
      children: [
        Text(title, style: context.text.bodyLarge),
        ChoiceChips<int>(
          values: values,
          selected: selected,
          labelOf: labelOf,
          onSelected: onSelected,
        ),
      ],
    ),
  );
}
