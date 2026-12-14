/// 8pt-grid spacing scale, corner radii, blur, and sizing tokens for Pipe Bloom.
abstract final class AppSpacing {
  // ---------------------------------------------------------------------------
  // Spacing scale (8pt grid + 4pt micro step)
  // ---------------------------------------------------------------------------

  /// Micro half-step (`4`).
  static const double xxs = 4;

  /// 1x grid unit (`8`).
  static const double xs = 8;

  /// 1.5x compact gap (`12`).
  static const double sm = 12;

  /// 2x standard padding/gap (`16`).
  static const double md = 16;

  /// 3x section spacing (`24`).
  static const double lg = 24;

  /// 4x generous spacing (`32`).
  static const double xl = 32;

  /// 6x hero spacing (`48`).
  static const double xxl = 48;

  // ---------------------------------------------------------------------------
  // Corner radii
  // ---------------------------------------------------------------------------

  /// Radius for large Liquid Glass panels, cards, and dialogs (`28`).
  static const double radiusPanel = 28;

  /// Radius for Liquid Glass buttons and top bars (`20`).
  static const double radiusButton = 20;

  /// Radius for puzzle board tiles and compact chips (`16`).
  static const double radiusTile = 16;

  /// Full pill/circle radius (`999`).
  static const double radiusPill = 999;

  // ---------------------------------------------------------------------------
  // Borders, blur, and touch target sizing
  // ---------------------------------------------------------------------------

  /// Crisp 1px luminous glass edge width (`1`).
  static const double borderThin = 1;

  /// Accent border stroke width (`1.5`).
  static const double borderMedium = 1.5;

  /// Backdrop blur sigma for large Liquid Glass containers (`16`).
  static const double glassBlurSigma = 16;

  /// Minimum interactive touch target per Material/Android guidelines (`48`).
  static const double minTouchTarget = 48;

  /// Standard Liquid Glass button height (`52`).
  static const double buttonHeight = 52;

  /// Circular `GlassIconButton` diameter (`48`).
  static const double iconButtonSize = 48;

  /// Floating `GlassTopBar` height (`64`).
  static const double topBarHeight = 64;

  /// Compact icon size (`20`).
  static const double iconSm = 20;

  /// Standard icon size (`24`).
  static const double iconMd = 24;

  /// Large emblem icon size (`48`).
  static const double iconLg = 48;

  /// Swatch tile height in design gallery (`48`).
  static const double swatchHeight = 48;

  /// Maximum comfortable content width on tablets/wide screens (`440`).
  static const double maxContentWidth = 440;

  /// Maximum width for `GlassDialog` modals (`360`).
  static const double dialogMaxWidth = 360;

  // ---------------------------------------------------------------------------
  // Motion tokens
  // ---------------------------------------------------------------------------

  /// Pressed scale factor for `GlassButton` (`0.96`).
  static const double buttonPressScale = 0.96;

  /// Pressed scale factor for circular `GlassIconButton` (`0.92`).
  static const double iconButtonPressScale = 0.92;

  /// Press animation duration.
  static const Duration pressDuration = Duration(milliseconds: 110);

  /// Dialog open/close transition duration.
  static const Duration dialogDuration = Duration(milliseconds: 220);

  /// Ambient background loop duration.
  static const Duration backgroundLoopDuration = Duration(seconds: 18);

  // ---------------------------------------------------------------------------
  // Gameplay sizing and animation tokens
  // ---------------------------------------------------------------------------

  /// Small icon size for HUD badges, stars, and lock pins (`16`).
  static const double iconXs = 16;

  /// Medium-large star icon size in win result dialog (`36`).
  static const double starDialogSize = 36;

  /// Small corner lock badge diameter on locked pipes (`18`).
  static const double lockBadgeSize = 18;

  /// Pipe rotation animation duration (`180ms` with `Curves.easeOutBack`).
  static const Duration tileRotateDuration = Duration(milliseconds: 180);

  /// Locked tile horizontal shake feedback duration.
  static const Duration lockedShakeDuration = Duration(milliseconds: 280);

  /// Per-tile water fill animation duration once the wave arrives.
  static const Duration waterFillDuration = Duration(milliseconds: 220);

  /// Stagger delay in milliseconds per BFS hop along newly connected pipes.
  static const int waterStaggerStepMs = 52;

  /// Maximum stagger cap in milliseconds so large 7x7 waves feel snappy.
  static const int waterStaggerMaxMs = 420;

  /// Flower bloom scale-and-petal-open animation duration.
  static const Duration flowerBloomDuration = Duration(milliseconds: 360);

  /// Celebration petal shower duration before presenting the win result dialog.
  static const Duration celebrationDelay = Duration(milliseconds: 850);

  /// Total petal particle overlay lifetime.
  static const Duration celebrationDuration = Duration(milliseconds: 1800);

  /// Smooth page transition forward duration.
  static const Duration pageTransitionDuration = Duration(milliseconds: 240);

  /// Smooth page transition reverse duration.
  static const Duration pageReverseDuration = Duration(milliseconds: 200);

  /// Initial scale factor for incoming fade+scale page transitions (`0.96`).
  static const double pageTransitionScale = 0.96;

  /// Staggered star pop animation duration in the win result dialog.
  static const Duration starPopDuration = Duration(milliseconds: 700);

  /// Logo petal emblem diameter on the Main Menu (`88`).
  static const double logoEmblemSize = 88;
}
