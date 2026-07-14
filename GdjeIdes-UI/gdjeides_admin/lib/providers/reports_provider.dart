import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:gdjeides_admin/models/reports.dart';
import 'package:gdjeides_admin/utils/util.dart';

class ReportsProvider extends ChangeNotifier {
  static final _base = const String.fromEnvironment("baseUrl", defaultValue: "http://localhost:5285/api/");

  Map<String, String> _h() => {
        "Content-Type": "application/json",
        if (Authorization.token != null) "Authorization": "Bearer ${Authorization.token}",
      };

  Future<DashboardStats> getDashboard() async {
    final r = await http.get(Uri.parse("${_base}reports/dashboard"), headers: _h());
    if (r.statusCode < 299) return DashboardStats.fromJson(jsonDecode(r.body));
    throw Exception("Ne mogu učitati dashboard");
  }

  Future<ProdajaReport> getProdaja({DateTime? od, DateTime? doDt}) async {
    var url = "${_base}reports/prodaja";
    final params = <String>[];
    if (od != null) params.add("datumOd=${od.toIso8601String()}");
    if (doDt != null) params.add("datumDo=${doDt.toIso8601String()}");
    if (params.isNotEmpty) url = "$url?${params.join('&')}";
    final r = await http.get(Uri.parse(url), headers: _h());
    if (r.statusCode < 299) return ProdajaReport.fromJson(jsonDecode(r.body));
    throw Exception("Ne mogu učitati prodaju");
  }

  Future<KorisniciReport> getKorisnici() async {
    final r = await http.get(Uri.parse("${_base}reports/korisnici"), headers: _h());
    if (r.statusCode < 299) return KorisniciReport.fromJson(jsonDecode(r.body));
    throw Exception("Ne mogu učitati");
  }

  Future<DogadjajiReport> getDogadjaji() async {
    final r = await http.get(Uri.parse("${_base}reports/dogadjaji"), headers: _h());
    if (r.statusCode < 299) return DogadjajiReport.fromJson(jsonDecode(r.body));
    throw Exception("Ne mogu učitati");
  }

  String pdfDashboardUrl() => "${_base}reports/export/pdf/dashboard";
  String pdfProdajaUrl() => "${_base}reports/export/pdf/prodaja";
  String csvProdajaUrl() => "${_base}reports/export/csv/prodaja";
  String csvKorisniciUrl() => "${_base}reports/export/csv/korisnici";
  String csvDogadjajiUrl() => "${_base}reports/export/csv/dogadjaji";
}
