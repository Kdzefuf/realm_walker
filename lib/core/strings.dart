import 'format.dart';

/// Минимальная локализация MVP (ru/en). Позже заменяется на gen-l10n (ARB).
class Strings {
  const Strings(this.lang);
  final String lang;

  String _t(String ru, String en) => lang == 'ru' ? ru : en;

  String get appName => 'Realm Walker';
  String get tabJourney => _t('Путь', 'Journey');
  String get tabWorlds => _t('Миры', 'Worlds');
  String get tabSettings => _t('Настройки', 'Settings');

  String get stepsToday => _t('шагов сегодня', 'steps today');
  String dailyGoalOf(int goal) =>
      _t('цель ${formatInt(goal, lang)}', 'goal ${formatInt(goal, lang)}');
  String toNext(String title, double meters, int steps) => _t(
        'До «$title»: ${formatKm(meters, lang)} км, ${formatInt(steps, lang)} шагов',
        'To "$title": ${formatKm(meters, lang)} km, ${formatInt(steps, lang)} steps',
      );
  String get routeDone => _t('Маршрут пройден', 'Route complete');
  String walkedOf(double done, double total) => _t(
        '${formatKm(done, lang)} из ${formatKm(total, lang)} км',
        '${formatKm(done, lang)} of ${formatKm(total, lang)} km',
      );
  String compression(double x) => _t(
        'Сжатие ×${x.toStringAsFixed(0)}: идти нужно в ${x.toStringAsFixed(0)} р. меньше',
        'Compression ×${x.toStringAsFixed(0)}: you walk ${x.toStringAsFixed(0)} times less',
      );
  String get offlineNote =>
      _t('Нет связи со «Здоровьем». Показаны сохранённые шаги.',
          'Cannot read health data. Showing saved steps.');
  String get accessNeeded => _t(
      'Приложению нужен доступ к шагам, чтобы двигать вас по карте.',
      'The app needs access to your steps to move you along the map.');
  String get allowAccess => _t('Разрешить доступ', 'Allow access');
  String get refresh => _t('Обновить шаги', 'Refresh steps');
  String get keepGoing => _t('Идти дальше', 'Keep walking');
  String get finishRoute => _t('Завершить', 'Finish');
  String get retry => _t('Повторить', 'Retry');
  String get loadError => _t('Не удалось загрузить маршрут.', 'Could not load the route.');
  String get noRoute => _t('Выберите маршрут во вкладке «Миры».',
      'Pick a route in the Worlds tab.');

  String get introTitle => _t('Пройдите дорогу героя', 'Walk a hero\'s road');
  String get introBody => _t(
      'Каждый ваш шаг продвигает героя по маршруту из книги, мифа или вымышленного мира. Чем больше вы ходите, тем больше историй открывается.',
      'Every step you take moves a hero along a route from a book, a myth, or an invented world. The more you walk, the more stories unlock.');
  String get heightTitle => _t('Ваш рост', 'Your height');
  String get heightHint => _t('Рост в сантиметрах (необязательно)', 'Height in cm (optional)');
  String get heightWhy => _t(
      'По росту мы точнее считаем длину шага. Без него используем 75 см.',
      'We use it to estimate your stride. Without it we assume 75 cm.');
  String get stepsAccessTitle => _t('Доступ к шагам', 'Access to steps');
  String get stepsAccessBody => _t(
      'Шаги берутся из Health Connect на Android и из «Здоровья» на iPhone. Приложение только читает их и не записывает ничего.',
      'Steps come from Health Connect on Android and Apple Health on iPhone. The app only reads them and writes nothing.');
  String get accessGranted => _t('Доступ запрошен', 'Access requested');
  String get accessDenied => _t('Доступ не выдан', 'Access not granted');
  String get accessUnavailable =>
      _t('Источник шагов недоступен', 'Step source unavailable');
  String get next => _t('Далее', 'Next');
  String get skip => _t('Пропустить', 'Skip');
  String get chooseRoute => _t('Выберите первый маршрут', 'Choose your first route');
  String get startWalking => _t('Начать путь', 'Start walking');

  String get worldsTitle => _t('Миры и маршруты', 'Worlds and routes');
  String get categoryPd => _t('Из классики', 'From the classics');
  String get categoryOriginal => _t('Оригинальный мир', 'Original world');
  String get categoryLicensed => _t('По лицензии', 'Licensed');
  String routeLength(double km, int days) => _t(
      '${formatInt(km.round(), lang)} км реальной ходьбы, около $days дн. при 6 км в день',
      '${formatInt(km.round(), lang)} km of real walking, about $days days at 6 km a day');
  String get activeRoute => _t('Сейчас в пути', 'Currently walking');
  String get switchTitle => _t('Сменить маршрут?', 'Switch route?');
  String get switchBody => _t(
      'Прогресс на текущем маршруте сохранится. Вернуться к нему можно в любой момент.',
      'Your progress on the current route is saved. You can return any time.');
  String get cancel => _t('Отмена', 'Cancel');
  String get switchAction => _t('Сменить', 'Switch');

  String get settingsTitle => _t('Настройки', 'Settings');
  String get dailyGoal => _t('Дневная цель', 'Daily goal');
  String get height => _t('Рост, см', 'Height, cm');
  String get stepSource => _t('Источник шагов', 'Step source');
  String get debugTitle => _t('Режим разработки', 'Developer mode');
  String get debugBody => _t(
      'Тестовый источник шагов: добавьте шаги кнопками, чтобы пройти маршрут.',
      'Test step source: add steps with the buttons to walk the route.');
}
