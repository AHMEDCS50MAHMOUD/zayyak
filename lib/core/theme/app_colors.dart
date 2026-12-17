import 'package:flutter/material.dart';

/// Zayyak brand colours.
///
/// Usage guide (share of the screen): 55% ivory / white, 25% photography,
/// 15% forest green, 5% gold.
///  - Forest green: primary actions, navigation, brand text and icons.
///  - Gold: subtle premium details only (thin rules, stars, banner accents).
///    It is NOT readable as text on ivory (2.2:1), so never use it for text
///    on a light background.
///  - Muted gray (#A6A69B) is for placeholders, disabled and decorative items
///    (2.2:1 on ivory); use [secondaryText] for readable secondary text.
abstract final class AppColors {
  // ---- brand palette ----
  static const forest = Color(0xFF123D32);
  static const ivory = Color(0xFFF7F4EC);
  static const gold = Color(0xFFC5A46D);
  static const charcoal = Color(0xFF252925);
  static const softBeige = Color(0xFFE9E5DC);
  static const mutedGray = Color(0xFFA6A69B);
  static const white = Color(0xFFFFFFFF);

  // ---- derived from the palette ----
  static const forestDark = Color(0xFF0C2B23);
  static const forestTint = Color(0xFFE7ECEB); // forest at ~10% on white
  static const secondaryText = Color(0xFF5F655C); // 5.5:1 on ivory
  static const surface = Color(0xFFFBFAF6); // inputs, chips, quiet panels
  static const border = Color(0xFFD8D4C9);

  // ---- semantic names for new code ----
  static const primary = forest;
  static const onPrimary = ivory;
  static const background = ivory;
  static const accent = gold;

  // ---- status ----
  static const success = Color(0xFF3F7D58);
  static const error = Color(0xFFB3382C);
  static const warning = Color(0xFFD4874A);
  static const info = Color(0xFF4A6C8C);
  static const plum = Color(0xFF7A5C8C); // secondary accent for dashboard tiles

  // ---- order status ----
  static const statusPending = Color(0xFFD4874A);
  static const statusConfirmed = Color(0xFF4A6C8C);
  static const statusShipped = Color(0xFF7A5C8C);
  static const statusDelivered = Color(0xFF3F7D58);
  static const statusCancelled = Color(0xFFB3382C);

  // ---- overlays ----
  static const overlay40 = Color(0x66000000);
  static const overlay60 = Color(0x99000000);

  // ---- legacy names ----
  // The screens still use these names; they now point at the brand palette so
  // the whole app picks up the new look without touching every file. New code
  // should prefer the brand / semantic names above.
  static const cream = ivory;
  static const mutedText = secondaryText;
  static const lightText = mutedGray;
  static const taupe = forest; // old brand accent -> forest green
  static const taupeLight = gold; // used on dark surfaces -> gold
  static const taupeDark = forestDark;
  static const divider = softBeige;
  static const darkSection = forest; // dashboard headers, hero blocks
  static const card = white;
  static const shimmerBase = softBeige;
  static const shimmerHighlight = ivory;
}
