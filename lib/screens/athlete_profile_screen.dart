import 'package:flutter/material.dart';
import '../app_state.dart';
import '../models/athlete_classification.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/journey_widgets.dart';

class AthleteProfileScreen extends StatefulWidget {
  const AthleteProfileScreen({super.key});
  @override
  State<AthleteProfileScreen> createState() => _AthleteProfileScreenState();
}

class _AthleteProfileScreenState extends State<AthleteProfileScreen> {
  Set<String>? _selected;
  String? _sportClass;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selected == null) {
      final saved = AnukulScope.of(context).classification;
      _selected = saved.impairments.toSet();
      _sportClass = saved.badmintonClass;
    }
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await AnukulScope.of(context).setClassification(AthleteClassification(
          impairments: _selected!.toList(), badmintonClass: _sportClass));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Athlete profile saved on this device.')));
      Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not save your profile. Please try again.')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => JourneyPage(
        eyebrow: 'Athlete profile',
        title: 'More than a label.',
        subtitle:
            'Optional, self-reported information. Select all impairment groups that apply, or leave them blank.',
        bottom: AppButton(
            label: 'Save athlete profile', loading: _saving, onPressed: _save),
        children: [
          const SectionTitle('IPC impairment groups'),
          const SizedBox(height: 12),
          for (final entry in impairmentGroups.entries)
            Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  color: _selected!.contains(entry.key)
                      ? AppColors.sageSoft
                      : AppColors.paper,
                  child: Material(
                    type: MaterialType.transparency,
                    child: CheckboxListTile(
                      title: Text(entry.value, style: context.text.titleMedium),
                      subtitle: entry.key == 'coordination'
                          ? const Text(
                              'Includes hypertonia/spasticity, motor ataxia and dyskinesia')
                          : null,
                      value: _selected!.contains(entry.key),
                      controlAffinity: ListTileControlAffinity.leading,
                      onChanged: _saving
                          ? null
                          : (value) => setState(() {
                                if (value == true) {
                                  _selected!.add(entry.key);
                                } else {
                                  _selected!.remove(entry.key);
                                }
                              }),
                    ),
                  ),
                )),
          TextButton(
              onPressed:
                  _saving ? null : () => setState(() => _selected!.clear()),
              child: const Text(
                  'Not sure / prefer not to say — clear selections')),
          const SizedBox(height: 24),
          const SectionTitle('Known badminton class'),
          const SizedBox(height: 8),
          Text(
              'Only select a class already assigned to you. One class per sport; this is separate from the multi-select impairment groups.',
              style: context.text.bodyMedium),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            ChoiceChip(
                label: const Text('Not classified / unsure'),
                selected: _sportClass == null,
                onSelected:
                    _saving ? null : (_) => setState(() => _sportClass = null)),
            for (final entry in badmintonClasses.entries)
              ChoiceChip(
                  label: Text('${entry.key} · ${entry.value}'),
                  selected: _sportClass == entry.key,
                  onSelected: _saving
                      ? null
                      : (_) => setState(() => _sportClass = entry.key)),
          ]),
          const SizedBox(height: 24),
          const NoteCard(
              title: 'Context, not a diagnosis',
              body:
                  'These selections are saved locally. They do not establish sport eligibility or change the prepared demo, its analysis or drill. Labels alone cannot determine safe coaching; your actual movement and support needs matter.'),
          const SizedBox(height: 16),
          Text(
              'Source: IPC classification overview (7 groups), checked 20 September 2026. Older guidance may list 10 types. Classes are sport-specific, not universal disability codes.\nparalympic.org/classification',
              style: context.text.bodySmall),
        ],
      );
}
