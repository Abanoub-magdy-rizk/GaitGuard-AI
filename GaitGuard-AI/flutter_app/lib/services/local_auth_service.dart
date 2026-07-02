import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';

class LocalAuthService {
  static const String _usersKey = 'gait_guard_users';
  static const String _currentUserKey = 'gait_guard_current_user';

  Future<List<AppUser>> getUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final String? rawUsers = prefs.getString(_usersKey);

    if (rawUsers == null || rawUsers.isEmpty) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(rawUsers) as List<dynamic>;

    return decoded
        .map((item) => AppUser.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveUsers(List<AppUser> users) async {
    final prefs = await SharedPreferences.getInstance();

    final String encoded = jsonEncode(
      users.map((user) => user.toJson()).toList(),
    );

    await prefs.setString(_usersKey, encoded);
  }

  Future<void> registerUser(AppUser user) async {
    final users = await getUsers();

    final bool phoneExists = users.any((item) => item.phone == user.phone);
    if (phoneExists) {
      throw Exception('This phone number is already registered.');
    }

    final bool emailExists =
        user.email.isNotEmpty && users.any((item) => item.email == user.email);

    if (emailExists) {
      throw Exception('This email address is already registered.');
    }

    users.add(user);

    await saveUsers(users);
    await saveCurrentUser(user);
  }

  Future<AppUser> login({
    required String phone,
    required String password,
  }) async {
    final users = await getUsers();

    AppUser? matchedUser;

    for (final user in users) {
      if (user.phone == phone && user.password == password) {
        matchedUser = user;
        break;
      }
    }

    if (matchedUser == null) {
      throw Exception('Invalid phone number or password.');
    }

    await saveCurrentUser(matchedUser);
    return matchedUser;
  }

  Future<void> saveCurrentUser(AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, jsonEncode(user.toJson()));
  }

  Future<AppUser?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? rawUser = prefs.getString(_currentUserKey);

    if (rawUser == null || rawUser.isEmpty) {
      return null;
    }

    return AppUser.fromJson(jsonDecode(rawUser) as Map<String, dynamic>);
  }

  Future<void> updateUser(AppUser updatedUser) async {
    final users = await getUsers();

    final updatedUsers = users.map((user) {
      if (user.uid == updatedUser.uid) {
        return updatedUser;
      }

      return user;
    }).toList();

    await saveUsers(updatedUsers);
    await saveCurrentUser(updatedUser);
  }

  Future<AppUser> updateUserRole({
    required AppUser user,
    required String role,
  }) async {
    final updatedUser = user.copyWith(role: role);
    await updateUser(updatedUser);
    return updatedUser;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }
}