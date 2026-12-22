import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pitch_booking_mobile/api/api_exception.dart';
import 'package:pitch_booking_mobile/api/pitch_api.dart';

import 'fake_server.dart';

PitchApi apiAnswering(Future<http.Response> Function(http.Request) handler) => PitchApi(
      baseUrl: 'https://api.test',
      getToken: () async => 'token',
      client: MockClient(handler),
    );

void main() {
  test('sends the token and filters, and reads games', () async {
    late http.Request sent;
    final api = apiAnswering((request) async {
      sent = request;
      return http.Response('[]', 200);
    });

    expect(await api.getGames(night: DateTime(2026, 1, 5), areaId: 2), isEmpty);
    expect(sent.headers['Authorization'], 'Bearer token');
    expect(sent.url.toString(), 'https://api.test/games?night_date=2026-01-05&area_id=2');

    final game = (await FakeServer().api.getGames()).first;
    expect(game.price, 2.5);
    expect(game.spotsLeft, 5);
  });

  test('known API errors become Arabic messages', () async {
    final server = FakeServer()..registerError = (409, 'Game is full');
    await expectLater(
      server.api.register(1),
      throwsA(isA<ApiException>().having((e) => e.message, 'message', contains('اكتملت'))),
    );
  });

  test('unreadable server errors still give a message', () async {
    final api = apiAnswering((_) async => http.Response('<html>Bad gateway</html>', 502));
    await expectLater(
      api.getAreas(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 502)),
    );
  });

  test('a lost connection is reported as offline', () async {
    final api = apiAnswering((_) async => throw http.ClientException('no network'));
    await expectLater(api.getAreas(), throwsA(same(ApiException.offline)));
  });
}
