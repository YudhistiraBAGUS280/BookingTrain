class CustomerUserDetails {
  CustomerUserDetails({
    required this.id,
    required this.username,
    required this.role,
    required this.appUserToken,
  });

  final int id;
  final String username;
  final String role;
  final String appUserToken;

  factory CustomerUserDetails.fromJson(Map<String, dynamic> json) {
    return CustomerUserDetails(
      id: (json['id'] as num).toInt(),
      username: (json['username'] as String?) ?? '',
      role: (json['role'] as String?) ?? '',
      appUserToken: (json['app_user_token'] as String?) ?? '',
    );
  }
}

class Customer {
  Customer({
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
  final CustomerUserDetails? userDetails;

  factory Customer.fromJson(Map<String, dynamic> json) {
    final rawUserDetails = json['user_details'];
    CustomerUserDetails? userDetails;
    if (rawUserDetails is Map) {
      userDetails = CustomerUserDetails.fromJson(rawUserDetails.cast<String, dynamic>());
    }

    return Customer(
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
