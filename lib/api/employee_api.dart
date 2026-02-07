import 'api_client.dart';
import 'employee_models.dart';

class EmployeeApi {
  EmployeeApi(this._api);

  final ApiClient _api;

  Future<List<Employee>> getEmployees() async {
    final res = await _api.get<Object>('employee');
    if (res is! Map) {
      return <Employee>[];
    }

    final data = res['data'];
    if (data is! List) {
      return <Employee>[];
    }

    return data
        .whereType<Map>()
        .map((e) => Employee.fromJson(e.cast<String, dynamic>()))
        .toList();
  }

  Future<Employee?> getMe() async {
    final res = await _api.get<Object>('employee/me');
    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Employee.fromJson(data.cast<String, dynamic>());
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
      'employee/register',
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

  Future<void> deleteEmployee({
    required int id,
  }) async {
    await _api.delete<Object>('employee/$id');
  }

  Future<Employee?> updateEmployee({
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
      'employee/$id',
      body: body,
    );

    if (res is! Map) {
      return null;
    }

    final data = res['data'];
    if (data is Map) {
      return Employee.fromJson(data.cast<String, dynamic>());
    }

    return null;
  }
}
