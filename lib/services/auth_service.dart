import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/auth_user.dart';

class AuthService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _keyToken = 'jwt_token';
  static const String _keyEmail = 'user_email';
  static const String _keyNombre = 'user_nombre';
  static const String _keyRol = 'user_rol';

  // Callback global para cuando ocurra un 401 en cualquier servicio
  static void Function()? onSessionExpired;

  static Future<String?> getToken() async {
    return await _storage.read(key: _keyToken);
  }

  static Future<AuthUser?> getSavedUser() async {
    final token = await _storage.read(key: _keyToken);
    if (token == null || token.isEmpty) return null;

    final email = await _storage.read(key: _keyEmail) ?? '';
    final nombre = await _storage.read(key: _keyNombre) ?? '';
    final rol = await _storage.read(key: _keyRol) ?? 'USER';

    final user = AuthUser.fromJson({
      'token': token,
      'email': email,
      'nombre': nombre,
      'rol': rol,
    });

    if (user.isExpired) {
      await clearSession();
      return null;
    }

    return user;
  }

  static Future<void> saveUser(AuthUser user) async {
    await _storage.write(key: _keyToken, value: user.token);
    await _storage.write(key: _keyEmail, value: user.email);
    await _storage.write(key: _keyNombre, value: user.nombre);
    await _storage.write(key: _keyRol, value: user.rol);
  }

  static Future<void> clearSession() async {
    await _storage.deleteAll();
  }

  static Future<AuthUser> register({
    required String nombre,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      ApiConfig.registerUri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nombre': nombre,
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final user = AuthUser.fromJson(data);
      await saveUser(user);
      return user;
    } else {
      String msg = 'Error en el registro';
      try {
        final err = jsonDecode(response.body);
        if (err is Map && err.containsKey('message')) {
          msg = err['message'].toString();
        }
      } catch (_) {}
      throw Exception(msg);
    }
  }

  static Future<AuthUser> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      ApiConfig.loginUri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final user = AuthUser.fromJson(data);
      await saveUser(user);
      return user;
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Credenciales inválidas. Verifica tu correo y contraseña.');
    } else {
      String msg = 'Error al iniciar sesión (${response.statusCode})';
      try {
        final err = jsonDecode(response.body);
        if (err is Map && err.containsKey('message')) {
          msg = err['message'].toString();
        }
      } catch (_) {}
      throw Exception(msg);
    }
  }
}
