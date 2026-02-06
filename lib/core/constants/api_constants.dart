class ApiConstants {
  // Use http://10.0.2.2:5000 for Android Emulator
  // Use http://localhost:5000 for iOS Simulator / Windows / Web
  static const String baseUrl = "http://localhost:5000/api";
  
  static const String login = "/auth/login";
  static const String register = "/auth/register";
  static const String profile = "/auth/me";
  static const String updateProfile = "/auth/profile";
  
  static const String properties = "/properties";
  static const String myProperties = "/properties/my"; // We might need to implement this in backend if not generic
  
  static const String requests = "/requests";
  static const String chats = "/chats";
}
