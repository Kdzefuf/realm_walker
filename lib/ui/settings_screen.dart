import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/theme.dart';
import '../data/step_source.dart';
import '../state/providers.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _height;

  @override
  void initState() {
    super.initState();
    final h = ref.read(profileProvider).heightCm;
    _height =
        TextEditingController(text: h == null ? '' : h.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final profile = ref.watch(profileProvider);
    final access = ref.watch(stepAccessProvider);
    final source = ref.watch(stepSourceProvider);

    final accessText = switch (access) {
      StepAccess.granted => s.accessGranted,
      StepAccess.denied => s.accessDenied,
      StepAccess.unavailable => s.accessUnavailable,
      null => '—',
    };

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(s.settingsTitle, style: serif(32, weight: FontWeight.w700)),
          const SizedBox(height: 24),
          Text('${s.dailyGoal}: ${formatInt(profile.dailyGoal, s.lang)}',
              style: serif(20)),
          Slider(
            value: profile.dailyGoal.toDouble(),
            min: 2000,
            max: 20000,
            divisions: 18,
            onChanged: (v) =>
                ref.read(profileProvider.notifier).setDailyGoal(v.round()),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _height,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: s.height),
            onChanged: (v) => ref
                .read(profileProvider.notifier)
                .setHeight(double.tryParse(v.replaceAll(',', '.'))),
          ),
          const SizedBox(height: 24),
          Text(s.stepSource, style: serif(20)),
          const SizedBox(height: 4),
          Text(accessText,
              style: const TextStyle(color: RwColors.dim, fontSize: 16)),
          TextButton(
            onPressed: () async {
              final r = await source.requestAccess();
              ref.read(stepAccessProvider.notifier).set(r);
              await ref.read(journeyProvider.notifier).refresh();
            },
            child: Text(s.allowAccess),
          ),
          if (source is FakeStepSource) ...[
            const Divider(height: 40, color: RwColors.fog),
            Text(s.debugTitle, style: serif(20)),
            const SizedBox(height: 4),
            Text(s.debugBody,
                style: const TextStyle(color: RwColors.dim, fontSize: 15)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: [
                for (final n in const [1000, 10000, 100000])
                  OutlinedButton(
                    onPressed: () async {
                      source.addSteps(n);
                      await ref.read(journeyProvider.notifier).refresh();
                    },
                    child: Text('+${formatInt(n, s.lang)}'),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
