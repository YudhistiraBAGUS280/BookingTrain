import 'api_client.dart';

class AuthApi {
  AuthApi(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final res = await _api.post<Object>(
      'auth',
      body: <String, Object?>{
        'username': username,
        'password': password,
      },
    );

    if (res is Map) {
      return res.cast<String, dynamic>();
    }

    return <String, dynamic>{};
  }

  static String? extractToken(Map<String, dynamic> json) {
    final direct = json['token'];
    if (direct is String && direct.isNotEmpty) {
      return direct;
    }

    final data = json['data'];
    if (data is Map) {
      final dataMap = data.cast<String, dynamic>();
      final token = dataMap['token'];
      if (token is String && token.isNotEmpty) {
        return token;
      }

      final appUserToken = dataMap['app_user_token'];
      if (appUserToken is String && appUserToken.isNotEmpty) {
        return appUserToken;
      }
    }

    final appUserToken = json['app_user_token'];
    if (appUserToken is String && appUserToken.isNotEmpty) {
      return appUserToken;
    }

    return null;
  }

  static String? extractRole(Map<String, dynamic> json) {
    final direct = json['role'];
    if (direct is String && direct.isNotEmpty) {
      return direct;
    }

    final data = json['data'];
    if (data is Map) {
      final dataMap = data.cast<String, dynamic>();

      final dataRole = dataMap['role'];
      if (dataRole is String && dataRole.isNotEmpty) {
        return dataRole;
      }

      final user = dataMap['user'];
      if (user is Map) {
        final userMap = user.cast<String, dynamic>();
        final userRole = userMap['role'];
        if (userRole is String && userRole.isNotEmpty) {
          return userRole;
        }
      }

      final userDetails = dataMap['user_details'];
      if (userDetails is Map) {
        final userDetailsMap = userDetails.cast<String, dynamic>();
        final userDetailsRole = userDetailsMap['role'];
        if (userDetailsRole is String && userDetailsRole.isNotEmpty) {
          return userDetailsRole;
        }
      }
    }

    return null;
  }
}
