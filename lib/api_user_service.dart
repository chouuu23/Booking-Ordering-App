import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';

class UserItem {
  final int userId;
  final String name;
  final String email;
  final String password;

  UserItem({
    required this.userId,
    required this.name,
    required this.email,
    required this.password,
  });

  factory UserItem.fromJson(Map<String, dynamic> json) {
    return UserItem(
      userId: json['userId'],
      name: json['name'],
      email: json['email'],
      password: json['password'],
    );
  }
}

Future<List<UserItem>> fetchUsers() async {
final url = Uri.parse("${ApiConfig.baseUrl}/api/Users/");
  final res = await http.get(url);

  if (res.statusCode == 200) {
    final List data = jsonDecode(res.body);
    return data.map((x) => UserItem.fromJson(x)).toList();
  } else {
    throw Exception("Failed to load users");
  }
}
