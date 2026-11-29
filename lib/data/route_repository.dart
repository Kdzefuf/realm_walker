import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/models.dart';

/// Загружает контент-пакеты маршрутов. В MVP это JSON в assets;
/// на этапе с бэкендом пакеты будут приходить с CDN (WORLD-2 в ТЗ).
class RouteRepository {
  static const _files = [
    'assets/routes/ember_road.json',
    'assets/routes/ilya_muromets.json',
    'assets/routes/odyssey.json',
  ];

  Future<List<WalkRoute>> loadAll() async {
    final routes = <WalkRoute>[];
    for (final file in _files) {
      final raw = await rootBundle.loadString(file);
      routes.add(WalkRoute.fromJson(jsonDecode(raw) as Map<String, dynamic>));
    }
    return routes;
  }
}
