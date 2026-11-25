import '../models/coach.dart';
import 'api_client.dart';

/// E05–E06.
class CoachService {
  CoachService(this._api);
  final ApiClient _api;

  Future<Coach> get(String uid) async =>
      Coach.fromJson(ApiClient.single(await _api.get('coaches', query: {'id': 'eq.$uid', 'select': '*'})));

  Future<Coach> update(Coach coach) async => Coach.fromJson(
    ApiClient.single(await _api.patch('coaches', query: {'id': 'eq.${coach.id}'}, body: coach.toJson())),
  );
}
