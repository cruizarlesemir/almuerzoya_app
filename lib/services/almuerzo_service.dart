import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import '../models/almuerzo.dart';
import 'auth_service.dart';

class AlmuerzoService {
  static Future<Map<String, String>> _getHeaders() async {
    final token = await AuthService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${token ?? ''}',
    };
  }

  static void _checkUnauthorized(int statusCode) {
    if (statusCode == 401) {
      AuthService.clearSession();
      AuthService.onSessionExpired?.call();
      throw Exception('Sesión expirada o no autorizada (401).');
    }
  }

  static Future<List<Almuerzo>> getAlmuerzos() async {
    final headers = await _getHeaders();
    final response = await http.get(ApiConfig.almuerzosUri, headers: headers);

    _checkUnauthorized(response.statusCode);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(utf8.decode(response.bodyBytes));
      return data.map((item) => Almuerzo.fromJson(item)).toList();
    } else {
      throw Exception('Error al cargar pedidos: ${response.statusCode}');
    }
  }

  static Future<Almuerzo> getAlmuerzoById(int id) async {
    final headers = await _getHeaders();
    final response = await http.get(ApiConfig.almuerzoByIdUri(id), headers: headers);

    _checkUnauthorized(response.statusCode);

    if (response.statusCode == 200) {
      return Almuerzo.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Error al obtener pedido #$id: ${response.statusCode}');
    }
  }

  static Future<Almuerzo> createAlmuerzo({
    required String cliente,
    required String plato,
    required int cantidad,
    required double precio,
  }) async {
    final headers = await _getHeaders();
    final body = jsonEncode({
      'cliente': cliente,
      'plato': plato,
      'cantidad': cantidad,
      'precio': precio,
    });

    final response = await http.post(ApiConfig.almuerzosUri, headers: headers, body: body);

    _checkUnauthorized(response.statusCode);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Almuerzo.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      String msg = 'Error al registrar pedido';
      try {
        final err = jsonDecode(response.body);
        if (err is Map && err.containsKey('message')) msg = err['message'];
      } catch (_) {}
      throw Exception(msg);
    }
  }

  static Future<Almuerzo> updateAlmuerzo(Almuerzo almuerzo) async {
    if (almuerzo.id == null) throw Exception('El id del pedido es requerido');
    final headers = await _getHeaders();
    final body = jsonEncode(almuerzo.toJson(includeEntregado: true));

    final response = await http.put(
      ApiConfig.almuerzoByIdUri(almuerzo.id!),
      headers: headers,
      body: body,
    );

    _checkUnauthorized(response.statusCode);

    if (response.statusCode == 200) {
      return Almuerzo.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      String msg = 'Error al actualizar pedido';
      try {
        final err = jsonDecode(response.body);
        if (err is Map && err.containsKey('message')) msg = err['message'];
      } catch (_) {}
      throw Exception(msg);
    }
  }

  static Future<void> deleteAlmuerzo(int id) async {
    final headers = await _getHeaders();
    final response = await http.delete(ApiConfig.almuerzoByIdUri(id), headers: headers);

    _checkUnauthorized(response.statusCode);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Error al anular pedido');
    }
  }
}
