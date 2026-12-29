/// الوثيقة: the tokens of the approved direction.
///
/// One ground, one step above it, ink, a muted ink and a single seal red. The
/// appearance changes the five colours and nothing else, so every screen is
/// built once and drawn in three grounds.
library;

import 'package:flutter/widgets.dart';

import '../app_state.dart';

@immutable
class WTokens {
  const WTokens({
    required this.ground,
    required this.step,
    required this.ink,
    required this.muted,
    required this.red,
    required this.rule,
    required this.hair,
    required this.ring,
  });

  /// The page.
  final Color ground;

  /// One neutral step above the ground: the search field, the highlight, the
  /// segmented control. Never a second colour.
  final Color step;
  final Color ink;
  final Color muted;

  /// The seal. Used once per screen at most.
  final Color red;

  /// The rule under a heading, and the hairline that closes a block.
  final Color rule;
  final Color hair;

  /// The unselected outline: appearance swatches only.
  final Color ring;

  static const WTokens light = WTokens(
    ground: Color(0xFFE9EDF2),
    step: Color(0xFFDDE3EB),
    ink: Color(0xFF0F1E32),
    muted: Color(0xFF5C6B80),
    red: Color(0xFFA73729),
    rule: Color(0x8C0F1E32),
    hair: Color(0x290F1E32),
    ring: Color(0x380F1E32),
  );

  static const WTokens sepia = WTokens(
    ground: Color(0xFFF2EBDC),
    step: Color(0xFFE6DDC9),
    ink: Color(0xFF2A2318),
    muted: Color(0xFF6E6250),
    red: Color(0xFF9C3527),
    rule: Color(0x8C2A2318),
    hair: Color(0x2E2A2318),
    ring: Color(0x422A2318),
  );

  static const WTokens dark = WTokens(
    ground: Color(0xFF12161B),
    step: Color(0xFF1B2027),
    ink: Color(0xFFE8EAEE),
    muted: Color(0xFF98A2B0),
    red: Color(0xFFC0523F),
    rule: Color(0x73E8EAEE),
    hair: Color(0x26E8EAEE),
    ring: Color(0x42E8EAEE),
  );

  static WTokens of(ReadingAppearance look) => switch (look) {
    ReadingAppearance.light => light,
    ReadingAppearance.sepia => sepia,
    ReadingAppearance.dark => dark,
  };
}

/// The interface face, and the face the law is set in.
///
/// The approved renders set the interface in Noto Kufi Arabic. That face does
/// not shape Arabic in Flutter's text engine: the same string drawn in it comes
/// out with its letters unjoined and the second word reversed, while the app's
/// own IBM Plex Sans Arabic shapes correctly at the same size. Until a Kufi that
/// the engine can shape is licensed and tested, the interface is set in Plex,
/// and every size, weight and measure is the one the render approved.
const String kKufi = 'PlexSans';
const String kAmiri = 'Amiri';

/// Interface text. Sizes are the design's own, in logical pixels at a 360pt
/// wide screen, so a value here is the value in the approved render.
TextStyle wui(
  double size, {
  Color? color,
  FontWeight weight = FontWeight.w400,
  double height = 1.25,
  double letterSpacing = 0,
}) => TextStyle(
  fontFamily: kKufi,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
  letterSpacing: letterSpacing,
);

/// Law text, and the text of a result. Never justified: Arabic set justified
/// opens rivers between the words, so every paragraph here is right-aligned.
TextStyle wlaw(
  double size, {
  Color? color,
  double height = 1.9,
  FontWeight weight = FontWeight.w400,
}) => TextStyle(
  fontFamily: kAmiri,
  fontSize: size,
  fontWeight: weight,
  color: color,
  height: height,
);
