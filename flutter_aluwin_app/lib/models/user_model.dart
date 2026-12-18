class UserModel {
  final int? id;
  final String username;
  final String password;
  final String designation;

  UserModel({
    this.id,
    required this.username,
    required this.password,
    required this.designation,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'designation': designation,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      designation: map['designation'] ?? 'Site Engineer',
    );
  }
}
