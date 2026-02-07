import 'api_client.dart';
import 'train_models.dart';

class TrainApi {
  TrainApi(this._api);

  final ApiClient _api;

  Future<List<Seat>> getWagonSeats({
    required int wagonId,
  }) async {
    final res = await _api.get<Object>(
      'train/wagon/seats',
      queryParameters: <String, Object?>{
        'wagon_id': wagonId,
      },
    );

    if (res is! Map) {
      return <Seat>[];
    }

    final data = res['data'];
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => Seat.fromJson(e.cast<String, dynamic>()))
          .toList();
    }

    if (data is Map) {
      final nested = data['seats'];
      if (nested is List) {
        return nested
            .whereType<Map>()
            .map((e) => Seat.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
    }

    final topLevel = res['seats'];
    if (topLevel is List) {
      return topLevel
          .whereType<Map>()
          .map((e) => Seat.fromJson(e.cast<String, dynamic>()))
          .toList();
    }

    return <Seat>[];
  }

  Future<List<Train>> getTrains() async {
    final res = await _api.get<Object>('train');
    if (res is! Map) {
      return <Train>[];
    }

    final data = res['data'];
    if (data is! List) {
      return <Train>[];
    }

    return data
        .whereType<Map>()
        .map((e) => Train.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<Train?> createTrain({
    required String name,
    required String descriptions,
    required String type,
  }) async {
    final res = await _api.post<Object>(
      'train',
      body: <String, dynamic>{
        'name': name,
        'descriptions': descriptions,
        'type': type,
      },
    );

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Train.fromJson(data.cast<String, dynamic>());
    }

    return null;
  }

  Future<Train?> getTrainById({
    required int id,
  }) async {
    final res = await _api.get<Object>('train/$id');
    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Train.fromJson(data.cast<String, dynamic>());
    }

    return null;
  }

  Future<void> deleteTrain({
    required int id,
  }) async {
    await _api.delete<Object>('train/$id');
  }

  Future<Train?> updateTrain({
    required int id,
    String? name,
    String? descriptions,
    String? type,
  }) async {
    final body = <String, Object?>{};
    if (name != null) {
      body['name'] = name;
    }
    if (descriptions != null) {
      body['descriptions'] = descriptions;
    }
    if (type != null) {
      body['type'] = type;
    }

    final res = await _api.put<Object>(
      'train/$id',
      body: body,
    );

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Train.fromJson(data.cast<String, dynamic>());
    }

    final fresh = await getTrainById(id: id);
    return fresh;
  }

  Future<List<Wagon>> createWagons({
    required int trainId,
    required List<Map<String, Object?>> wagons,
  }) async {
    final res = await _api.post<Object>(
      'train/wagons',
      body: <String, Object?>{
        'train_id': trainId,
        'wagons': wagons,
      },
    );

    if (res is! Map) {
      return <Wagon>[];
    }

    final data = res['data'];
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => Wagon.fromJson(e.cast<String, dynamic>()))
          .toList();
    }

    if (data is Map) {
      final nested = data['wagons'];
      if (nested is List) {
        return nested
            .whereType<Map>()
            .map((e) => Wagon.fromJson(e.cast<String, dynamic>()))
            .toList();
      }
    }

    final topLevel = res['wagons'];
    if (topLevel is List) {
      return topLevel
          .whereType<Map>()
          .map((e) => Wagon.fromJson(e.cast<String, dynamic>()))
          .toList();
    }

    final fresh = await getTrainById(id: trainId);
    if (fresh != null && fresh.wagons.isNotEmpty) {
      return fresh.wagons;
    }

    return <Wagon>[];
  }

  Future<List<Seat>> createWagonSeats({
    required int wagonId,
    required List<String> seatNumbers,
  }) async {
    final res = await _api.post<Object>(
      'train/wagon/seats',
      body: <String, Object?>{
        'wagon_id': wagonId,
        'seat_number': seatNumbers,
      },
    );

    if (res is! Map) {
      return <Seat>[];
    }

    final data = res['data'];
    if (data is List) {
      return data
          .whereType<Map>()
          .map((e) => Seat.fromJson(e.cast<String, dynamic>()))
          .toList();
    }

    return <Seat>[];
  }

  Future<void> deleteWagon({
    required int id,
  }) async {
    await _api.delete<Object>('train/wagon/$id');
  }

  Future<Wagon?> updateWagon({
    required int id,
    String? name,
    int? seatCount,
  }) async {
    final body = <String, Object?>{};
    if (name != null) {
      body['name'] = name;
    }
    if (seatCount != null) {
      body['seat_count'] = seatCount;
    }

    final res = await _api.put<Object>(
      'train/wagon/$id',
      body: body,
    );

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Wagon.fromJson(data.cast<String, dynamic>());
    }

    return null;
  }

  Future<void> deleteSeat({
    required int id,
  }) async {
    await _api.delete<Object>('train/wagon/seat/$id');
  }

  Future<Seat?> updateSeat({
    required int id,
    required String seatNumber,
  }) async {
    final res = await _api.put<Object>(
      'train/wagon/seat/$id',
      body: <String, Object?>{
        'seat_number': seatNumber,
      },
    );

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Seat.fromJson(data.cast<String, dynamic>());
    }

    return null;
  }
}
