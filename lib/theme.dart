import 'package:material_ui/material_ui.dart';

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
  // His palette.
  static const Color emerald = Color(0xFF0A1F19);
  static const Color card = Color(0xFF132E26);
  static const Color gold = Color(0xFFC9A45C);
  static const Color goldLight = Color(0xFFE3C582);
  static const Color ivory = Color(0xFFF7F3EA);
  static const Color ink = Color(0xFF14241E);
  static const Color goldOnIvory = Color(0xFF7A5A17);

  // The reading surfaces: the article page in its three appearances.
  static const Color ivorySheet = Color(0xFFFCFAF4);
  static const Color sepia = Color(0xFFEBDDBB);
  static const Color sepiaInk = Color(0xFF2B2416);
  static const Color night = Color(0xFF06140F);
  static const Color sheet = Color(0xFF10271F);

  // From the artboards: hairlines, secondary text, highlight, spines.
  static const Color hairOnDark = Color(0xFF3B4F3F);
  static const Color hairOnDarkSoft = Color(0xFF2A4034);
  static const Color controlBorder = Color(0xFF4A5D4C);
  static const Color mutedOnDark = Color(0xFFB9C7BF);
  static const Color idleOnDark = Color(0xFFA7B6AE);
  static const Color excerptOnDark = Color(0xFFD9E2DC);
  static const Color ink2 = Color(0xFF5B665F);
  static const Color hairOnIvory = Color(0xFFD8CCAE);
  static const Color hairOnIvorySoft = Color(0xFFDDCB9C);
  static const Color hairOnIvorySofter = Color(0xFFDDD0B0);
  static const Color dividerIvory = Color(0xFFE2DAC6);
  static const Color highlight = Color(0xFFEBD49A);
  static const Color ornamentOnIvory = Color(0xFF9A7B33);
  static const Color onGold = Color(0xFF0A1F19);
  static const Color spineConstitution = Color(0xFF0F4A38);
  static const Color spineFamily = Color(0xFF6E2B2B);
  static const Color spineLabour = Color(0xFF1F3D5C);
  static const Color spineCriminal = Color(0xFF2C2A27);
  static const Color spineObligations = Color(0xFF3E2E4F);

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
  Color color = Tokens.ink,
  double? height,
  double letterSpacing = 0,
}) => TextStyle(
  fontFamily: kUiFont,
  fontFamilyFallback: const <String>[kTextFont],
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
);

/// Headings and law text: Amiri.
TextStyle amiri(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Tokens.ink,
  double height = 1.6,
}) => TextStyle(
  fontFamily: kTextFont,
  fontFamilyFallback: const <String>[kUiFont],
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);

/// The app title on the home header, Amiri 32.
final TextStyle aDisplay = amiri(32, color: Tokens.ivory, height: 1.4);
/// A section heading on the emerald ground, Amiri 21 in light gold.
final TextStyle aSection = amiri(21, color: Tokens.goldLight);
/// The article number, Amiri 38.
final TextStyle aNumber = amiri(38, color: Tokens.spineConstitution, height: 1.15);
/// A document title in a list, Amiri 24 at 700.
final TextStyle aCardTitle = amiri(24, weight: FontWeight.w700, color: Tokens.ink, height: 1.3);
/// The continue-reading title, Amiri 24 at 700 on the emerald card.
final TextStyle aContinueTitle = amiri(24, weight: FontWeight.w700, color: Tokens.ivory, height: 1.3);
/// The book-spine letter, Amiri 22 in light gold.
final TextStyle aSpine = amiri(22, color: const Color(0xFFF2DCA6), height: 1.1);
/// A search result number, Amiri 20 at 700 in gold-on-ivory.
final TextStyle aResultNumber = amiri(20, weight: FontWeight.w700, color: Tokens.goldOnIvory);
/// A search snippet, Amiri 19.
final TextStyle aSnippet = amiri(19, color: Tokens.ink, height: 1.9);

/// The article body at a given size, right-aligned. The size comes from the
/// reader's setting, so this is a function and not a constant.
TextStyle aBody(double size, {required Color color}) => amiri(size, color: color, height: 2.0);

/// Interface styles, sizes from the artboards.
final TextStyle tPageTitle = ui(19, weight: FontWeight.w600, height: 1.2, color: Tokens.ivory);
final TextStyle tSection = ui(16, weight: FontWeight.w600, height: 1.2);
final TextStyle tHeading = ui(22, weight: FontWeight.w600, height: 1.25, color: Tokens.ivory);
final TextStyle tDocTitle = ui(17, weight: FontWeight.w600, height: 1.3, color: Tokens.ink);
final TextStyle tCardTitle = ui(16, weight: FontWeight.w600, height: 1.3, color: Tokens.ink);
final TextStyle tRowTitle = ui(15.5, weight: FontWeight.w500, height: 1.3, color: Tokens.ink);
final TextStyle tMeta = ui(12.5, height: 1.4, color: Tokens.mutedOnDark);
final TextStyle tMetaDark = ui(12.5, height: 1.4, color: Tokens.ink2);
final TextStyle tChip = ui(13, weight: FontWeight.w500, height: 1.2);
final TextStyle tNumberBadge = ui(15, weight: FontWeight.w600, height: 1.1, color: Tokens.ink);
final TextStyle tBigNumber = ui(34, weight: FontWeight.w600, height: 1.05, color: Tokens.ink);
final TextStyle tLabel = ui(11.5, weight: FontWeight.w500, height: 1.2);
final TextStyle tGoldOnDark = ui(12, height: 1.3, color: Tokens.goldLight);

ThemeData buildTheme() {
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: Tokens.gold,
    brightness: Brightness.light,
  ).copyWith(surface: Tokens.ivory, primary: Tokens.gold);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: Tokens.emerald,
    fontFamily: kUiFont,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: Tokens.gold,
      selectionColor: Tokens.highlight,
      selectionHandleColor: Tokens.gold,
    ),
  );
}
