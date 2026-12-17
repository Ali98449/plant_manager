import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/plant.dart';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// All data access lives here. Widgets never call http directly.
class PlantRepository {
  PlantRepository({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? _defaultBaseUrl();

  final http.Client _client;
  final String _baseUrl;

  /// Put a hosted API address here (e.g. mockapi.io), without /plants.
  /// Leave it empty to use the local server.
  static const _hostedUrl = '';

  static const _headers = {'Content-Type': 'application/json'};
  static const _timeout = Duration(seconds: 8);

  static String _defaultBaseUrl() {
    const fromEnv = String.fromEnvironment('API_URL');
    if (fromEnv.isNotEmpty) return fromEnv;
    if (_hostedUrl.isNotEmpty) return _hostedUrl;
    // The Android emulator reaches the computer through 10.0.2.2.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  Uri _uri([String? id]) => Uri.parse(
        id == null ? '$_baseUrl/plants' : '$_baseUrl/plants/$id',
      );

  Future<List<Plant>> getAll() async {
    final response = await _send(() => _client.get(_uri()), 200);
    final data = jsonDecode(utf8.decode(response.bodyBytes)) as List;
    return data
        .map((item) => Plant.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Plant> getOne(String id) async {
    final response = await _send(() => _client.get(_uri(id)), 200);
    return _decodePlant(response);
  }

  Future<Plant> create(Plant plant) async {
    final response = await _send(
      () => _client.post(_uri(),
          headers: _headers, body: jsonEncode(plant.toJson())),
      201,
    );
    return _decodePlant(response);
  }

  Future<Plant> update(Plant plant) async {
    final response = await _send(
      () => _client.put(_uri(plant.id!),
          headers: _headers, body: jsonEncode(plant.toJson())),
      200,
    );
    return _decodePlant(response);
  }

  Future<void> delete(String id) async {
    // Our server answers 204; mockapi.io answers 200.
    await _send(() => _client.delete(_uri(id)), 204, also: 200);
  }

  // utf8.decode keeps Arabic text readable.
  Plant _decodePlant(http.Response response) => Plant.fromJson(
        jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>,
      );

  Future<http.Response> _send(
    Future<http.Response> Function() request,
    int expected, {
    int? also,
  }) async {
    final http.Response response;
    try {
      response = await request().timeout(_timeout);
    } on TimeoutException {
      throw ApiException('The server took too long to respond.');
    } catch (_) {
      throw ApiException('Could not connect to the server.');
    }
    if (response.statusCode != expected && response.statusCode != also) {
      throw ApiException('Request failed (code ${response.statusCode}).');
    }
    return response;
  }
}
