import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../data/user_model.dart';

enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService;
  
  User? _user;
  AuthStatus _status = AuthStatus.initial;
  String? _errorMessage;

  AuthProvider(this._apiService);

  User? get user => _user;
  AuthStatus get status => _status;
  String? get errorMessage => _errorMessage;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLandlord => _user?.role == 'landlord' || _user?.role == 'admin';
  bool get isAdmin => _user?.role == 'admin';

  Future<void> checkAuth() async {
    final token = await _apiService.getToken();
    if (token == null) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    try {
      final response = await _apiService.dio.get(ApiConstants.profile);
      _user = User.fromJson(response.data);
      _status = AuthStatus.authenticated;
    } catch (e) {
      _status = AuthStatus.unauthenticated;
      await _apiService.clearToken();
    }
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.post(ApiConstants.login, data: {
        'email': email,
        'password': password,
      });

      final token = response.data['token'];
      await _apiService.setToken(token);
      
      _user = User.fromJson(response.data['user']);

      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.response?.data['message'] ?? 'Login failed';
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    required String role,
    required bool acceptedTerms,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.post(ApiConstants.register, data: {
        'fullName': fullName,
        'email': email,
        'password': password,
        'role': role,
        'acceptedTerms': acceptedTerms,
      });

      final token = response.data['token'];
      await _apiService.setToken(token);
       _user = User.fromJson(response.data['user']);

      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.response?.data['message'] ?? 'Registration failed';
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? email,
    String? phone,

    String? whatsapp,
    String? city,
    String? avatar,
  }) async {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.dio.put(ApiConstants.updateProfile, data: {
        if (fullName != null) 'fullName': fullName,
        if (email != null) 'email': email,
        if (phone != null) 'phone': phone,
        if (whatsapp != null) 'whatsapp': whatsapp,
        if (city != null) 'city': city,
        if (avatar != null) 'avatar': avatar,
      });

      _user = User.fromJson(response.data['user']);
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on DioException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.response?.data['message'] ?? 'Update failed';
      notifyListeners();
      return false;
    } catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<String?> uploadAvatar(String filePath) async {
    try {
      String fileName = filePath.split('/').last;
      FormData formData = FormData.fromMap({
        "image": await MultipartFile.fromFile(filePath, filename: fileName),
      });

      final response = await _apiService.dio.post('/upload', data: formData);
      return response.data['fullUrl'];
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> requestVerification(String phone) async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      await _apiService.dio.post('/auth/verify-request', data: {'phone': phone});
      
      // Refresh user profile to get upgraded status
      final response = await _apiService.dio.get(ApiConstants.profile);
      _user = User.fromJson(response.data);
      
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _status = AuthStatus.authenticated; // Revert to authenticated even if error (don't logout)
      notifyListeners();
      return false;
    }
  }

  Future<bool> forgotPassword(String email) async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      final response = await _apiService.dio.post('/auth/forgot-password', data: {'email': email});
      _status = AuthStatus.unauthenticated; // Stays unauthenticated
      notifyListeners();
      return response.data['success'] == true; // Assuming backend returns { success: true }
    } on DioException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.response?.data['message'] ?? 'Request failed';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> resetPassword({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    _status = AuthStatus.loading;
    notifyListeners();

    try {
      // Backend expects: PUT /api/auth/reset-password/:token with { newPassword }
      final response = await _apiService.dio.put(
        '/auth/reset-password/$token',
        data: {'newPassword': newPassword},
      );

      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return response.data['success'] == true;
    } on DioException catch (e) {
      _status = AuthStatus.error;
      _errorMessage = e.response?.data['message'] ?? 'Reset failed';
      notifyListeners();
      return false;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    await _apiService.clearToken();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }
}
