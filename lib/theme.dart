import 'package:material_ui/material_ui.dart';

import 'chrome.dart';

/// Design tokens, Stage 2.
///
/// The palette is the one Hamza wrote out himself, and where the artboards used
/// a second value for the same role his list wins: emerald #0A1F19, cards
/// #132E26, gold #C9A45C, light gold #E3C582, ivory #F7F3EA, text on ivory
/// #14241E, gold text on ivory #7A5A17. The values below that are not on his
/// list are the ones his list has no word for: hairlines, secondary text, the
/// reading surfaces, the search highlight and the book-spine tiles. They are
/// taken from the artboards and marked as such.
class Tokens {
  // The colours are the appearance's, resolved when a widget asks for them, so
  // a screen built once still draws in whatever appearance is on. The values
  // live in AppChrome; these names are the ones the widgets already use.
  static Color get emerald => AppChrome.current.ground;
  static Color get card => AppChrome.current.card;
  static Color get surface => AppChrome.current.surface;
  static Color get accent => AppChrome.current.accent;
  static Color get onGroundGold => AppChrome.current.onGroundGold;
  static Color get onAccent => AppChrome.current.onAccent;
  static Color get onAccentMuted => AppChrome.current.onAccentMuted;
  static Color get gold => AppChrome.current.gold;
  static Color get goldLight => AppChrome.current.goldLight;
  static Color get ivory => AppChrome.current.ivory;
  static Color get ink => AppChrome.current.ink;
  static Color get goldOnIvory => AppChrome.current.goldOnIvory;

  static Color get ivorySheet => AppChrome.current.ivorySheet;
  static Color get sepia => AppChrome.current.sepia;
  static Color get sepiaInk => AppChrome.current.sepiaInk;
  static Color get night => AppChrome.current.night;
  static Color get sheet => AppChrome.current.sheet;

  static Color get hairOnDark => AppChrome.current.hairOnDark;
  static Color get hairOnDarkSoft => AppChrome.current.hairOnDarkSoft;
  static Color get controlBorder => AppChrome.current.controlBorder;
  static Color get mutedOnDark => AppChrome.current.mutedOnDark;
  static Color get idleOnDark => AppChrome.current.idleOnDark;
  static Color get excerptOnDark => AppChrome.current.excerptOnDark;
  static Color get ink2 => AppChrome.current.ink2;
  static Color get hairOnIvory => AppChrome.current.hairOnIvory;
  static Color get hairOnIvorySoft => AppChrome.current.hairOnIvorySoft;
  static Color get hairOnIvorySofter => AppChrome.current.hairOnIvorySofter;
  static Color get dividerIvory => AppChrome.current.dividerIvory;
  static Color get highlight => AppChrome.current.highlight;
  static Color get ornamentOnIvory => AppChrome.current.ornamentOnIvory;
  static Color get onGold => AppChrome.current.onGold;

  // The spines keep their own colour: they identify a text, not a surface.
  static const Color spineConstitution = Color(0xFF0F4A38);
  static const Color spineFamily = Color(0xFF6E2B2B);
  static const Color spineLabour = Color(0xFF1F3D5C);
  static const Color spineCriminal = Color(0xFF2C2A27);
  static const Color spineObligations = Color(0xFF3E2E4F);
  static const Color spineProcedure = Color(0xFF4A3B2A);
  static const Color spineImmatriculation = Color(0xFF2F4A46);

  static const double cardRadius = 24;
  static const double rowRadius = 22;
  static const double pillRadius = 26;
  static const double sheetRadius = 30;
  static const double frameRadius = 4;
  static const double buttonRadius = 23;

  /// Every touch target is at least this; the spec requires 44.
  static const double minTouch = 44;
}

const String kUiFont = 'PlexSans';
const String kTextFont = 'Amiri';

/// Interface type: IBM Plex Sans Arabic.
TextStyle ui(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color? color,
  double? height,
  double letterSpacing = 0,
}) => TextStyle(
  fontFamily: kUiFont,
  fontFamilyFallback: const <String>[kTextFont],
  fontSize: size,
  fontWeight: weight,
  color: color ?? Tokens.ink,
  height: height,
  letterSpacing: letterSpacing,
);

/// Headings and law text: Amiri.
TextStyle amiri(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color? color,
  double height = 1.6,
}) => TextStyle(
  fontFamily: kTextFont,
  fontFamilyFallback: const <String>[kUiFont],
  fontSize: size,
  fontWeight: weight,
  color: color ?? Tokens.ink,
  height: height,
);

/// The app title on the home header, Amiri 32.
TextStyle get aDisplay => amiri(32, color: Tokens.ivory, height: 1.4);
/// A section heading on the emerald ground, Amiri 21 in light gold.
TextStyle get aSection => amiri(21, color: Tokens.onGroundGold);
/// The article number, Amiri 38.
TextStyle get aNumber => amiri(38, color: Tokens.spineConstitution, height: 1.15);
/// A document title in a list, Amiri 24 at 700.
TextStyle get aCardTitle => amiri(24, weight: FontWeight.w700, color: Tokens.ink, height: 1.3);
/// The continue-reading title, Amiri 24 at 700 on the emerald card.
TextStyle get aContinueTitle => amiri(24, weight: FontWeight.w700, color: Tokens.ivory, height: 1.3);
/// The book-spine letter, Amiri 22 in light gold.
TextStyle get aSpine => amiri(22, color: const Color(0xFFF2DCA6), height: 1.1);
/// A search result number, Amiri 20 at 700 in gold-on-ivory.
TextStyle get aResultNumber => amiri(20, weight: FontWeight.w700, color: Tokens.goldOnIvory);
/// A search snippet, Amiri 19.
TextStyle get aSnippet => amiri(19, color: Tokens.ink, height: 1.9);

/// The article body at a given size, right-aligned. The size comes from the
/// reader's setting, so this is a function and not a constant.
TextStyle aBody(double size, {required Color color, double height = 2.0}) =>
    amiri(size, color: color, height: height);

/// Interface styles, sizes from the artboards.
TextStyle get tPageTitle => ui(19, weight: FontWeight.w600, height: 1.2, color: Tokens.ivory);
TextStyle get tSection => ui(16, weight: FontWeight.w600, height: 1.2);
TextStyle get tHeading => ui(22, weight: FontWeight.w600, height: 1.25, color: Tokens.ivory);
TextStyle get tDocTitle => ui(17, weight: FontWeight.w600, height: 1.3, color: Tokens.ink);
TextStyle get tCardTitle => ui(16, weight: FontWeight.w600, height: 1.3, color: Tokens.ink);
TextStyle get tRowTitle => ui(15.5, weight: FontWeight.w500, height: 1.3, color: Tokens.ink);
TextStyle get tMeta => ui(12.5, height: 1.4, color: Tokens.mutedOnDark);
TextStyle get tMetaDark => ui(12.5, height: 1.4, color: Tokens.ink2);
TextStyle get tChip => ui(13, weight: FontWeight.w500, height: 1.2);
TextStyle get tNumberBadge => ui(15, weight: FontWeight.w600, height: 1.1, color: Tokens.ink);
TextStyle get tBigNumber => ui(34, weight: FontWeight.w600, height: 1.05, color: Tokens.ink);
TextStyle get tLabel => ui(11.5, weight: FontWeight.w500, height: 1.2);
TextStyle get tGoldOnDark => ui(12, height: 1.3, color: Tokens.onGroundGold);

ThemeData buildTheme() {
  // The Material theme follows the appearance too, not only the app's own
  // colours: a dialog, a sheet, a tooltip or a snack bar that keeps the light
  // Material defaults is exactly what made the dark look break the moment one
  // of them opened.
  final bool dark = AppChrome.current.name == 'dark';
  final Brightness brightness = dark ? Brightness.dark : Brightness.light;
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: Tokens.gold,
    brightness: brightness,
  ).copyWith(
    surface: Tokens.card,
    onSurface: Tokens.ivory,
    primary: Tokens.gold,
    onPrimary: Tokens.onGold,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: Tokens.emerald,
    canvasColor: Tokens.card,
    dialogTheme: DialogThemeData(
      backgroundColor: Tokens.card,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: amiri(19, color: Tokens.ivory, height: 1.5),
      contentTextStyle: ui(14, color: Tokens.ivory, height: 1.7),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: Tokens.card,
      contentTextStyle: ui(13.5, color: Tokens.ivory),
      actionTextColor: Tokens.gold,
      behavior: SnackBarBehavior.floating,
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: Tokens.card,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Tokens.controlBorder),
      ),
      textStyle: ui(12.5, color: Tokens.ivory),
    ),
    fontFamily: kUiFont,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Tokens.gold,
      selectionColor: Tokens.highlight,
      selectionHandleColor: Tokens.gold,
    ),
  );
}
