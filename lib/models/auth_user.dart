import 'dart:convert';

class AuthUser {
  final String token;
  final String tipo;
  final String email;
  final String nombre;
  final String rol;
  final DateTime? expirationDate;

  AuthUser({
    required this.token,
    this.tipo = 'Bearer',
    required this.email,
    required this.nombre,
    this.rol = 'USER',
    this.expirationDate,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final token = json['token']?.toString() ?? '';
    DateTime? expDate;

    // Intentar decodificar el payload del token JWT para obtener la fecha de expiración
    try {
      final parts = token.split('.');
      if (parts.length == 3) {
        final payloadNormalized = base64Url.normalize(parts[1]);
        final decoded = utf8.decode(base64Url.decode(payloadNormalized));
        final Map<String, dynamic> map = jsonDecode(decoded);
        if (map.containsKey('exp') && map['exp'] is num) {
          expDate = DateTime.fromMillisecondsSinceEpoch((map['exp'] as num).toInt() * 1000);
        }
      }
    } catch (_) {}

    return AuthUser(
      token: token,
      tipo: json['tipo']?.toString() ?? 'Bearer',
      email: json['email']?.toString() ?? '',
      nombre: json['nombre']?.toString() ?? '',
      rol: json['rol']?.toString() ?? 'USER',
      expirationDate: expDate,
    );
  }

  bool get isExpired {
    if (expirationDate == null) return false;
    return DateTime.now().isAfter(expirationDate!);
  }

  bool get isCloseToExpiry {
    if (expirationDate == null) return false;
    final diff = expirationDate!.difference(DateTime.now());
    // Menos de 15 minutos para expirar
    return !diff.isNegative && diff.inMinutes <= 15;
  }
}
