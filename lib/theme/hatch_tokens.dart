// Butter Hatch design tokens — the single source of truth for colour,
// type, spacing, radii, elevation and tilt. See DESIGN.md in the project root.
//
// Every widget in the app reads from here; no screen hard-codes a colour,
// font size or shadow.

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Colour roles (DESIGN.md §2).
abstract final class HatchColors {
  // Paper & surfaces
  static const paper = Color(0xFFF0EAD8);
  static const sheet = Color(0xFFF7F5EC);
  static const sticker = Color(0xFFFDFCF7);
  static const hairline = Color(0xFFD9D2BD);

  // Ink & text
  static const ink = Color(0xFF222322);
  static const warmInk = Color(0xFF38332C);
  static const secondary = Color(0xFF696457);
  static const faint = Color(0xFFABA38C);

  // Spot colours — rationed
  static const butter = Color(0xFFF8E098);
  static const green = Color(0xFF218871);

  // Semantic (derived)
  static const brick = Color(0xFFB4533C);

  // Plate grounds — content colour, never UI colour
  static const plateSage = Color(0xFF97A59A);
  static const plateClay = Color(0xFFD3A48C);
  static const plateDusk = Color(0xFF9DAAB4);
  static const platePlum = Color(0xFFB7A0AB);
  static const plateStraw = Color(0xFFE9D08A);
  static const plateOlive = Color(0xFFAEAA82);
  static const plateDark = Color(0xFF38332C);

  /// Subject fill on a plate (light grounds / dark ground).
  static const plateSubject = sheet;
  static const plateSubjectOnDark = Color(0xFF554E43);

  static const plates = <Color>[
    plateSage,
    plateClay,
    plateDusk,
    plateStraw,
    platePlum,
    plateOlive,
    plateDark,
  ];

  static const plateNames = <String>[
    'Sage',
    'Clay',
    'Dusk',
    'Straw',
    'Plum',
    'Olive',
    'Warm black',
  ];

  static bool isDarkPlate(Color c) => c == plateDark;

  /// Ink used to draw on a plate: butter line on the dark plate, ink elsewhere.
  static Color lineOn(Color plate) => isDarkPlate(plate) ? butter : ink;
  static Color subjectOn(Color plate) =>
      isDarkPlate(plate) ? plateSubjectOnDark : plateSubject;
}

/// Spacing scale, base unit 2pt (DESIGN.md §5).
abstract final class HatchSpace {
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s7 = 7;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s14 = 14;
  static const double s16 = 16;
  static const double s18 = 18;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s26 = 26;

  static const double margin = 20; // screen side margin
  static const double coverMargin = 24;
  static const double sheetMargin = 16;
  static const double section = 26; // between sections
  static const double sectionHeadGap = 14; // head -> content
  static const double gridColumnGap = 16;
  static const double gridRowGap = 20;
  static const double tabGap = 20;
}

/// Radius scale (DESIGN.md §5).
abstract final class HatchRadius {
  static const double dayPlate = 5;
  static const double rowPlate = 6;
  static const double plate = 8;
  static const double heroPlate = 10;
  static const double note = 14;
  static const double hero = 18;
  static const double sheet = 20;
  static const double full = 999;
}

/// Fixed component sizes (DESIGN.md §4).
abstract final class HatchSize {
  static const double capsuleHeight = 56;
  static const double roundKey = 38;
  static const double roundKeyGlyph = 16;
  static const double avatar = 40;
  static const double pill = 30;
  static const double thinBar = 4;
  static const double stepMarker = 18;
  static const double checkMarker = 24;
  static const double statusDot = 7;
  static const double tabGlyph = 20;
  static const double tabBarHeight = 62;
  static const Size rowPlate = Size(40, 52);
  static const Size heroPlate = Size(92, 122);
  static const Size detailPlate = Size(136, 180);
  static const Size ribbon = Size(20, 38);
  static const double plateAspect = 0.76; // width / height
  static const double contentMaxWidth = 560;
}

/// Stroke weights for the pen.
abstract final class HatchStroke {
  static const double hairline = 1;
  static const double line = 1.75;
  static const double outline = 1.5;
  static const double hatch = 0.95;
  static const double squiggle = 1.5;
  static const double tabBarWave = 1.4;
  static const double plateEdge = 0.7;
  static const double keyline = 0.9;
}

/// Tilts, in radians. Only stickers, hero plates and notes tilt.
abstract final class HatchTilt {
  static double deg(double d) => d * math.pi / 180;
  static final heroPlate = deg(-3);
  static final note = deg(-1.4);
  static final stickerA = deg(-7);
  static final stickerB = deg(5);
  static final stickerC = deg(3);
  static final preview = deg(-1.5);
}

/// Off-register offset of the butter spot under a drawing.
abstract final class HatchRegister {
  static const Offset spot = Offset(3, 2.2);
  static const Offset ribbon = Offset(2, 1.5);
  static const double fraction = 0.035; // of the drawing width
}

/// Elevation (DESIGN.md §6). Shadows are warm, soft and short.
abstract final class HatchShadow {
  static const _tint = HatchColors.warmInk;

  static final plate = <BoxShadow>[
    BoxShadow(color: _tint.withValues(alpha: 0.16), offset: const Offset(0, 3), blurRadius: 5),
  ];
  static final plateSmall = <BoxShadow>[
    BoxShadow(color: _tint.withValues(alpha: 0.16), offset: const Offset(0, 1.5), blurRadius: 2.5),
  ];
  static final plateHero = <BoxShadow>[
    BoxShadow(color: _tint.withValues(alpha: 0.20), offset: const Offset(0, 6), blurRadius: 9),
  ];
  static final sticker = <BoxShadow>[
    BoxShadow(color: _tint.withValues(alpha: 0.16), offset: const Offset(0, 7), blurRadius: 12),
    BoxShadow(color: _tint.withValues(alpha: 0.06), offset: const Offset(0, 1), blurRadius: 1.5),
  ];

  static final stickerEdge = Border.all(
    color: HatchColors.ink.withValues(alpha: 0.07),
    width: HatchStroke.plateEdge,
  );
  static final plateEdge = Border.all(
    color: HatchColors.ink.withValues(alpha: 0.14),
    width: HatchStroke.plateEdge,
  );
}

/// Font families. Gelasio is metric-compatible with Georgia; Caveat stands in
/// for Bradley Hand. Both are bundled variable fonts, so weight is set through
/// the `wght` axis as well as [FontWeight].
abstract final class HatchFonts {
  static const serif = 'Gelasio';
  static const hand = 'Caveat';
  static const List<String> serifFallback = ['Georgia', 'serif'];
}

/// The three voices (+ handwriting). DESIGN.md §3.
abstract final class HatchType {
  static TextStyle _serif(double size,
          {double tracking = 0, double? height, Color color = HatchColors.ink}) =>
      TextStyle(
        fontFamily: HatchFonts.serif,
        fontFamilyFallback: HatchFonts.serifFallback,
        fontSize: size,
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation('wght', 700)],
        letterSpacing: tracking,
        height: height,
        color: color,
      );

  static TextStyle _italic(double size, {Color color = HatchColors.secondary}) => TextStyle(
        fontFamily: HatchFonts.serif,
        fontFamilyFallback: HatchFonts.serifFallback,
        fontSize: size,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w400,
        fontVariations: const [FontVariation('wght', 400)],
        color: color,
        height: 1.3,
      );

  // Bold serif — states names, titles, numbers.
  static final cover = _serif(57, tracking: -1.2, height: 1.0);
  static final sheetTitle = _serif(52, tracking: -1, height: 1.0);
  static final detailTitle = _serif(31, tracking: -0.5, height: 1.05);
  static final screenTitle = _serif(22, height: 1.15);
  static final sectionHead = _serif(20.5, height: 1.2);
  static final figure = _serif(22, height: 1.1);
  static final gaugeFigure = _serif(26, height: 1.0);
  static final button = _serif(18, color: HatchColors.paper);
  static final rowTitle = _serif(16, height: 1.2);
  static final tabActive = _serif(15);
  static final itemTitle = _serif(14.5, height: 1.2);
  static final smallFigure = _serif(13.5, height: 1.1);
  static final field = _serif(18, height: 1.25);
  static final wordmark = _serif(19, tracking: -0.2);

  // Italic serif — murmurs.
  static final aside = _italic(14);
  static final asideSmall = _italic(12.5);
  static final asideRow = _italic(13);
  static final tabInactive = _italic(15);
  static final link = _italic(15, color: HatchColors.warmInk);
  static final serial = _italic(10.5, color: HatchColors.ink);
  static final placeholder = _italic(18, color: HatchColors.faint);

  // Tiny tracked caps — files things. Tracking = 13% of size.
  static TextStyle caps(double size, {Color color = HatchColors.secondary}) => TextStyle(
        fontSize: size,
        fontWeight: FontWeight.w600,
        letterSpacing: size * 0.13,
        color: color,
        height: 1.2,
      );
  static final label = caps(9.5);
  static final labelSmall = caps(8.5);
  static final labelLarge = caps(10.5, color: HatchColors.ink);

  static final meta = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: HatchColors.secondary,
    fontFeatures: [FontFeature.tabularFigures()],
  );
  static final pill = const TextStyle(
    fontSize: 12.5,
    fontWeight: FontWeight.w700,
    color: HatchColors.sticker,
  );
  static TextStyle tabBar({required bool active}) => TextStyle(
        fontSize: 10.5,
        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
        color: active ? HatchColors.ink : HatchColors.secondary,
      );

  // Handwriting — the user's own words only.
  static TextStyle hand(double size, {Color color = HatchColors.ink}) => TextStyle(
        fontFamily: HatchFonts.hand,
        fontSize: size,
        fontWeight: FontWeight.w700,
        fontVariations: const [FontVariation('wght', 700)],
        color: color,
        height: 1.2,
      );
}

/// Squiggle geometry (DESIGN.md §4 Squiggle).
abstract final class HatchSquiggle {
  static const double amplitude = 2;
  static const double wavelength = 9;
  static const double tabWidth = 22;
  static const double flourishWidth = 76;
  static const double gapBelowText = 7;
}

/// Motion: unhurried.
abstract final class HatchMotion {
  static const quick = Duration(milliseconds: 180);
  static const settle = Duration(milliseconds: 320);
  static const curve = Curves.easeOutCubic;
}

/// Material theme assembled from the tokens.
abstract final class HatchTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: HatchColors.paper,
      canvasColor: HatchColors.paper,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      colorScheme: const ColorScheme.light(
        surface: HatchColors.paper,
        onSurface: HatchColors.ink,
        primary: HatchColors.ink,
        onPrimary: HatchColors.paper,
        secondary: HatchColors.warmInk,
        onSecondary: HatchColors.paper,
        tertiary: HatchColors.green,
        error: HatchColors.brick,
        outline: HatchColors.hairline,
      ),
    );
    return base.copyWith(
      textTheme: base.textTheme.apply(
        bodyColor: HatchColors.ink,
        displayColor: HatchColors.ink,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: HatchColors.ink,
        selectionColor: HatchColors.butter.withValues(alpha: 0.8),
        selectionHandleColor: HatchColors.ink,
      ),
      dividerTheme: const DividerThemeData(
        color: HatchColors.hairline,
        thickness: HatchStroke.hairline,
        space: HatchStroke.hairline,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: HatchColors.sheet,
        headerBackgroundColor: HatchColors.paper,
        headerForegroundColor: HatchColors.ink,
        surfaceTintColor: Colors.transparent,
        headerHeadlineStyle: HatchType.screenTitle,
        dayStyle: HatchType.smallFigure,
        todayBorder: const BorderSide(color: HatchColors.ink, width: 1.5),
        dayBackgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? HatchColors.ink : null,
        ),
        dayForegroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? HatchColors.paper : HatchColors.ink,
        ),
        todayForegroundColor: const WidgetStatePropertyAll(HatchColors.ink),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HatchRadius.sheet)),
        confirmButtonStyle: TextButton.styleFrom(
          foregroundColor: HatchColors.ink,
          textStyle: HatchType.rowTitle,
        ),
        cancelButtonStyle: TextButton.styleFrom(
          foregroundColor: HatchColors.secondary,
          textStyle: HatchType.aside,
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: HatchColors.sticker,
        surfaceTintColor: Colors.transparent,
        elevation: 6,
        shadowColor: HatchColors.warmInk.withValues(alpha: 0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HatchRadius.note)),
        textStyle: HatchType.rowTitle,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: HatchColors.ink,
        contentTextStyle: HatchType.aside.copyWith(color: HatchColors.paper),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HatchRadius.full)),
      ),
    );
  }
}
