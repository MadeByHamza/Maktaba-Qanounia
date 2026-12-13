import 'package:material_ui/material_ui.dart';

/// The colours of the app's chrome, in the three appearances the reader can
/// pick. His first UI note was that the app sat in one look; the second was
/// that the appearance covers the whole app, not only the reading page.
///
/// The emerald stays, but as the accent: in sepia and dark the ground is warm
/// paper and near-black, and the emerald is what marks a chip, a selected tab
/// and a spine. The names are the ones the widgets already use, so a widget
/// says `Tokens.card` and gets the card of whichever appearance is on.
class AppChrome {
  const AppChrome({
    required this.name,
    required this.ground,
    required this.card,
    required this.surface,
    required this.accent,
    required this.onGroundGold,
    required this.onAccent,
    required this.onAccentMuted,
    required this.gold,
    required this.goldLight,
    required this.ivory,
    required this.ink,
    required this.goldOnIvory,
    required this.ivorySheet,
    required this.sepia,
    required this.sepiaInk,
    required this.night,
    required this.sheet,
    required this.hairOnDark,
    required this.hairOnDarkSoft,
    required this.controlBorder,
    required this.mutedOnDark,
    required this.idleOnDark,
    required this.excerptOnDark,
    required this.ink2,
    required this.hairOnIvory,
    required this.hairOnIvorySoft,
    required this.hairOnIvorySofter,
    required this.dividerIvory,
    required this.highlight,
    required this.ornamentOnIvory,
    required this.onGold,
  });

  /// The appearance this palette belongs to: light, sepia or dark.
  final String name;

  /// The ground every screen stands on.
  final Color ground;

  /// The dark panel a pill or the nav bar is made of.
  final Color card;

  /// The paper a card, a row or a panel is made of.
  final Color surface;

  /// The emerald, kept for what marks something rather than fills the screen:
  /// the bottom bar, the spines, the action bar. It is the same in all three
  /// appearances, so the marks on it are too.
  final Color accent;

  /// Gold text that sits on the ground: headings and small labels. On a light
  /// ground the pale gold disappears, so it darkens to the readable gold.
  final Color onGroundGold;

  /// Text and icons on the accent, and the quieter ones beside them.
  final Color onAccent;
  final Color onAccentMuted;

  final Color gold;
  final Color goldLight;

  /// Text and marks on the ground.
  final Color ivory;

  /// Text on a card.
  final Color ink;
  final Color goldOnIvory;

  final Color ivorySheet;
  final Color sepia;
  final Color sepiaInk;
  final Color night;
  final Color sheet;

  final Color hairOnDark;
  final Color hairOnDarkSoft;
  final Color controlBorder;
  final Color mutedOnDark;
  final Color idleOnDark;
  final Color excerptOnDark;
  final Color ink2;
  final Color hairOnIvory;
  final Color hairOnIvorySoft;
  final Color hairOnIvorySofter;
  final Color dividerIvory;
  final Color highlight;
  final Color ornamentOnIvory;
  final Color onGold;

  /// The appearance the app is drawing with right now. A single value rather
  /// than a parameter on every widget: the reader's choice is app-wide, and a
  /// widget deep in a list should not have to be told what it already is.
  static AppChrome current = light;

  static const AppChrome light = AppChrome(
    name: 'light',
    ground: Color(0xFFF4F6F3),
    card: Color(0xFFE8ECE6),
    surface: Color(0xFFFFFFFF),
    accent: Color(0xFF0F4A38),
    onGroundGold: Color(0xFF7A5A17),
    onAccent: Color(0xFFE3C582),
    onAccentMuted: Color(0xFFC3D0C8),
    gold: Color(0xFFC9A45C),
    goldLight: Color(0xFFE3C582),
    ivory: Color(0xFF14241E),
    ink: Color(0xFF14241E),
    goldOnIvory: Color(0xFF7A5A17),
    ivorySheet: Color(0xFFFFFFFF),
    sepia: Color(0xFFEBDDBB),
    sepiaInk: Color(0xFF2B2416),
    night: Color(0xFF06140F),
    sheet: Color(0xFFFFFFFF),
    hairOnDark: Color(0xFFD5DAD2),
    hairOnDarkSoft: Color(0xFFE2E6DF),
    controlBorder: Color(0xFFC6CCC4),
    mutedOnDark: Color(0xFF5B665F),
    idleOnDark: Color(0xFF6E7A72),
    excerptOnDark: Color(0xFF3A4741),
    ink2: Color(0xFF5B665F),
    hairOnIvory: Color(0xFFDDE2DA),
    hairOnIvorySoft: Color(0xFFE3E7E0),
    hairOnIvorySofter: Color(0xFFE8ECE6),
    dividerIvory: Color(0xFFE6EAE4),
    highlight: Color(0xFFF3E3B4),
    ornamentOnIvory: Color(0xFF9A7B33),
    onGold: Color(0xFF0A1F19),
  );

  /// Warm paper across the app. The ground is the colour of the page he reads
  /// in sepia, so the chrome and the page no longer disagree.
  static const AppChrome sepiaTheme = AppChrome(
    name: 'sepia',
    ground: Color(0xFFE9DAB8),
    card: Color(0xFFEFE2C6),
    surface: Color(0xFFF6EEDA),
    accent: Color(0xFF0F4A38),
    onGroundGold: Color(0xFF7A5A17),
    onAccent: Color(0xFFE3C582),
    onAccentMuted: Color(0xFFC3D0C8),
    gold: Color(0xFF9A7B33),
    goldLight: Color(0xFF7A5A17),
    ivory: Color(0xFF2B2416),
    ink: Color(0xFF2B2416),
    goldOnIvory: Color(0xFF7A5A17),
    ivorySheet: Color(0xFFF6EEDA),
    sepia: Color(0xFFEBDDBB),
    sepiaInk: Color(0xFF2B2416),
    night: Color(0xFF06140F),
    sheet: Color(0xFFF6EEDA),
    hairOnDark: Color(0xFFC9B78D),
    hairOnDarkSoft: Color(0xFFD6C6A0),
    controlBorder: Color(0xFFBCA87C),
    mutedOnDark: Color(0xFF6B5B3A),
    idleOnDark: Color(0xFF7C6C4A),
    excerptOnDark: Color(0xFF3A3122),
    ink2: Color(0xFF6B5B3A),
    hairOnIvory: Color(0xFFCDBB92),
    hairOnIvorySoft: Color(0xFFD3C29A),
    hairOnIvorySofter: Color(0xFFDACBA6),
    dividerIvory: Color(0xFFDCCDAB),
    highlight: Color(0xFFE7CE8E),
    ornamentOnIvory: Color(0xFF9A7B33),
    onGold: Color(0xFF1B1408),
  );

  /// Near-black surfaces with ivory text. The emerald survives as the accent,
  /// which is what keeps the app recognisable in the dark.
  static const AppChrome dark = AppChrome(
    name: 'dark',
    ground: Color(0xFF06140F),
    card: Color(0xFF0C1F18),
    surface: Color(0xFF10271F),
    accent: Color(0xFF0F4A38),
    onGroundGold: Color(0xFFE3C582),
    onAccent: Color(0xFFE3C582),
    onAccentMuted: Color(0xFFC3D0C8),
    gold: Color(0xFFC9A45C),
    goldLight: Color(0xFFE3C582),
    ivory: Color(0xFFF7F3EA),
    ink: Color(0xFFEDE8DC),
    goldOnIvory: Color(0xFFE3C582),
    ivorySheet: Color(0xFF10271F),
    sepia: Color(0xFFEBDDBB),
    sepiaInk: Color(0xFF2B2416),
    night: Color(0xFF06140F),
    sheet: Color(0xFF10271F),
    hairOnDark: Color(0xFF3B4F3F),
    hairOnDarkSoft: Color(0xFF2A4034),
    controlBorder: Color(0xFF4A5D4C),
    mutedOnDark: Color(0xFFB9C7BF),
    idleOnDark: Color(0xFFA7B6AE),
    excerptOnDark: Color(0xFFD9E2DC),
    ink2: Color(0xFFA7B6AE),
    hairOnIvory: Color(0xFF33503F),
    hairOnIvorySoft: Color(0xFF33503F),
    hairOnIvorySofter: Color(0xFF2F4A3B),
    dividerIvory: Color(0xFF2A4034),
    highlight: Color(0xFF6B5A2A),
    ornamentOnIvory: Color(0xFFC9A45C),
    onGold: Color(0xFF0A1F19),
  );

  static AppChrome of(String name) {
    switch (name) {
      case 'sepia':
        return sepiaTheme;
      case 'dark':
        return dark;
      default:
        return light;
    }
  }
}
