import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Authorization {
  static String? token;
  static DateTime? expiresAt;
  static int? id;
  static String? username;
  static String? fullName;
  static String? email;
  static List<String> roles = [];

  static bool get isAdmin => roles.contains("Administrator");
  static bool get isAuthenticated => token != null && (expiresAt?.isAfter(DateTime.now()) ?? false);

  static void clear() {
    token = null;
    expiresAt = null;
    id = null;
    username = null;
    fullName = null;
    email = null;
    roles = [];
  }
}

class AppColors {
  static const Color scaffoldBg = Color(0xFFF4F5F7);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color sidebarBg = Color(0xFFFFFFFF);

  static const Color primary = Color(0xFF6E54FF);
  static const Color primaryDark = Color(0xFF5440D9);
  static const Color primaryLightBg = Color(0xFFEEEAFF);
  static const Color brandBlack = Color(0xFF0F1115);

  static const Color textDark = Color(0xFF0F1115);
  static const Color textMuted = Color(0xFF6B7280);
  static const Color textFaint = Color(0xFF9CA3AF);
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderLight = Color(0xFFF1F2F4);

  static const Color success = Color(0xFF22C55E);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFEF4444);
  static const Color dangerBg = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF6E54FF);
  static const Color infoBg = Color(0xFFEEEAFF);
  static const Color teal = Color(0xFF14B8A6);
  static const Color tealBg = Color(0xFFCCFBF1);
  static const Color pink = Color(0xFFEC4899);
  static const Color pinkBg = Color(0xFFFCE7F3);
  static const Color amber = Color(0xFFF59E0B);
}

enum NarudzbaStatus {
  pending("Pending", "Na čekanju", AppColors.warning, AppColors.warningBg),
  paid("Paid", "Plaćeno", AppColors.success, AppColors.successBg),
  refunded("Refunded", "Vraćeno", AppColors.pink, AppColors.pinkBg),
  cancelled("Cancelled", "Otkazano", AppColors.danger, AppColors.dangerBg);

  final String key;
  final String label;
  final Color color;
  final Color bg;
  const NarudzbaStatus(this.key, this.label, this.color, this.bg);

  static NarudzbaStatus fromString(String? value) =>
      NarudzbaStatus.values.firstWhere((s) => s.key == value, orElse: () => NarudzbaStatus.pending);
}

enum PrijavaStatus {
  pending("NaCekanju", "Na čekanju", AppColors.warning, AppColors.warningBg),
  approved("Odobreno", "Odobreno", AppColors.success, AppColors.successBg),
  rejected("Odbijeno", "Odbijeno", AppColors.danger, AppColors.dangerBg);

  final String key;
  final String label;
  final Color color;
  final Color bg;
  const PrijavaStatus(this.key, this.label, this.color, this.bg);

  static PrijavaStatus fromString(String? value) =>
      PrijavaStatus.values.firstWhere((s) => s.key == value, orElse: () => PrijavaStatus.pending);
}

class Formatters {
  static final _money = NumberFormat.decimalPattern('bs');
  static final _date = DateFormat('dd.MM.yyyy', 'bs');
  static final _dateTime = DateFormat('dd.MM.yyyy HH:mm', 'bs');

  static String money(num value, {String suffix = "KM"}) => "${_money.format(value)} $suffix";
  static String moneyShort(num value) {
    if (value >= 1000000) return "${(value / 1000000).toStringAsFixed(2)}M KM";
    if (value >= 1000) return "${_money.format(value)} KM";
    return "${value.toStringAsFixed(2)} KM";
  }
  static String date(DateTime? dt) => dt == null ? "—" : _date.format(dt);
  static String dateTime(DateTime? dt) => dt == null ? "—" : _dateTime.format(dt);
  static String number(num value) => _money.format(value);
}

class PageWidths {
  static const double sidebar = 240;
  static const double maxContent = 1400;
}
