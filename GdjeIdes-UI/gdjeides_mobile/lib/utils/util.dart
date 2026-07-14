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
  static bool get isAuthenticated => token != null && (expiresAt?.isAfter(DateTime.now()) ?? false);
  static void clear() {
    token = null; expiresAt = null; id = null; username = null; fullName = null; email = null; roles = [];
  }
}

class AppColors {
  static const Color scaffoldBg = Color(0xFFF6F7FA);
  static const Color cardBg = Colors.white;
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
  static const Color teal = Color(0xFF14B8A6);
  static const Color tealBg = Color(0xFFCCFBF1);
  static const Color pink = Color(0xFFEC4899);
  static const Color pinkBg = Color(0xFFFCE7F3);
  static const Color amber = Color(0xFFF59E0B);

  // Pastel placeholder colors for poster cards (dizajn koristi striped pasteli)
  static const List<Color> posterColors = [
    Color(0xFF0F1115),
    Color(0xFFFCD9D5),
    Color(0xFFEEEAFF),
    Color(0xFFCCFBF1),
    Color(0xFFE5E7EB),
    Color(0xFFFCE7F3),
  ];
}

class Formatters {
  static final _money = NumberFormat.decimalPattern('bs');
  static final _date = DateFormat('dd.MM.yyyy', 'bs');
  static final _dateShort = DateFormat('dd. MMM', 'bs');
  static final _day = DateFormat('EEEE, d. MMMM yyyy', 'bs');
  static final _time = DateFormat('HH:mm');

  static String money(num value) => "${_money.format(value)} KM";
  static String moneyShort(num value) => value >= 1000 ? "${_money.format(value)} KM" : "${value.toStringAsFixed(0)} KM";
  static String date(DateTime dt) => _date.format(dt);
  static String dateShort(DateTime dt) => _dateShort.format(dt);
  static String dayLong(DateTime dt) => _day.format(dt);
  static String time(String hms) {
    try {
      final parts = hms.split(":");
      return "${parts[0]}:${parts[1]}";
    } catch (_) { return hms; }
  }
  static String fromNow(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return "Sad";
    if (diff.inMinutes < 60) return "Prije ${diff.inMinutes} min";
    if (diff.inHours < 24) return "Prije ${diff.inHours} h";
    if (diff.inDays < 7) return "Prije ${diff.inDays} d";
    return _date.format(dt);
  }
  static String relativeDay(DateTime dt) {
    final today = DateTime.now();
    final d = DateTime(dt.year, dt.month, dt.day);
    final t = DateTime(today.year, today.month, today.day);
    final diff = d.difference(t).inDays;
    if (diff == 0) return "Danas";
    if (diff == 1) return "Sutra";
    if (diff > 1 && diff <= 7) return "ZA $diff DANA";
    if (diff < 0 && diff >= -1) return "Jučer";
    return _dateShort.format(dt).toUpperCase();
  }
}
