import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:gdjeides_mobile/utils/util.dart';

class Api {
  static String baseUrl = const String.fromEnvironment("baseUrl", defaultValue: "http://10.0.2.2:5285/api/");

  static Map<String, String> headers([Map<String, String>? extra]) {
    final h = <String, String>{"Content-Type": "application/json"};
    if (Authorization.token != null) h["Authorization"] = "Bearer ${Authorization.token}";
    if (extra != null) h.addAll(extra);
    return h;
  }

  static Future<dynamic> get(String path, [Map<String, dynamic>? query]) async {
    var url = "$baseUrl$path";
    if (query != null && query.isNotEmpty) url = "$url?${_qs(query)}";
    final r = await http.get(Uri.parse(url), headers: headers());
    return _handle(r);
  }

  static Future<dynamic> post(String path, [dynamic body]) async {
    final r = await http.post(Uri.parse("$baseUrl$path"), headers: headers(), body: body == null ? null : jsonEncode(body));
    return _handle(r);
  }

  static Future<dynamic> put(String path, [dynamic body]) async {
    final r = await http.put(Uri.parse("$baseUrl$path"), headers: headers(), body: body == null ? null : jsonEncode(body));
    return _handle(r);
  }

  static Future<dynamic> delete(String path) async {
    final r = await http.delete(Uri.parse("$baseUrl$path"), headers: headers());
    return _handle(r);
  }

  static dynamic _handle(http.Response r) {
    if (r.statusCode < 299) {
      if (r.body.isEmpty) return null;
      return jsonDecode(r.body);
    }
    if (r.statusCode == 401) throw Exception("Niste prijavljeni");
    try {
      final data = jsonDecode(r.body);
      if (data is Map) {
        if (data.containsKey('errors')) {
          final msgs = (data['errors'] as Map).values.expand((e) => e).join("\n");
          throw Exception(msgs);
        }
        if (data['message'] != null) throw Exception(data['message']);
        if (data['title'] != null) throw Exception(data['title']);
      }
    } catch (e) { if (e is Exception) rethrow; }
    throw Exception("Greška u komunikaciji");
  }

  static String _qs(Map<String, dynamic> p) {
    final parts = <String>[];
    p.forEach((k, v) {
      if (v == null) return;
      if (v is DateTime) parts.add("$k=${v.toIso8601String()}");
      else parts.add("$k=${Uri.encodeComponent(v.toString())}");
    });
    return parts.join("&");
  }
}

class AppState extends ChangeNotifier {
  int unreadNotifications = 0;
  void setUnread(int n) { unreadNotifications = n; notifyListeners(); }
}
