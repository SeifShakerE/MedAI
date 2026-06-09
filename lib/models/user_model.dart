class AppUser {
  final String firstName;
  final String lastName;
  final String email;
  final bool isEnterprise;

  AppUser({
    required this.firstName,
    required this.lastName,
    required this.email,
    this.isEnterprise = false,
  });

  String get name => '$firstName $lastName'.trim();

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      firstName: json['firstName'] ?? json['FirstName'] ?? '',
      lastName: json['lastName'] ?? json['LastName'] ?? '',
      email: json['email'] ?? json['Email'] ?? '',
      isEnterprise: json['isEnterprise'] ?? json['IsEnterprise'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'isEnterprise': isEnterprise,
    };
  }
}