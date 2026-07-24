import 'package:flutter/material.dart';

/// Centralized Enterprise Color Palette & Token System
///
/// Follows strict design guidelines for light and dark enterprise interfaces.
class AppColors {
  // ── Light Theme Primary Palette ──────────────────────────────────────────
  static const Color primary = Color(0xFF2563EB); // Royal Blue
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFFDBEAFE);
  static const Color accent =
      Color.fromARGB(255, 255, 255, 255); // Warm Amber Gold

  // ── Light Surface & Backgrounds ─────────────────────────────────────────
  static const Color background = Color(0xFFF8FAFC); // Slate 50
  static const Color surface = Color(0xFFFFFFFF);
  static const Color secondarySurface = Color(0xFFF1F5F9); // Slate 100
  static const Color tertiarySurface = Color(0xFFE2E8F0); // Slate 200

  // ── Light Borders & Dividers ────────────────────────────────────────────
  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFCBD5E1);

  // ── Light Typography ───────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFF0F172A); // Slate 900
  static const Color textSecondary = Color(0xFF64748B); // Slate 500
  static const Color textDisabled = Color(0xFF94A3B8); // Slate 400
  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textLight = Color(0xFFFFFFFF);

  // ── Dark Theme Tokens ──────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF0F172A); // Slate 900
  static const Color darkSurface = Color(0xFF1E293B); // Slate 800
  static const Color darkSecondarySurface = Color(0xFF334155); // Slate 700
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkDivider = Color(0xFF475569);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);

  // ── Semantic Status Colors ─────────────────────────────────────────────
  static const Color success = Color(0xFF16A34A);
  static const Color successBackground = Color(0xFFDCFCE7);
  static const Color successText = Color(0xFF15803D);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBackground = Color(0xFFFEF3C7);
  static const Color warningText = Color(0xFFB45309);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBackground = Color(0xFFFEE2E2);
  static const Color dangerText = Color(0xFFB91C1C);
  static const Color error = Color(0xFFDC2626);

  static const Color info = Color(0xFF0EA5E9);
  static const Color infoBackground = Color(0xFFE0F2FE);
  static const Color infoText = Color(0xFF0369A1);

  // ── Status Badge Chips ─────────────────────────────────────────────────
  static const Color statusApproved = Color(0xFF16A34A);
  static const Color statusPending = Color(0xFFF59E0B);
  static const Color statusRejected = Color(0xFFDC2626);
  static const Color statusDraft = Color(0xFF64748B);
  static const Color statusActive = Color(0xFF2563EB);
  static const Color statusInactive = Color(0xFF94A3B8);

  // ── Chart Palette ──────────────────────────────────────────────────────
  static const Color chartGold = Color(0xFFD97706);
  static const Color chartSapphire = Color(0xFF2563EB);
  static const Color chartEmerald = Color(0xFF16A34A);
  static const Color chartCoral = Color(0xFFEA580C);
  static const Color chartPurple = Color(0xFF9333EA);
  static const Color chartSlate = Color(0xFF475569);

  // ── Focus & Overlay ────────────────────────────────────────────────────
  static const Color overlay = Color(0x660F172A); // 40% opacity Slate 900
  static const Color focusRing = Color(0x4D2563EB); // 30% opacity Primary

  // ── Shadows ────────────────────────────────────────────────────────────
  static const BoxShadow subtleShadow = BoxShadow(
    color: Color(0x0F000000),
    blurRadius: 12,
    offset: Offset(0, 4),
  );

  // ── Icon Colors ────────────────────────────────────────────────────────
  static const Color iconPrimary = Color(0xFF475569);
  static const Color iconSecondary = Color(0xFF94A3B8);
}
