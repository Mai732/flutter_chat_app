class UserModel {
  final String email;
  final String password;
  final String name;
  final String position;
  final String? image;
  final bool? isOnline;
  final DateTime? lastSeen;

  UserModel({
    required this.email,
    required this.password,
    required this.name,
    required this.position,
    this.image,
    this.isOnline,
    this.lastSeen,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      email: json['email'],
      password: json['password'],
      name: json['name'],
      position: json['position'],
      image: json['image'] ?? "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_640.png",
      isOnline: json['isOnline'] ?? false,
      lastSeen: json['lastSeen'] != null ? (json['lastSeen']).toDate() : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'email': email,
      'password': password,
      'name': name,
      'position': position,
      'image': image,
      'isOnline': isOnline,
      'lastSeen': lastSeen,
    };
  }

  UserModel copyWith({
    String? email,
    String? password,
    String? name,
    String? position,
    String? image,
    bool? isOnline,
    DateTime? lastSeen,
  }) {
    return UserModel(
      email: email ?? this.email,
      password: password ?? this.password,
      name: name ?? this.name,
      position: position ?? this.position,
      image: image ?? this.image,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }
}