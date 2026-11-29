import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'state/providers.dart';
import 'ui/home_shell.dart';
import 'ui/onboarding_screen.dart';

class RealmWalkerApp extends ConsumerWidget {
  const RealmWalkerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onboarded = ref.watch(profileProvider.select((p) => p.onboarded));
    return MaterialApp(
      title: 'Realm Walker',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: onboarded ? const HomeShell() : const OnboardingScreen(),
    );
  }
}
