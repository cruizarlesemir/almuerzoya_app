class ApiConfig {
  // URL por defecto en Render
  static const String defaultBaseUrl = 'https://almuerzoservice.onrender.com';
  
  // Posibilidad de configurar dinámicamente si se prueba en localhost o emulador
  static String baseUrl = defaultBaseUrl;

  static Uri get registerUri => Uri.parse('$baseUrl/auth/register');
  static Uri get loginUri => Uri.parse('$baseUrl/auth/login');
  static Uri get almuerzosUri => Uri.parse('$baseUrl/almuerzos');
  static Uri almuerzoByIdUri(int id) => Uri.parse('$baseUrl/almuerzos/$id');
}
