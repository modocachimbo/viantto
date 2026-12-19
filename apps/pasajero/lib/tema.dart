import 'package:material_ui/material_ui.dart';

/// Colores de la marca Viantto.
class VColores {
  static const lima = Color(0xFF7CFF00);
  static const limaOscuro = Color(0xFF5FD010);
  static const limaSuave = Color(0xFFE9FFD1);
  static const noche = Color(0xFF0D2B24);
  static const nocheClaro = Color(0xFF1D4A3F);
  static const nocheBorde = Color(0xFF3C5E55);
  static const gris = Color(0xFFA8B2B0);
  static const grisTexto = Color(0xFF4A5A55);
  static const grisSobreNoche = Color(0xFFC9D6D1);
  static const fondo = Color(0xFFEEF2EF);
  static const borde = Color(0xFFDCE4E0);
  static const blanco = Color(0xFFFFFFFF);
  static const peligro = Color(0xFFB3261E);
  static const exito = Color(0xFF2B6B14);
}

ThemeData temaViantto() {
  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'Montserrat',
    colorScheme: ColorScheme.fromSeed(
      seedColor: VColores.noche,
      primary: VColores.noche,
      onPrimary: VColores.blanco,
      secondary: VColores.lima,
      onSecondary: VColores.noche,
      surface: VColores.blanco,
      onSurface: VColores.noche,
      error: VColores.peligro,
    ),
    scaffoldBackgroundColor: VColores.fondo,
  );
  final texto = base.textTheme.apply(
    bodyColor: VColores.noche,
    displayColor: VColores.noche,
  );
  return base.copyWith(
    textTheme: texto,
    appBarTheme: const AppBarTheme(
      backgroundColor: VColores.fondo,
      foregroundColor: VColores.noche,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: VColores.blanco,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: VColores.borde),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: VColores.borde),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: VColores.noche, width: 2),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: VColores.noche,
      behavior: SnackBarBehavior.floating,
    ),
  );
}
