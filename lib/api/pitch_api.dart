import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/models.dart';
import '../utils/format.dart';
import 'api_exception.dart';

typedef TokenProvider = Future<String?> Function();

class PitchApi {
  PitchApi({required this.baseUrl, required this.getToken, http.Client? client})
      : _client = client ?? http.Client();

  /// Long enough for the free server to wake up.
  static const _timeout = Duration(seconds: 90);

  final String baseUrl;
  final TokenProvider getToken;
  final http.Client _client;

  Future<UserProfile> getMe() async => UserProfile.fromJson(await _send('GET', '/me'));

  Future<UserProfile> createProfile(String fullName) async =>
      UserProfile.fromJson(await _send('POST', '/me', body: {'full_name': fullName}));

  Future<UserProfile> updateName(String fullName) async =>
      UserProfile.fromJson(await _send('PATCH', '/me', body: {'full_name': fullName}));

  Future<List<Area>> getAreas() async => _list(await _send('GET', '/areas'), Area.fromJson);

  Future<List<Game>> getGames({DateTime? night, int? areaId, int? fieldId}) async => _list(
        await _send('GET', '/games', query: {
          if (night != null) 'night_date': apiDate(night),
          if (areaId != null) 'area_id': '$areaId',
          if (fieldId != null) 'field_id': '$fieldId',
        }),
        Game.fromJson,
      );

  Future<Game> getGame(int id) async => Game.fromJson(await _send('GET', '/games/$id'));

  Future<Game> register(int gameId) async =>
      Game.fromJson(await _send('POST', '/games/$gameId/register'));

  Future<void> cancelRegistration(int gameId) => _send('DELETE', '/games/$gameId/register');

  Future<List<FieldSummary>> getFields({int? areaId}) async => _list(
        await _send('GET', '/fields', query: {if (areaId != null) 'area_id': '$areaId'}),
        FieldSummary.fromJson,
      );

  Future<FieldDetails> getField(int id) async =>
      FieldDetails.fromJson(await _send('GET', '/fields/$id'));

  Future<void> setFavorite(int fieldId, {required bool favorite}) =>
      _send(favorite ? 'POST' : 'DELETE', '/me/favorites/$fieldId');

  Future<List<MyRegistration>> getMyRegistrations({required bool upcoming}) async => _list(
        await _send('GET', '/me/registrations', query: {'when': upcoming ? 'upcoming' : 'past'}),
        MyRegistration.fromJson,
      );

  List<T> _list<T>(dynamic json, T Function(Map<String, dynamic>) fromJson) =>
      [for (final item in json as List) fromJson(item as Map<String, dynamic>)];

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String> query = const {},
    Map<String, Object?>? body,
  }) async {
    final uri = Uri.parse('$baseUrl$path')
        .replace(queryParameters: query.isEmpty ? null : query);
    final request = http.Request(method, uri);

    final token = await getToken();
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _client.send(request).then(http.Response.fromStream).timeout(_timeout);
    } on TimeoutException {
      throw ApiException.offline;
    } on http.ClientException {
      throw ApiException.offline;
    }

    final json = _decode(response);
    if (response.statusCode >= 400) {
      throw ApiException.fromResponse(
        response.statusCode,
        json is Map<String, dynamic> ? json['detail'] : null,
      );
    }
    return json;
  }

  dynamic _decode(http.Response response) {
    if (response.bodyBytes.isEmpty) return null;
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      if (response.statusCode >= 400) return null;
      throw ApiException.fromResponse(response.statusCode, null);
    }
  }
}
