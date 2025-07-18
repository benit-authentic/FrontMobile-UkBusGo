enum UserType { student, driver }

class User {
  final String id;
  final String name;
  final UserType type;

  User({required this.id, required this.name, required this.type});
}
