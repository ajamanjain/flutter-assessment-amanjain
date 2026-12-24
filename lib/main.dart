import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/user_provider.dart';
import 'screens/user_list_screen.dart';
import 'services/user_service.dart';

void main() {
  runApp(UserListingApp(userService: UserService()));
}

class UserListingApp extends StatelessWidget {
  const UserListingApp({super.key, required this.userService});

  final UserService userService;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UserProvider(userService)..loadUsers(),
      child: MaterialApp(
        title: 'User Directory',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        home: const UserListScreen(),
      ),
    );
  }

  ThemeData _buildTheme(Brightness brightness) {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.indigo,
        brightness: brightness,
      ),
    );
  }
}
