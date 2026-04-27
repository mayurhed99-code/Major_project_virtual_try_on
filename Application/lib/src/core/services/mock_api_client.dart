import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

class MockApiClient {
  MockApiClient(this._dio);

  final Dio _dio;
  final Map<String, Map<String, dynamic>> _cache = {};

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    final uri = Uri.parse(
      '${_dio.options.baseUrl}$path',
    ).replace(queryParameters: queryParameters);

    await Future<void>.delayed(
      Duration(milliseconds: 350 + (uri.toString().length % 250)),
    );

    switch (path) {
      case '/catalog':
        return _loadJson('assets/data/catalog.json');
      case '/profile':
        return _loadJson('assets/data/profile.json');
      default:
        throw UnsupportedError('No mock endpoint registered for $path');
    }
  }

  Future<Map<String, dynamic>> _loadJson(String assetPath) async {
    if (_cache.containsKey(assetPath)) {
      return _cache[assetPath]!;
    }

    final raw = await rootBundle.loadString(assetPath);
    final decoded = Map<String, dynamic>.from(
      jsonDecode(raw) as Map<String, dynamic>,
    );
    _cache[assetPath] = decoded;
    return decoded;
  }
}
