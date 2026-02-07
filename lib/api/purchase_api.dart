import 'api_client.dart';
import 'api_exception.dart';
import 'purchase_models.dart';

class PurchaseApi {
  PurchaseApi(this._api);

  final ApiClient _api;

  Future<List<PurchaseIncome>> getIncome() async {
    final res = await _api.get<Object>('purchase/income');
    if (res is! Map) {
      return <PurchaseIncome>[];
    }

    final data = res['data'];
    if (data is! List) {
      return <PurchaseIncome>[];
    }

    return data
        .whereType<Map>()
        .map((e) => PurchaseIncome.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<List<Purchase>> getPurchases({
    required String startDate,
    required String endDate,
  }) async {
    final res = await _api.get<Object>(
      'purchase',
      queryParameters: <String, dynamic>{
        'start_date': startDate,
        'end_date': endDate,
      },
    );

    if (res is! Map) {
      return <Purchase>[];
    }

    final data = res['data'];
    if (data is! List) {
      return <Purchase>[];
    }

    return data
        .whereType<Map>()
        .map((e) => Purchase.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<List<Purchase>> getCustomerPurchases({
    required String startDate,
    required String endDate,
  }) async {
    final res = await _api.get<Object>(
      'purchase/customer',
      queryParameters: <String, dynamic>{
        'start_date': startDate,
        'end_date': endDate,
      },
    );

    if (res is! Map) {
      return <Purchase>[];
    }

    final data = res['data'];
    if (data is! List) {
      return <Purchase>[];
    }

    return data
        .whereType<Map>()
        .map((e) => Purchase.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<Purchase?> getCustomerPurchaseById(int id) async {
    final res = await _api.get<Object>('purchase/customer/$id');

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is! Map) {
      return null;
    }

    return Purchase.fromJson(data.cast<String, dynamic>());
  }

  Future<Object?> createCustomerPurchase({
    required String purchaseDate,
    required int scheduleId,
    required List<Map<String, String>> details,
  }) async {
    final res = await _api.post<Object>(
      'purchase/customer',
      body: <String, dynamic>{
        'purchase_date': purchaseDate,
        'schedule_id': scheduleId,
        'details': details
            .map(
              (d) => <String, dynamic>{
                'passanger_id': d['passanger_id'] ?? '',
                'passanger_name': d['passanger_name'] ?? '',
                'seat_number': d['seat_number'] ?? '',
              },
            )
            .toList(),
      },
    );

    if (res is Map) {
      final success = res['success'];
      if (success is bool && success == false) {
        throw ApiException(
          message: (res['message']?.toString()) ?? 'Gagal membuat pembelian.',
          body: res,
        );
      }
    }

    return res;
  }

  Future<Object?> createPurchase({
    required String purchaseDate,
    required int customerId,
    required int scheduleId,
    required List<Map<String, String>> details,
  }) async {
    final res = await _api.post<Object>(
      'purchase',
      body: <String, dynamic>{
        'purchase_date': purchaseDate,
        'customer_id': customerId,
        'schedule_id': scheduleId,
        'details': details
            .map(
              (d) => <String, dynamic>{
                'passanger_id': d['passanger_id'] ?? '',
                'passanger_name': d['passanger_name'] ?? '',
                'seat_number': d['seat_number'] ?? '',
              },
            )
            .toList(),
      },
    );

    if (res is Map) {
      final success = res['success'];
      if (success is bool && success == false) {
        throw ApiException(
          message: (res['message']?.toString()) ?? 'Gagal membuat pembelian.',
          body: res,
        );
      }
    }

    return res;
  }

  Future<Object?> updatePurchase(
    int id, {
    String? purchaseDate,
    int? customerId,
    int? scheduleId,
    List<Map<String, String>>? details,
  }) async {
    final body = <String, dynamic>{};
    if (purchaseDate != null) {
      body['purchase_date'] = purchaseDate;
    }
    if (customerId != null) {
      body['customer_id'] = customerId;
    }
    if (scheduleId != null) {
      body['schedule_id'] = scheduleId;
    }
    if (details != null) {
      body['details'] = details
          .map(
            (d) => <String, dynamic>{
              'passanger_id': d['passanger_id'] ?? '',
              'passanger_name': d['passanger_name'] ?? '',
              'seat_number': d['seat_number'] ?? '',
            },
          )
          .toList();
    }

    final res = await _api.put<Object>(
      'purchase/$id',
      body: body,
    );

    if (res is Map) {
      final success = res['success'];
      if (success is bool && success == false) {
        throw ApiException(
          message: (res['message']?.toString()) ?? 'Gagal update pembelian.',
          body: res,
        );
      }
    }

    return res;
  }

  Future<Object?> deletePurchase(int id) async {
    final res = await _api.delete<Object>('purchase/$id');

    if (res is Map) {
      final success = res['success'];
      if (success is bool && success == false) {
        throw ApiException(
          message: (res['message']?.toString()) ?? 'Gagal menghapus pembelian.',
          body: res,
        );
      }
    }

    return res;
  }
}
