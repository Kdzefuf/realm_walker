import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// Палитра «ночной путник»: глубокая вода, туман и один тёплый свет — фонарь.
abstract final class RwColors {
  static const fjord = Color(0xFF101B26); // фон
  static const water = Color(0xFF1A2A3A); // поверхности
  static const fog = Color(0xFF2E4054); // ещё не пройденный путь
  static const mist = Color(0xFFDCE6EA); // основной текст
  static const dim = Color(0xFF8FA3B3); // второстепенный текст
  static const lantern = Color(0xFFE2B84A); // пройденный путь, главный акцент
  static const lanternGlow = Color(0x59E2B84A); // свечение пути
  static const moss = Color(0xFF7FB069); // дневная цель
}

/// Заголовки и истории — книжная антиква, интерфейс — гуманистический гротеск.
TextStyle serif(
  double size, {
  FontWeight weight = FontWeight.w500,
  Color? color,
}) => GoogleFonts.alegreya(
  fontSize: size,
  fontWeight: weight,
  color: color ?? RwColors.mist,
  height: 1.25,
);

ThemeData buildTheme() {
  final base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    colorScheme: const ColorScheme.dark(
      surface: RwColors.fjord,
      primary: RwColors.lantern,
      onPrimary: RwColors.fjord,
      onSurface: RwColors.mist,
      secondary: RwColors.moss,
    ),
  );
  final text = GoogleFonts.alegreyaSansTextTheme(base.textTheme)
      .apply(bodyColor: RwColors.mist, displayColor: RwColors.mist);
  return base.copyWith(
    scaffoldBackgroundColor: RwColors.fjord,
    textTheme: text,
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: RwColors.water,
      indicatorColor: RwColors.fog,
      labelTextStyle: WidgetStatePropertyAll(
        GoogleFonts.alegreyaSans(fontSize: 13, color: RwColors.mist),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: RwColors.lantern,
        foregroundColor: RwColors.fjord,
        textStyle: GoogleFonts.alegreyaSans(
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    ),
  );
}
