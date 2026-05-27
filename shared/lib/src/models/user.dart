class User {
  final String id;
  final String role; // 'trainer' or 'member'
  final String name;
  final String email;
  final String? avatarUrl;
  final String? assignedTrainerId;

  User({
    required this.id,
    required this.role,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.assignedTrainerId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'role': role,
        'name': name,
        'email': email,
        'avatarUrl': avatarUrl,
        'assignedTrainerId': assignedTrainerId,
      };

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        role: json['role'],
        name: json['name'],
        email: json['email'],
        avatarUrl: json['avatarUrl'],
        assignedTrainerId: json['assignedTrainerId'],
      );
}
