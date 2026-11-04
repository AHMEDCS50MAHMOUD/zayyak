import 'package:flutter/material.dart';

/// Zayyak premium fashion colour palette.
/// One place to touch when the brand refreshes.
abstract final class AppColors {
  // ---- backgrounds ----
  static const cream   = Color(0xFFF5F1E9);
  static const white   = Color(0xFFFFFFFF);
  static const surface = Color(0xFFFAF8F4);

  // ---- text ----
  static const charcoal    = Color(0xFF242321);
  static const mutedText   = Color(0xFF7A7673);
  static const lightText   = Color(0xFFB0ABA6);

  // ---- accent ----
  static const taupe       = Color(0xFFA18D77);
  static const taupeLight  = Color(0xFFD4C4B0);
  static const taupeDark   = Color(0xFF7A6855);

  // ---- status ----
  static const success = Color(0xFF4A7C59);
  static const error   = Color(0xFFC0392B);
  static const warning = Color(0xFFD4874A);
  static const info    = Color(0xFF4A6C8C);

  // ---- order-status colours ----
  static const statusPending   = Color(0xFFD4874A);
  static const statusConfirmed = Color(0xFF4A6C8C);
  static const statusShipped   = Color(0xFF7A5C8C);
  static const statusDelivered = Color(0xFF4A7C59);
  static const statusCancelled = Color(0xFFC0392B);

  // ---- dark overlays ----
  static const darkSection = Color(0xFF1A1917);
  static const overlay40   = Color(0x66000000);
  static const overlay60   = Color(0x99000000);

  // ---- neutral borders / dividers ----
  static const divider  = Color(0xFFE8E4DC);
  static const border   = Color(0xFFD4CFC7);

  // ---- card background ----
  static const card = Color(0xFFFFFFFF);

  // ---- skeleton shimmer ----
  static const shimmerBase      = Color(0xFFECE8E0);
  static const shimmerHighlight = Color(0xFFF5F1E9);
}
