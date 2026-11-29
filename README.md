# Realm Walker

Шагомер-путешествие: реальные шаги двигают героя по маршрутам из книг, мифов и оригинальных миров. Flutter, Dart 3, Riverpod.

## Первый запуск

Платформенные папки (`android/`, `ios/`) не входят в архив: их создаёт Flutter.

```bash
# 1. Создать платформенные папки внутри проекта
flutter create --platforms=android,ios --org app.realmwalker --project-name realm_walker .
rm -f test/widget_test.dart          # шаблонный тест не нужен

# 2. Зависимости и тесты
flutter pub get
flutter test

# 3. Платформенная настройка здоровья: см. platform_setup/README.md

# 4. Запуск
flutter run --dart-define=FAKE_STEPS=true   # демо без реальных шагов (кнопки «+1000» в настройках)
flutter run                                  # реальные шаги на устройстве
```

Версии зависимостей проверьте командой `flutter pub outdated`, особенно `health`: у пакета менялся API между мажорными версиями.

## Структура

```
lib/domain   чистая логика: модели, ломаная, расчёт прогресса (покрыто тестами)
lib/data     источники шагов, хранилище, загрузка контента
lib/state    Riverpod-провайдеры
lib/ui       экраны и карта
assets/routes   контент-пакеты маршрутов (JSON)
backend/schema.sql   схема Supabase (PostgreSQL + RLS)
docs/ARCHITECTURE.md   проектирование, решения, дорожная карта
platform_setup/   настройка Health Connect и HealthKit
```

## Как добавить маршрут

1. Создайте `assets/routes/<id>.json` по образцу `ember_road.json`: `points` (нормализованные координаты 0..1), `lengthKm`, `worldScale`, вехи (`atKm`, тексты ru/en). Последняя веха стоит в `lengthKm`.
2. Добавьте путь к файлу в `RouteRepository._files`.
3. Категория `public_domain`, `original` или `licensed` отражает правовой статус (раздел 2 ТЗ). Не добавляйте маршруты чужих вселенных без лицензии.

## Статус и ограничения

- Код написан без сборки в среде с Flutter SDK: первая компиляция может потребовать мелких правок.
- Проверено: расчёт прогресса и геометрия маршрута (независимой реализацией на Python, ожидаемые значения совпали с тестами). Не проверено: чтение шагов через `health` на устройствах, отрисовка интерфейса.
- Антифрод, вход, синхронизация и покупки в этот срез не входят, см. `docs/ARCHITECTURE.md`.
