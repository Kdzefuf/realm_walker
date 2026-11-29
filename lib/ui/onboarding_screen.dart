import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme.dart';
import '../data/step_source.dart';
import '../state/providers.dart';
import 'catalog_screen.dart';

/// Три шага: идея, рост и доступ к шагам, выбор первого маршрута.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  final _height = TextEditingController();

  @override
  void dispose() {
    _height.dispose();
    super.dispose();
  }

  Future<void> _requestAccess() async {
    final cm = double.tryParse(_height.text.replaceAll(',', '.'));
    await ref.read(profileProvider.notifier).setHeight(cm);
    final result = await ref.read(stepSourceProvider).requestAccess();
    ref.read(stepAccessProvider.notifier).set(result);
    if (mounted) setState(() => _step = 2);
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final access = ref.watch(stepAccessProvider);

    final Widget body = switch (_step) {
      0 => _Page(
          title: s.introTitle,
          body: s.introBody,
          action: FilledButton(
              onPressed: () => setState(() => _step = 1), child: Text(s.next)),
        ),
      1 => _Page(
          title: s.heightTitle,
          body: '${s.heightWhy}\n\n${s.stepsAccessBody}',
          extra: TextField(
            controller: _height,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: s.heightHint),
          ),
          action: FilledButton(
              onPressed: _requestAccess, child: Text(s.allowAccess)),
          secondary: TextButton(
            onPressed: () => setState(() => _step = 2),
            child: Text(s.skip),
          ),
        ),
      _ => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Text(s.chooseRoute,
                  style: serif(30, weight: FontWeight.w700)),
            ),
            if (access == StepAccess.denied || access == StepAccess.unavailable)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
                child: Text(
                  access == StepAccess.denied
                      ? s.accessDenied
                      : s.accessUnavailable,
                  style: const TextStyle(color: RwColors.lantern),
                ),
              ),
            Expanded(
              child: CatalogScreen(
                onRouteSelected: () =>
                    ref.read(profileProvider.notifier).completeOnboarding(),
              ),
            ),
          ],
        ),
    };

    return Scaffold(body: SafeArea(child: body));
  }
}

class _Page extends StatelessWidget {
  const _Page({
    required this.title,
    required this.body,
    required this.action,
    this.extra,
    this.secondary,
  });

  final String title;
  final String body;
  final Widget action;
  final Widget? extra;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Text(title, style: serif(40, weight: FontWeight.w700)),
            const SizedBox(height: 16),
            Text(body,
                style:
                    serif(20, weight: FontWeight.w400).copyWith(height: 1.4)),
            if (extra != null) ...[const SizedBox(height: 20), extra!],
            const Spacer(),
            Row(
              children: [
                action,
                const SizedBox(width: 8),
                if (secondary != null) secondary!,
              ],
            ),
          ],
        ),
      );
}
