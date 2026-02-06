import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

// Провайдер темы
class ThemeProvider extends ChangeNotifier {
  ThemeMode _mode = ThemeMode.system;
  ThemeMode get mode => _mode;

  void toggleTheme() {
    _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }
}

// Провайдер пользователя
class UserProvider with ChangeNotifier {
  String _role = 'tenant'; // 'tenant' или 'landlord'
  String _name = 'Пользователь';
  String _email = '';
  
  String get role => _role;
  String get name => _name;
  String get email => _email;
  
  void setRole(String newRole) {
    _role = newRole;
    notifyListeners();
  }
  
  void setName(String newName) {
    _name = newName;
    notifyListeners();
  }
  
  void setEmail(String newEmail) {
    _email = newEmail;
    notifyListeners();
  }
  
  void updateUserData({String? name, String? email, String? role}) {
    if (name != null) _name = name;
    if (email != null) _email = email;
    if (role != null) _role = role;
    notifyListeners();
  }
}

// Провайдер для избранного
// Провайдер для избранного
class FavoritesProvider with ChangeNotifier {
  List<Map<String, dynamic>> _favorites = [];
  
  List<Map<String, dynamic>> get favorites => _favorites;
  
  FavoritesProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? stored = prefs.getStringList('favorites');
    if (stored != null) {
      _favorites = stored.map((e) => json.decode(e) as Map<String, dynamic>).toList();
      notifyListeners();
    }
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> data = _favorites.map((e) => json.encode(e)).toList();
    await prefs.setStringList('favorites', data);
  }
  
  void addToFavorites(Map<String, dynamic> property) {
    if (!isFavorite(property)) {
      _favorites.add(property);
      _saveFavorites();
      notifyListeners();
    }
  }
  
  void removeFromFavorites(Map<String, dynamic> property) {
    _favorites.removeWhere((item) => item['id'] == property['id'] || item['title'] == property['title']); // flexible check
    _saveFavorites();
    notifyListeners();
  }
  
  bool isFavorite(Map<String, dynamic> property) {
    return _favorites.any((item) => item['id'] == property['id'] || item['title'] == property['title']);
  }
  
  void toggleFavorite(Map<String, dynamic> property) {
    if (isFavorite(property)) {
      removeFromFavorites(property);
    } else {
      addToFavorites(property);
    }
  }
}

// Глобальные экземпляры провайдеров
final themeProvider = ThemeProvider();
final userProvider = UserProvider();
final favoritesProvider = FavoritesProvider();