import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

/// Seed values only (constitution Principle XV): the two themes' seed
/// colors and `AppFinanceColors.light`'s concrete values are defined here,
/// but this class is no longer imported or referenced directly by any file
/// outside this one — every other call site reads
/// `Theme.of(context).colorScheme.*` or `context.financeColors.*` instead
/// (contracts/theme_tokens.md), since a `static const Color` cannot vary by
/// theme.
class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFF1F6F5C);

  // Light-mode status foregrounds are tuned to clear WCAG AA (≥4.8:1) as
  // text on the scheme's `surface`, on their own `*Surface` tint, and as an
  // icon on a 12% tint of themselves (the transaction-row avatar).

  /// "They owe you" — money coming to the user.
  static const Color positive = Color(0xFF1A7347);
  static const Color positiveSurface = Color(0xFFE4F5EC);

  /// "You owe them" — money the user owes.
  static const Color negative = Color(0xFFAB4136);
  static const Color negativeSurface = Color(0xFFFBEAE7);

  /// Settled.
  static const Color neutral = Color(0xFF646464);
  static const Color neutralSurface = Color(0xFFEDEDEA);

  static const Color warning = Color(0xFF8D5A09);
  static const Color warningSurface = Color(0xFFFCEFDB);

  static const Color error = Color(0xFFB3261E);
}

/// The launcher-icon / splash palette (019). Brand constants, identical in
/// Light and Dark — only the splash field changes with the theme. Every value
/// mirrors `assets/icon/build_icon.py` and the native `splash_field` launch
/// colors (Android `values*/colors.xml`, iOS `LaunchBackground`); keep them in
/// sync.
class AppBrandColors {
  const AppBrandColors._();

  /// Splash field in Light mode — the brand primary.
  static const Color field = AppColors.primary;

  /// Splash field in Dark mode — the icon gradient's deep stop.
  static const Color fieldDeep = Color(0xFF0E3D32);

  static const Color page = Color(0xFFFFFDF6);
  static const Color pageShade = Color(0xFFF6EDD8);
  static const Color pageEdge = Color(0xFFE3D5B4);
  static const Color spine = Color(0xFF0F4538);
  static const Color spineLight = Color(0xFF1A6452);
  static const Color coinLight = Color(0xFFFFD66B);
  static const Color coin = Color(0xFFF2B233);
  static const Color coinDeep = Color(0xFFD38E12);
  static const Color coinRim = Color(0xFFFFF1C2);
  static const Color coinInk = Color(0xFF8A5500);
  static const Color ribbon = Color(0xFFF0735C);
  static const Color ribbonDeep = Color(0xFFD24E3B);

  /// Notebook drop shadow (the icon's `#shadow` flood color).
  static const Color shadow = Color(0xFF062A22);

  /// Coin drop shadow (the icon's `#coinShadow` flood color).
  static const Color coinShadow = Color(0xFF3A2600);

  /// Text and outlines drawn on [field] / [fieldDeep].
  static const Color onField = page;
}

class AppSpacing {
  const AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Fixed sizes shared across components.
class AppSizes {
  const AppSizes._();

  /// The smallest touch target for anything tappable (WCAG / Material 48dp).
  static const double minTouchTarget = 48;
}

/// Material 3 window size classes (by available width, never by device
/// model) plus the content width cap used once a screen stops being
/// phone-shaped. Compact < [medium] ≤ medium < [expanded] ≤ expanded.
class AppBreakpoints {
  const AppBreakpoints._();

  static const double medium = 600;
  static const double expanded = 840;

  /// Widest a page's content column grows on tablets, foldables, and
  /// landscape phones, so rows, forms, and text stay scannable.
  static const double maxContentWidth = 720;

  /// Onboarding's narrower reading column.
  static const double maxReadingWidth = 560;
}

class AppRadius {
  const AppRadius._();

  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double pill = 999;
}

/// The app's one type scale, shared with Material through `ThemeData
/// .textTheme` (see `_textThemeFor`), so custom rows and Material components
/// (list tiles, fields, snackbars) never drift apart. Sizes and line heights
/// follow Material 3's roles; weights keep Daftary's firmer headings.
///
/// Families stay the platform's (Roboto / SF, with the system Arabic
/// fallback). Line heights are M3's, which leave room for Arabic's taller
/// letterforms and diacritics. No role adds letter-spacing: tracking pulls
/// Arabic's joined letters apart.
///
/// Roles, largest first — each step changes size and weight or tone:
/// headline 24/700 → title 18/600 → body 16/400 → bodyMuted 14/400 (muted
/// color at the call site) → label 12/500. [amount] and [figure] are for
/// money: lining, tabular digits so stacked amounts align by place value.
class AppTypography {
  const AppTypography._();

  static const List<FontFeature> _tabularFigures = [
    FontFeature.tabularFigures(),
    FontFeature.liningFigures(),
  ];

  /// Screen-level statements: a person's balance, an article title.
  /// M3 headlineSmall.
  static const TextStyle headline = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32 / 24,
  );

  /// Section headers. Between M3 titleMedium and titleLarge, so it sits
  /// clearly above 16sp row text and below the 22sp app bar title.
  static const TextStyle title = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 24 / 18,
  );

  /// Primary row text and prose. M3 bodyLarge — the size `ListTile` titles
  /// and text fields already use.
  static const TextStyle body = TextStyle(fontSize: 16, height: 24 / 16);

  /// Supporting text: descriptions, empty-state messages, metadata. M3
  /// bodyMedium — the size `ListTile` subtitles already use.
  ///
  /// No hardcoded color — a `static const TextStyle` can't vary by theme
  /// (research.md Decision 8). Call sites append
  /// `.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant)`.
  static const TextStyle bodyMuted = TextStyle(fontSize: 14, height: 20 / 14);

  /// Hero money figures (summary totals).
  static const TextStyle amount = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 28 / 20,
    fontFeatures: _tabularFigures,
  );

  /// An amount inline in a row: body size, emphasized, tabular digits.
  static const TextStyle figure = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 24 / 16,
    fontFeatures: _tabularFigures,
  );

  /// Badges, chips, and compact metadata. M3 labelMedium, without its
  /// tracking (see class doc).
  static const TextStyle label = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
  );
}

/// Material's text theme with the roles above written into the slots Material
/// components read, so both share one scale. Colors come from [base].
TextTheme _textThemeFor(TextTheme base) => base.copyWith(
  headlineSmall: base.headlineSmall!.merge(AppTypography.headline),
  titleMedium: base.titleMedium!.merge(AppTypography.title),
  bodyLarge: base.bodyLarge!.merge(AppTypography.body),
  bodyMedium: base.bodyMedium!.merge(AppTypography.bodyMuted),
  labelMedium: base.labelMedium!.merge(
    AppTypography.label.copyWith(letterSpacing: 0),
  ),
);

/// Finance-domain color roles Material's `ColorScheme` has no equivalent
/// for (data-model.md Entity 2 Part B, contracts/theme_tokens.md). Never
/// read directly via `Theme.of(context).extension<...>()` — use the
/// `context.financeColors` extension below.
class AppFinanceColors extends ThemeExtension<AppFinanceColors> {
  const AppFinanceColors({
    required this.positive,
    required this.positiveSurface,
    required this.negative,
    required this.negativeSurface,
    required this.neutral,
    required this.neutralSurface,
    required this.success,
    required this.successSurface,
    required this.warning,
    required this.warningSurface,
    required this.chartPositive,
    required this.chartNegative,
    required this.chartNeutral,
  });

  final Color positive;
  final Color positiveSurface;
  final Color negative;
  final Color negativeSurface;
  final Color neutral;
  final Color neutralSurface;
  final Color success;
  final Color successSurface;
  final Color warning;
  final Color warningSurface;
  final Color chartPositive;
  final Color chartNegative;
  final Color chartNeutral;

  static const light = AppFinanceColors(
    positive: AppColors.positive,
    positiveSurface: AppColors.positiveSurface,
    negative: AppColors.negative,
    negativeSurface: AppColors.negativeSurface,
    neutral: AppColors.neutral,
    neutralSurface: AppColors.neutralSurface,
    success: AppColors.positive,
    successSurface: AppColors.positiveSurface,
    warning: AppColors.warning,
    warningSurface: AppColors.warningSurface,
    chartPositive: AppColors.positive,
    chartNegative: AppColors.negative,
    chartNeutral: AppColors.neutral,
  );

  static const dark = AppFinanceColors(
    positive: Color(0xFF4ADE93),
    positiveSurface: Color(0xFF1C3B2C),
    negative: Color(0xFFFF6B57),
    negativeSurface: Color(0xFF40201C),
    neutral: Color(0xFFB0B0AE),
    neutralSurface: Color(0xFF2A2A28),
    success: Color(0xFF4ADE93),
    successSurface: Color(0xFF1C3B2C),
    warning: Color(0xFFF2B84B),
    warningSurface: Color(0xFF3B2E13),
    chartPositive: Color(0xFF4ADE93),
    chartNegative: Color(0xFFFF6B57),
    chartNeutral: Color(0xFFB0B0AE),
  );

  @override
  AppFinanceColors copyWith({
    Color? positive,
    Color? positiveSurface,
    Color? negative,
    Color? negativeSurface,
    Color? neutral,
    Color? neutralSurface,
    Color? success,
    Color? successSurface,
    Color? warning,
    Color? warningSurface,
    Color? chartPositive,
    Color? chartNegative,
    Color? chartNeutral,
  }) {
    return AppFinanceColors(
      positive: positive ?? this.positive,
      positiveSurface: positiveSurface ?? this.positiveSurface,
      negative: negative ?? this.negative,
      negativeSurface: negativeSurface ?? this.negativeSurface,
      neutral: neutral ?? this.neutral,
      neutralSurface: neutralSurface ?? this.neutralSurface,
      success: success ?? this.success,
      successSurface: successSurface ?? this.successSurface,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      chartPositive: chartPositive ?? this.chartPositive,
      chartNegative: chartNegative ?? this.chartNegative,
      chartNeutral: chartNeutral ?? this.chartNeutral,
    );
  }

  @override
  AppFinanceColors lerp(ThemeExtension<AppFinanceColors>? other, double t) {
    if (other is! AppFinanceColors) return this;
    return AppFinanceColors(
      positive: Color.lerp(positive, other.positive, t)!,
      positiveSurface: Color.lerp(positiveSurface, other.positiveSurface, t)!,
      negative: Color.lerp(negative, other.negative, t)!,
      negativeSurface: Color.lerp(negativeSurface, other.negativeSurface, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      neutralSurface: Color.lerp(neutralSurface, other.neutralSurface, t)!,
      success: Color.lerp(success, other.success, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      chartPositive: Color.lerp(chartPositive, other.chartPositive, t)!,
      chartNegative: Color.lerp(chartNegative, other.chartNegative, t)!,
      chartNeutral: Color.lerp(chartNeutral, other.chartNeutral, t)!,
    );
  }
}

/// Ergonomic accessor so call sites never write
/// `Theme.of(context).extension<AppFinanceColors>()!` directly.
extension AppThemeContext on BuildContext {
  AppFinanceColors get financeColors =>
      Theme.of(this).extension<AppFinanceColors>()!;
}

ThemeData _buildTheme({
  required Brightness brightness,
  required AppFinanceColors financeColors,
}) {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    brightness: brightness,
    // Light only: this dark red on a dark surface is ~2.8:1, so the dark
    // scheme keeps Material's own tonal error (a light red that reads).
    error: brightness == Brightness.light ? AppColors.error : null,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: colorScheme);
  return ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    textTheme: _textThemeFor(base.textTheme),
    // Android pages follow the system predictive Back gesture (the previous
    // page peeks in as the user swipes); iOS keeps its native transition.
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    scaffoldBackgroundColor: colorScheme.surface,
    dividerColor: colorScheme.outlineVariant,
    appBarTheme: AppBarTheme(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: BorderSide(color: colorScheme.outlineVariant),
      ),
    ),
    cardTheme: CardThemeData(
      color: colorScheme.surface,
      surfaceTintColor: colorScheme.surfaceTint,
    ),
    dialogTheme: DialogThemeData(backgroundColor: colorScheme.surface),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colorScheme.surface,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: colorScheme.surface,
      indicatorColor: colorScheme.secondaryContainer,
    ),
    extensions: [financeColors],
  );
}

/// The app's Light Material theme, built from `AppColors` + `AppFinanceColors.light`.
ThemeData buildLightTheme() {
  return _buildTheme(
    brightness: Brightness.light,
    financeColors: AppFinanceColors.light,
  );
}

/// The app's Dark Material theme, built from `AppColors` + `AppFinanceColors.dark`.
ThemeData buildDarkTheme() {
  return _buildTheme(
    brightness: Brightness.dark,
    financeColors: AppFinanceColors.dark,
  );
}
