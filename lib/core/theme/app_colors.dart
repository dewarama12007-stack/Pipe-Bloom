import 'package:flutter/material.dart';

/// Design-system color tokens for Pipe Bloom.
///
/// Combines pastel garden hues, translucent Liquid Glass surfaces (0.12–0.25
/// white opacity), and high-contrast deep teal typography for legibility.
abstract final class AppColors {
  /// Pastel mint backdrop tone (`#CFF5E7`).
  static const Color mint = Color(0xFFCFF5E7);

  /// Pastel sky backdrop tone (`#BFE8FF`).
  static const Color sky = Color(0xFFBFE8FF);

  /// Pastel lavender backdrop tone (`#E4D9FF`).
  static const Color lavender = Color(0xFFE4D9FF);

  /// Vivid flowing water accent (`#4FC3F7`).
  static const Color waterAqua = Color(0xFF4FC3F7);

  /// Blooming flower petal accent (`#FF7AA2`).
  static const Color blossomPink = Color(0xFFFF7AA2);

  /// Stem, leaf, and positive feedback green (`#6FD36B`).
  static const Color leafGreen = Color(0xFF6FD36B);

  /// Warm brass accent for valve, source, and stars (`#E8B96A`).
  static const Color brass = Color(0xFFE8B96A);

  /// Primary ink and high-legibility foreground (`#12414F`).
  static const Color deepTeal = Color(0xFF12414F);

  /// Secondary readable ink over glass surfaces (`#12414F` at 80% opacity).
  static const Color deepTealMuted = Color(0xCC12414F);

  /// Disabled text and icon ink (`#12414F` at 40% opacity).
  static const Color deepTealDisabled = Color(0x6612414F);

  /// Pure white highlight tone.
  static const Color pureWhite = Color(0xFFFFFFFF);

  /// Transparent color token.
  static const Color transparent = Color(0x00000000);

  // ---------------------------------------------------------------------------
  // Liquid Glass surface tokens (0.12–0.25 translucent white range)
  // ---------------------------------------------------------------------------

  /// Luminous upper glass fill (25% white).
  static const Color glassFillHigh = Color(0x40FFFFFF);

  /// Standard Liquid Glass panel fill (20% white).
  static const Color glassFill = Color(0x33FFFFFF);

  /// Subtle lower glass fill (13% white).
  static const Color glassFillLow = Color(0x21FFFFFF);

  /// Pressed glass highlight fill (30% white).
  static const Color glassFillPressed = Color(0x4DFFFFFF);

  /// Disabled glass fill (10% white).
  static const Color glassFillDisabled = Color(0x1AFFFFFF);

  /// Crisp 1px luminous specular rim border (70% white).
  static const Color glassBorder = Color(0xB3FFFFFF);

  /// Softer rim border for secondary/disabled surfaces (40% white).
  static const Color glassBorderSubtle = Color(0x66FFFFFF);

  /// Soft white inner glow radiating from top-left edge (34% white).
  static const Color glassInnerGlow = Color(0x57FFFFFF);

  /// Subtle bright top-edge specular sheen (62% white).
  static const Color glassTopHighlight = Color(0x9EFFFFFF);

  // ---------------------------------------------------------------------------
  // Primary aqua glass button tokens (WCAG AA contrast with deepTeal text)
  // ---------------------------------------------------------------------------

  /// Upper luminous aqua stop for primary buttons.
  static const Color aquaButtonTop = Color(0xFF7AD9FF);

  /// Lower aqua stop for primary buttons.
  static const Color aquaButtonBottom = Color(0xFF42BEF5);

  /// Pressed primary button aqua stop.
  static const Color aquaButtonPressed = Color(0xFF33B2EC);

  /// Disabled primary button frosted aqua fill.
  static const Color aquaButtonDisabled = Color(0x4D4FC3F7);

  /// Luminous cyan specular border for primary buttons.
  static const Color aquaBorder = Color(0xD9B5ECFF);

  /// Ambient aqua glow shadow beneath primary buttons.
  static const Color aquaGlow = Color(0x7A4FC3F7);

  // ---------------------------------------------------------------------------
  // Ambient garden background & scrim tokens
  // ---------------------------------------------------------------------------

  /// Soft blurred leaf tint in garden green.
  static const Color gardenLeafGreen = Color(0x3D6FD36B);

  /// Soft blurred leaf tint in water aqua.
  static const Color gardenLeafAqua = Color(0x384FC3F7);

  /// Whisper-soft blossom petal glow in background.
  static const Color gardenLeafBlossom = Color(0x2EFF7AA2);

  /// Translucent floating water droplet fill.
  static const Color dropletFill = Color(0x52FFFFFF);

  /// Specular highlight dot on floating droplets.
  static const Color dropletHighlight = Color(0xBDFFFFFF);

  /// Ambient cool shadow cast beneath floating glass containers.
  static const Color glassShadow = Color(0x1F12414F);

  /// Tight contact shadow beneath floating surfaces.
  static const Color glassShadowClose = Color(0x1212414F);

  /// Modal dialog backdrop scrim.
  static const Color dialogScrim = Color(0x4712414F);

  // ---------------------------------------------------------------------------
  // Solid glossy gameplay board, pipe, water, and flower tokens
  // ---------------------------------------------------------------------------

  /// Recessed square tile cell fill inside the Liquid Glass tray.
  static const Color tileSlotFill = Color(0x1F12414F);

  /// Slightly warmer recessed fill for locked anchor tiles.
  static const Color tileSlotLockedFill = Color(0x2EE8B96A);

  /// Subtle recessed slot rim border.
  static const Color tileSlotBorder = Color(0x57FFFFFF);

  /// Empty soil tile subtle center pebble accent.
  static const Color emptyTileAccent = Color(0x2612414F);

  /// Highlighted ceramic pipe top sheen.
  static const Color pipeCeramicLight = Color(0xFFF6FCFF);

  /// Main solid ceramic pipe body color.
  static const Color pipeCeramicMid = Color(0xFFD2E4EC);

  /// Shaded ceramic pipe underside.
  static const Color pipeCeramicShadow = Color(0xFF93B1BE);

  /// Polished brass specular highlight for joints, collars, and source valve.
  static const Color pipeBrassLight = Color(0xFFF9DE9F);

  /// Deep brass bevel shadow.
  static const Color pipeBrassDark = Color(0xFFB48135);

  /// Bright core highlight inside flowing water pipes.
  static const Color waterCore = Color(0xFF9CE8FF);

  /// Rich deep aqua edge for flowing water stream.
  static const Color waterDeep = Color(0xFF1A9BE0);

  /// Luminous aqua glow halo emitted around connected water tiles.
  static const Color waterGlow = Color(0x804FC3F7);

  /// Botanical shading green for flower stems, calyx, and leaves.
  static const Color leafGreenDark = Color(0xFF3E9C43);

  /// Closed un-watered flower bud pink.
  static const Color blossomBud = Color(0xFFDE6489);

  /// Glossy inner highlight on bloomed flower petals.
  static const Color blossomPetalLight = Color(0xFFFFB5CB);

  /// Warm golden pollen center of a bloomed flower.
  static const Color blossomCenter = Color(0xFFFFE27A);

  /// Unfilled star track color in star meter and victory dialog.
  static const Color starInactive = Color(0x3812414F);

  /// Soft translucent badge backing for locked pipe icon.
  static const Color lockBadgeFill = Color(0xD9FFF5DC);
}
