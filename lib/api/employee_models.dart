class UserDetails {
  UserDetails({
    required this.id,
    required this.username,
    required this.role,
    required this.appUserToken,
  });

  final int id;
  final String username;
  final String role;
  final String appUserToken;

  factory UserDetails.fromJson(Map<String, dynamic> json) {
    return UserDetails(
      id: (json['id'] as num).toInt(),
      username: (json['username'] as String?) ?? '',
      role: (json['role'] as String?) ?? '',
      appUserToken: (json['app_user_token'] as String?) ?? '',
    );
  }
}

class Employee {
  Employee({
    required this.id,
    required this.nik,
    required this.name,
    required this.address,
    required this.phone,
    required this.userId,
    required this.appUserToken,
    required this.userDetails,
  });

  final int id;
  final String nik;
  final String name;
  final String address;
  final String phone;
  final int userId;
  final String appUserToken;
  final UserDetails? userDetails;

  factory Employee.fromJson(Map<String, dynamic> json) {
    final rawUserDetails = json['user_details'];
    UserDetails? userDetails;
    if (rawUserDetails is Map) {
      userDetails = UserDetails.fromJson(rawUserDetails.cast<String, dynamic>());
    }

    return Employee(
      id: (json['id'] as num).toInt(),
      nik: (json['nik'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      phone: (json['phone'] as String?) ?? '',
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      appUserToken: (json['app_user_token'] as String?) ?? '',
      userDetails: userDetails,
    );
  }
}
