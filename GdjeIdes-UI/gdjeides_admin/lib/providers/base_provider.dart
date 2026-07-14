import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:gdjeides_admin/models/search_result.dart';
import 'package:gdjeides_admin/utils/util.dart';

abstract class BaseProvider<T> with ChangeNotifier {
  static String? _baseUrl;
  String _endpoint = "";

  String get baseUrl => _baseUrl!;
  String get fullUrl => "$_baseUrl$_endpoint";

  BaseProvider(String endpoint) {
    _endpoint = endpoint;
    _baseUrl = const String.fromEnvironment(
      "baseUrl",
      defaultValue: "http://localhost:5285/api/",
    );
  }

  Future<SearchResult<T>> get({dynamic filter}) async {
    var url = "$_baseUrl$_endpoint";
    if (filter != null) {
      var qs = getQueryString(filter);
      if (qs.isNotEmpty) url = "$url?$qs";
    }
    var response = await http.get(Uri.parse(url), headers: createHeaders());
    if (_isValid(response)) {
      var data = jsonDecode(response.body);
      var result = SearchResult<T>();
      result.count = data['count'] ?? 0;
      for (var item in (data['results'] ?? [])) {
        result.result.add(fromJson(item));
      }
      return result;
    }
    throw Exception("Unknown error");
  }

  Future<T> getById(int id) async {
    var response = await http.get(Uri.parse("$_baseUrl$_endpoint/$id"), headers: createHeaders());
    if (_isValid(response)) return fromJson(jsonDecode(response.body));
    throw Exception("Unknown error");
  }

  Future<T> insert(dynamic request) async {
    var response = await http.post(
      Uri.parse("$_baseUrl$_endpoint"),
      headers: createHeaders(),
      body: jsonEncode(request),
    );
    if (_isValid(response)) return fromJson(jsonDecode(response.body));
    throw Exception("Unknown error");
  }

  Future<T> update(int id, dynamic request) async {
    var response = await http.put(
      Uri.parse("$_baseUrl$_endpoint/$id"),
      headers: createHeaders(),
      body: jsonEncode(request),
    );
    if (_isValid(response)) return fromJson(jsonDecode(response.body));
    throw Exception("Unknown error");
  }

  Future<T> delete(int id) async {
    var response = await http.delete(Uri.parse("$_baseUrl$_endpoint/$id"), headers: createHeaders());
    if (_isValid(response)) return fromJson(jsonDecode(response.body));
    throw Exception("Unknown error");
  }

  T fromJson(data) {
    throw Exception("Method not implemented");
  }

  bool _isValid(Response response) {
    if (response.statusCode < 299) return true;
    if (response.statusCode == 401) throw Exception("Unauthorized");

    try {
      var data = jsonDecode(response.body);
      if (data is Map) {
        if (data.containsKey('errors')) {
          var msgs = (data['errors'] as Map).values.expand((e) => e).join("\n");
          throw Exception(msgs);
        }
        if (data.containsKey('message')) throw Exception(data['message']);
        if (data.containsKey('title')) throw Exception(data['title']);
      }
      throw Exception(response.body);
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Greška u komunikaciji sa serverom");
    }
  }

  Map<String, String> createHeaders() {
    final headers = <String, String>{
      "Content-Type": "application/json",
    };
    if (Authorization.token != null) {
      headers["Authorization"] = "Bearer ${Authorization.token}";
    }
    return headers;
  }

  String getQueryString(Map params, {String prefix = '&', bool inRecursion = false}) {
    String query = '';
    params.forEach((key, value) {
      if (value == null) return;
      if (inRecursion) {
        if (key is int) {
          key = '[$key]';
        } else {
          key = '.$key';
        }
      }
      if (value is String || value is int || value is double || value is bool) {
        var encoded = value;
        if (value is String) encoded = Uri.encodeComponent(value);
        query += '$prefix$key=$encoded';
      } else if (value is DateTime) {
        query += '$prefix$key=${value.toIso8601String()}';
      } else if (value is List || value is Map) {
        if (value is List) value = value.asMap();
        value.forEach((k, v) {
          query += getQueryString({k: v}, prefix: '$prefix$key', inRecursion: true);
        });
      }
    });
    return query.startsWith('&') ? query.substring(1) : query;
  }
}
