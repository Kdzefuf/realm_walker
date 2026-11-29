import 'package:material_ui/material_ui.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../domain/models.dart';

/// История вехи. Открывается, когда герой дошёл до новой точки маршрута.
Future<void> showMilestoneSheet(
  BuildContext context, {
  required Milestone milestone,
  required Strings strings,
  required bool isFinal,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: RwColors.water,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(10)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(milestone.title.resolve(strings.lang),
                style: serif(30, weight: FontWeight.w700)),
            const SizedBox(height: 14),
            Text(
              milestone.story.resolve(strings.lang),
              style: serif(19, weight: FontWeight.w400).copyWith(height: 1.45),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(isFinal ? strings.finishRoute : strings.keepGoing),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
