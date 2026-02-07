import 'api_client.dart';
import 'customer_models.dart';

class CustomerApi {
  CustomerApi(this._api);

  final ApiClient _api;

  Future<List<Customer>> getCustomers() async {
    final res = await _api.get<Object>('customer');
    if (res is! Map) {
      return <Customer>[];
    }

    final data = res['data'];
    if (data is! List) {
      return <Customer>[];
    }

    return data
        .whereType<Map>()
        .map((e) => Customer.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<Customer?> getMe() async {
    final res = await _api.get<Object>('customer/me');
    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Customer.fromJson(data.cast<String, dynamic>());
    }

    return null;
  }

  Future<Customer?> updateMeAddress({
    required String address,
  }) async {
    final res = await _api.put<Object>(
      'customer',
      body: <String, Object?>{
        'address': address,
      },
    );

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Customer.fromJson(data.cast<String, dynamic>());
    }

    return null;
  }

  Future<Object?> register({
    required String username,
    required String password,
    required String nik,
    required String name,
    required String address,
    required String phone,
  }) {
    return _api.post<Object>(
      'customer/register',
      body: <String, Object?>{
        'username': username,
        'password': password,
        'nik': nik,
        'name': name,
        'address': address,
        'phone': phone,
      },
    );
  }

  Future<void> deleteCustomer({
    required int id,
  }) async {
    await _api.delete<Object>('customer/$id');
  }

  Future<Customer?> updateCustomer({
    required int id,
    String? username,
    String? password,
    String? nik,
    String? name,
    String? address,
    String? phone,
  }) async {
    final body = <String, Object?>{
      if (username != null) 'username': username,
      if (password != null) 'password': password,
      if (nik != null) 'nik': nik,
      if (name != null) 'name': name,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
    };

    final res = await _api.put<Object>(
      'customer/$id',
      body: body,
    );

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Customer.fromJson(data.cast<String, dynamic>());
    }

    return null;
  }
}
