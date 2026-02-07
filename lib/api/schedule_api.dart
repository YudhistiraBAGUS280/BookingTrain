import 'api_client.dart';
import 'schedule_models.dart';

class ScheduleApi {
  ScheduleApi(this._api);

  final ApiClient _api;

  Future<List<Schedule>> getSchedules() async {
    final res = await _api.get<Object>('schedule');
    if (res is! Map) {
      return <Schedule>[];
    }

    final data = res['data'];
    if (data is! List) {
      return <Schedule>[];
    }

    return data
        .whereType<Map>()
        .map((e) => Schedule.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<Schedule?> createSchedule({
    required String departuredLocation,
    required String arrivedLocation,
    required String departuredTime,
    required String arrivedTime,
    required int trainId,
    required int price,
  }) async {
    final res = await _api.post<Object>(
      'schedule',
      body: <String, dynamic>{
        'departured_location': departuredLocation,
        'arrived_location': arrivedLocation,
        'departured_time': departuredTime,
        'arrived_time': arrivedTime,
        'train_id': trainId,
        'price': price,
      },
    );

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Schedule.fromJson(data.cast<String, dynamic>());
    }

    return null;
  }

  Future<Schedule?> updateSchedulePrice({
    required int id,
    required int price,
  }) async {
    final res = await _api.put<Object>(
      'schedule/$id',
      body: <String, dynamic>{
        'price': price,
      },
    );

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Schedule.fromJson(data.cast<String, dynamic>());
    }
    return null;
  }

  Future<void> deleteSchedule({
    required int id,
  }) async {
    await _api.delete<Object>('schedule/$id');
  }
}
