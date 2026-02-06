class User {
  final String id;
  final String fullName;
  final String email;
  final String role;
  final bool acceptedTerms;
  final String verificationStatus;
  final bool verificationRequested;
  final String? phone;
  final String? whatsapp;
  final String? avatar;
  final String? city;
  final bool emailVerified; // New field
  final DateTime? createdAt;

  User({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    this.acceptedTerms = false,
    this.phone,
    this.whatsapp,
    this.avatar,
    this.city,
    this.verificationStatus = 'none',
    this.verificationRequested = false,
    this.emailVerified = false,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',

      role: (json['role'] ?? 'tenant').toString().toLowerCase(),
      acceptedTerms: json['acceptedTerms'] ?? false,
      phone: json['phone'],
      whatsapp: json['whatsapp'],
      avatar: json['avatar'],
      city: json['city'],
      verificationStatus: json['verificationStatus'] ?? 'none',
      verificationRequested: json['verificationRequested'] ?? false,
      emailVerified: json['emailVerified'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'fullName': fullName,
      'email': email,
      'role': role,
      'acceptedTerms': acceptedTerms,
      'phone': phone,
      'whatsapp': whatsapp,
      'avatar': avatar,
      'city': city,
      'verificationStatus': verificationStatus,
      'verificationRequested': verificationRequested,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
