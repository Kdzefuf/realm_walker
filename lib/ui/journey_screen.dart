import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/format.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/step_source.dart';
import '../state/providers.dart';
import 'milestone_sheet.dart';
import 'route_map_painter.dart';

class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key});

  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen>
    with WidgetsBindingObserver {
  static const _panelHeight = 264.0;
  bool _showingStories = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final j = ref.read(journeyProvider).value;
      if (j != null) _showNewStories(j);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Шаги подтягиваются, когда пользователь возвращается в приложение.
    if (state == AppLifecycleState.resumed) {
      ref.read(journeyProvider.notifier).refresh();
    }
  }

  Future<void> _showNewStories(JourneyState j) async {
    if (_showingStories) return;
    final store = ref.read(progressStoreProvider);
    var seen = store.seenMilestones(j.route.id);
    if (seen >= j.progress.reachedCount) return;
    _showingStories = true;
    final strings = ref.read(stringsProvider);
    while (mounted && seen < j.progress.reachedCount) {
      final m = j.progress.reached[seen];
      final isFinal = m.atMeters >= j.route.lengthMeters;
      if (!mounted) break;
      // ignore: use_build_context_synchronously
      await showMilestoneSheet(context,
          milestone: m, strings: strings, isFinal: isFinal);
      seen++;
      await store.setSeenMilestones(j.route.id, seen);
    }
    _showingStories = false;
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(stringsProvider);
    final journey = ref.watch(journeyProvider);
    ref.listen<AsyncValue<JourneyState?>>(journeyProvider, (_, next) {
      final j = next.value;
      if (j != null) _showNewStories(j);
    });

    return journey.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _Message(
        text: s.loadError,
        actionLabel: s.retry,
        onAction: () => ref.read(journeyProvider.notifier).refresh(),
      ),
      data: (j) {
        if (j == null) return _Message(text: s.noRoute);
        return _JourneyView(state: j, panelHeight: _panelHeight);
      },
    );
  }
}

class _JourneyView extends ConsumerWidget {
  const _JourneyView({required this.state, required this.panelHeight});

  final JourneyState state;
  final double panelHeight;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final profile = ref.watch(profileProvider);
    final access = ref.watch(stepAccessProvider);
    final p = state.progress;
    final route = state.route;
    final bottomInset = panelHeight + MediaQuery.of(context).padding.bottom;

    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: RouteMapPainter(
              route: route,
              progress: p,
              language: s.lang,
              bottomInset: bottomInset,
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(route.title.resolve(s.lang),
                      style: serif(28, weight: FontWeight.w700)),
                ),
                IconButton(
                  tooltip: s.refresh,
                  onPressed: () => ref.read(journeyProvider.notifier).refresh(),
                  icon: const Icon(Icons.refresh, color: RwColors.dim),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _Panel(
            s: s,
            state: state,
            dailyGoal: profile.dailyGoal,
            access: access,
            onAllow: () async {
              final result = await ref.read(stepSourceProvider).requestAccess();
              ref.read(stepAccessProvider.notifier).set(result);
              await ref.read(journeyProvider.notifier).refresh();
            },
            height: bottomInset,
          ),
        ),
      ],
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.s,
    required this.state,
    required this.dailyGoal,
    required this.access,
    required this.onAllow,
    required this.height,
  });

  final Strings s;
  final JourneyState state;
  final int dailyGoal;
  final StepAccess? access;
  final VoidCallback onAllow;
  final double height;

  @override
  Widget build(BuildContext context) {
    final p = state.progress;
    final route = state.route;
    final needsAccess =
        access == StepAccess.denied || access == StepAccess.unavailable;
    final goalFraction =
        dailyGoal == 0 ? 0.0 : (state.stepsToday / dailyGoal).clamp(0.0, 1.0);

    return Container(
      height: height,
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 0),
      decoration: const BoxDecoration(
        color: RwColors.water,
        border: Border(top: BorderSide(color: RwColors.fog)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(formatInt(state.stepsToday, s.lang),
                    style: serif(46, weight: FontWeight.w700)),
                const SizedBox(width: 10),
                Text(s.stepsToday,
                    style: const TextStyle(color: RwColors.dim, fontSize: 16)),
                const Spacer(),
                Text(s.dailyGoalOf(dailyGoal),
                    style: const TextStyle(color: RwColors.dim, fontSize: 14)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: goalFraction,
                minHeight: 4,
                backgroundColor: RwColors.fog,
                color: RwColors.moss,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              p.completed || p.next == null
                  ? s.routeDone
                  : s.toNext(p.next!.title.resolve(s.lang), p.metersToNext,
                      p.stepsToNext),
              style: serif(19, weight: FontWeight.w500),
            ),
            const SizedBox(height: 4),
            Text(
              s.walkedOf(p.worldMeters, route.lengthMeters),
              style: const TextStyle(color: RwColors.dim, fontSize: 15),
            ),
            if (route.worldScale != 1)
              Text(s.compression(route.worldScale),
                  style: const TextStyle(color: RwColors.dim, fontSize: 13)),
            if (state.fromCache)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(s.offlineNote,
                    style:
                        const TextStyle(color: RwColors.lantern, fontSize: 13)),
              ),
            if (needsAccess)
              Align(
                alignment: Alignment.centerLeft,
                child:
                    TextButton(onPressed: onAllow, child: Text(s.allowAccess)),
              ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(text, textAlign: TextAlign.center, style: serif(22)),
              if (actionLabel != null) ...[
                const SizedBox(height: 16),
                FilledButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      );
}
