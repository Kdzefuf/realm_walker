import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../domain/models.dart';
import '../state/providers.dart';

class CatalogScreen extends ConsumerWidget {
  const CatalogScreen({super.key, this.onRouteSelected});

  /// Вызывается после смены маршрута (например, чтобы вернуться на вкладку «Путь»).
  final VoidCallback? onRouteSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(stringsProvider);
    final routes = ref.watch(routesProvider);
    final activeId = ref.watch(profileProvider.select((p) => p.activeRouteId));

    return SafeArea(
      child: routes.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(s.loadError)),
        data: (list) => ListView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
          children: [
            Text(s.worldsTitle, style: serif(32, weight: FontWeight.w700)),
            const SizedBox(height: 20),
            for (final r in list)
              _RouteTile(
                route: r,
                s: s,
                active: r.id == activeId,
                onTap: () => _select(context, ref, s, r, activeId),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _select(BuildContext context, WidgetRef ref, Strings s,
      WalkRoute route, String? activeId) async {
    if (route.id == activeId) {
      onRouteSelected?.call();
      return;
    }
    if (activeId != null) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: RwColors.water,
          title: Text(s.switchTitle, style: serif(24, weight: FontWeight.w700)),
          content: Text(s.switchBody),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(s.cancel)),
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(s.switchAction)),
          ],
        ),
      );
      if (ok != true) return;
    }
    await ref.read(profileProvider.notifier).selectRoute(route.id);
    onRouteSelected?.call();
  }
}

class _RouteTile extends StatelessWidget {
  const _RouteTile({
    required this.route,
    required this.s,
    required this.active,
    required this.onTap,
  });

  final WalkRoute route;
  final Strings s;
  final bool active;
  final VoidCallback onTap;

  String get _category => switch (route.category) {
        ContentCategory.publicDomain => s.categoryPd,
        ContentCategory.original => s.categoryOriginal,
        ContentCategory.licensed => s.categoryLicensed,
      };

  @override
  Widget build(BuildContext context) {
    final realKm = route.realLengthMeters / 1000;
    final days = (realKm / 6).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            color: RwColors.water,
            border: Border(
              left: BorderSide(
                  color: active ? RwColors.lantern : RwColors.fog, width: 4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(route.title.resolve(s.lang),
                  style: serif(22, weight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(route.tagline.resolve(s.lang),
                  style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Text(s.routeLength(realKm, days),
                  style: const TextStyle(color: RwColors.dim, fontSize: 14)),
              const SizedBox(height: 2),
              Text(
                active ? '$_category. ${s.activeRoute}' : _category,
                style: TextStyle(
                  color: active ? RwColors.lantern : RwColors.dim,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
