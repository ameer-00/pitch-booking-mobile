import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pitch_booking_mobile/api/pitch_api.dart';
import 'package:pitch_booking_mobile/utils/format.dart';

/// Answers like the real API, from memory.
class FakeServer {
  FakeServer({this.hasProfile = true, this.role = 'player'});

  bool hasProfile;
  String role;
  String fullName = 'لاعب تجريبي';
  bool registered = false;

  /// When set, the next registration fails with this status and detail.
  (int, String)? registerError;

  final requests = <String>[];

  late final api = PitchApi(
    baseUrl: 'https://api.test',
    getToken: () async => 'token',
    client: MockClient(_handle),
  );

  /// 8 pm Jordan time, two nights from now, so it is always in the future.
  static DateTime get _start {
    final night = addDays(tonight(DateTime.now()), 2);
    return DateTime.utc(night.year, night.month, night.day, 17);
  }

  Map<String, Object?> _game(int id, int count, {bool mine = false, int hoursLater = 0}) {
    final start = _start.add(Duration(hours: hoursLater));
    return {
      'id': id,
      'field_id': 1,
      'field_name': 'ملعب القمة',
      'area': 'البارحة',
      'night_date': apiDate(_start),
      'starts_at': start.toIso8601String(),
      'ends_at': start.add(const Duration(minutes: 90)).toIso8601String(),
      'price_per_player': '2.500',
      'registered_count': count,
      'capacity': 12,
      'status': count == 12 ? 'full' : 'open',
      'is_registered': mine,
    };
  }

  Map<String, Object?> get _firstGame => _game(1, registered ? 8 : 7, mine: registered);

  Future<http.Response> _handle(http.Request request) async {
    final call = '${request.method} ${request.url.path}';
    requests.add('$call${request.url.hasQuery ? '?${request.url.query}' : ''}');

    switch (call) {
      case 'GET /me' when !hasProfile:
        return _json({'detail': 'Profile not completed'}, 404);
      case 'POST /me' || 'PATCH /me':
        hasProfile = true;
        fullName = (jsonDecode(request.body) as Map<String, dynamic>)['full_name'] as String;
        return _json(_profile);
      case 'GET /me':
        return _json(_profile);
      case 'GET /areas':
        return _json([
          {'id': 1, 'name': 'البارحة'},
          {'id': 2, 'name': 'الحصن'},
        ]);
      case 'GET /games':
        return _json([_firstGame, _game(2, 10, hoursLater: 2), _game(3, 12, hoursLater: 5)]);
      case 'GET /games/1':
        return _json(_firstGame);
      case 'POST /games/1/register':
        final error = registerError;
        if (error != null) return _json({'detail': error.$2}, error.$1);
        registered = true;
        return _json(_firstGame, 201);
      case 'DELETE /games/1/register':
        registered = false;
        return http.Response('', 204);
      case 'GET /fields':
        return _json([
          for (final (id, name) in [(1, 'ملعب القمة'), (2, 'ملعب الريان')])
            {
              'id': id,
              'name': name,
              'area': 'البارحة',
              'default_price': '2.500',
              'distance_km': null,
              'is_favorite': id == 1,
            },
        ]);
      case 'GET /fields/1':
        return _json({
          'id': 1,
          'name': 'ملعب القمة',
          'area': 'البارحة',
          'latitude': 32.55,
          'longitude': 35.85,
          'contact_phone': '+962790000000',
          'default_price': '2.500',
          'photos': <Object>[],
          'is_favorite': true,
        });
      case 'POST /me/favorites/2' || 'DELETE /me/favorites/1':
        return http.Response('', 204);
      case 'GET /me/registrations':
        return _json([
          if (registered)
            {
              'registration_id': 9,
              'registration_status': 'confirmed',
              'game_id': 1,
              'game_status': 'open',
              'field_name': 'ملعب القمة',
              'area': 'البارحة',
              'night_date': apiDate(_start),
              'starts_at': _start.toIso8601String(),
              'ends_at': _start.add(const Duration(minutes: 90)).toIso8601String(),
              'price_per_player': '2.500',
              'can_cancel': true,
            },
        ]);
      default:
        return _json({'detail': 'Not Found'}, 404);
    }
  }

  Map<String, Object?> get _profile => {
        'id': 5,
        'phone': '+962790000001',
        'full_name': fullName,
        'role': role,
        'status': 'active',
      };

  http.Response _json(Object body, [int status = 200]) => http.Response.bytes(
        utf8.encode(jsonEncode(body)),
        status,
        headers: {'content-type': 'application/json'},
      );
}
