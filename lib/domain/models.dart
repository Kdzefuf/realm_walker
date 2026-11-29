import 'polyline.dart';

class LocalizedText {
  const LocalizedText({required this.ru, required this.en});

  factory LocalizedText.fromJson(Map<String, dynamic> json) =>
      LocalizedText(ru: json['ru'] as String, en: json['en'] as String);

  final String ru;
  final String en;

  String resolve(String languageCode) => languageCode == 'ru' ? ru : en;
}

/// Правовая категория контента (раздел 2 ТЗ).
enum ContentCategory {
  publicDomain,
  original,
  licensed;

  static ContentCategory parse(String value) => switch (value) {
        'public_domain' => ContentCategory.publicDomain,
        'licensed' => ContentCategory.licensed,
        _ => ContentCategory.original,
      };
}

class Milestone {
  const Milestone({
    required this.id,
    required this.atMeters,
    required this.title,
    required this.story,
  });

  factory Milestone.fromJson(Map<String, dynamic> json) => Milestone(
        id: json['id'] as String,
        atMeters: (json['atKm'] as num).toDouble() * 1000,
        title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
        story: LocalizedText.fromJson(json['story'] as Map<String, dynamic>),
      );

  final String id;

  /// Расстояние от начала маршрута в метрах мира.
  final double atMeters;
  final LocalizedText title;
  final LocalizedText story;
}

class WalkRoute {
  WalkRoute({
    required this.id,
    required this.worldId,
    required this.category,
    required this.title,
    required this.tagline,
    required this.lengthMeters,
    required this.worldScale,
    required List<Milestone> milestones,
    required this.path,
  }) : milestones = List.unmodifiable(
          [...milestones]..sort((a, b) => a.atMeters.compareTo(b.atMeters)),
        );

  factory WalkRoute.fromJson(Map<String, dynamic> json) {
    final pts = (json['points'] as List)
        .map((p) => Pt((p[0] as num).toDouble(), (p[1] as num).toDouble()))
        .toList();
    return WalkRoute(
      id: json['id'] as String,
      worldId: json['worldId'] as String,
      category: ContentCategory.parse(json['category'] as String),
      title: LocalizedText.fromJson(json['title'] as Map<String, dynamic>),
      tagline: LocalizedText.fromJson(json['tagline'] as Map<String, dynamic>),
      lengthMeters: (json['lengthKm'] as num).toDouble() * 1000,
      worldScale: (json['worldScale'] as num?)?.toDouble() ?? 1.0,
      milestones: (json['milestones'] as List)
          .map((m) => Milestone.fromJson(m as Map<String, dynamic>))
          .toList(),
      path: PolylinePath(pts),
    );
  }

  final String id;
  final String worldId;
  final ContentCategory category;
  final LocalizedText title;
  final LocalizedText tagline;

  /// Длина маршрута в метрах мира.
  final double lengthMeters;

  /// Коэффициент сжатия: 1 реальный метр = [worldScale] метров мира.
  /// 1.0 — честные километры, больше 1 — сжатие для очень длинных эпосов.
  final double worldScale;
  final List<Milestone> milestones;
  final PolylinePath path;

  /// Сколько реальных метров нужно пройти, чтобы завершить маршрут.
  double get realLengthMeters => lengthMeters / worldScale;
}
