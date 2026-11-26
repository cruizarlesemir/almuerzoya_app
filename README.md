# 🍱 AlmuerzoYa - Aplicación Móvil con Flutter y JWT

Aplicación móvil desarrollada en **Flutter (Dart 3, Material 3)** para la gestión y registro de pedidos de almuerzos de clientes en pequeños restaurantes. La aplicación consume una **API REST construida en Spring Boot** protegida mediante **tokens JWT**, garantizando que cada encargado gestione y visualice únicamente sus propios pedidos de forma aislada y segura.

Backend en producción: **[https://almuerzoservice.onrender.com](https://almuerzoservice.onrender.com)**

---

## 📱 Características Principales

### 🔐 Autenticación y Seguridad con JWT
- **Registro de encargados**: Creación de cuenta con nombre, correo electrónico y contraseña.
- **Inicio de sesión**: Validación contra la API REST retornando un token JWT firmado.
- **Sesión persistente**: El token JWT se almacena de forma cifrada mediante `flutter_secure_storage`. Al reabrir la app, si existe una sesión válida no expirada, entra directamente a la pantalla de pedidos.
- **Control de expiración e invalidación (HTTP 401)**: Si la API responde `401 Unauthorized` (token ausente, alterado o vencido), la app limpia de forma segura el almacenamiento local y redirige inmediatamente al usuario a la pantalla de Login con una notificación clara.
- **Cierre de sesión manual**: Opción en la barra superior para cerrar la sesión actual y limpiar credenciales.

### 📋 Consumo de la API y CRUD Completo
- **Listar pedidos (`GET /almuerzos`)**: Consulta protegida mediante cabecera `Authorization: Bearer <token>`, devolviendo únicamente los pedidos registrados por el usuario en sesión.
- **Registrar pedido (`POST /almuerzos`)**: Formulario con validación en tiempo real para cliente, plato, cantidad (> 0) y precio (> 0).
- **Cálculo dinámico del total**: Muestra el total (cantidad × precio) en tiempo real tanto en el formulario como en las tarjetas de la lista.
- **Editar pedido (`PUT /almuerzos/{id}`)**: Modificación de datos existentes del pedido.
- **Marcar entregado / pendiente**: Cambio de estado inmediato desde la lista del pedido.
- **Anular pedido (`DELETE /almuerzos/{id}`)**: Eliminación física del registro con diálogo de confirmación.

### 🌟 Funcionalidades Complementarias (Nivel Excelente)
- 📊 **Resumen del Día**: Tarjeta interactiva superior que calcula la cantidad de almuerzos vendidos en la fecha actual y el monto total recaudado en soles.
- 📑 **Filtros por pestañas**: Pestañas *Todos*, *Pendientes* y *Entregados* con contadores en tiempo real.
- 🔍 **Búsqueda en vivo**: Filtrado instantáneo por nombre del cliente o nombre del plato.
- ⏰ **Aviso de expiración de token**: Inspección del payload JWT (`exp`) que muestra una alerta visual cuando al token le quedan menos de 15 minutos de vigencia.

---

## 🛠️ Arquitectura y Estructura del Proyecto

El código está estructurado siguiendo principios limpios, separando la configuración, modelos, servicios de red y pantallas:

```
lib/
├── config/
│   └── api_config.dart          # URLs y endpoints hacia Render o local
├── models/
│   ├── almuerzo.dart            # Modelo Almuerzo, cálculo de total y serialización JSON
│   └── auth_user.dart           # Modelo de usuario autenticado y decodificación JWT (exp)
├── services/
│   ├── auth_service.dart        # Login, Register, almacenamiento seguro y manejo de 401
│   └── almuerzo_service.dart    # Peticiones HTTP con Authorization: Bearer <token>
├── screens/
│   ├── auth_screen.dart         # Pantalla unificada de Login y Registro
│   ├── home_screen.dart         # Pantalla principal (lista, filtros, búsqueda, resumen)
│   └── almuerzo_form_screen.dart# Formulario para registrar y editar pedidos
└── main.dart                    # Punto de entrada, configuración Material 3 y verificación de sesión
```

---

## 📡 Endpoints de la API REST Consumidos

| Servicio | Tarea | Método | Endpoint | Acceso |
| :--- | :--- | :---: | :--- | :---: |
| **Auth** | Registrar usuario | `POST` | `/auth/register` | Público |
| **Auth** | Iniciar sesión | `POST` | `/auth/login` | Público |
| **Almuerzo** | Listar pedidos del usuario | `GET` | `/almuerzos` | Token Bearer |
| **Almuerzo** | Obtener pedido por ID | `GET` | `/almuerzos/{id}` | Token Bearer |
| **Almuerzo** | Registrar nuevo pedido | `POST` | `/almuerzos` | Token Bearer |
| **Almuerzo** | Actualizar / Marcar entregado | `PUT` | `/almuerzos/{id}` | Token Bearer |
| **Almuerzo** | Anular pedido | `DELETE` | `/almuerzos/{id}` | Token Bearer |

---

## 🚀 Requisitos e Instalación

### Prerrequisitos
- Flutter SDK 3.x+ (canal stable)
- Dart SDK 3.x+
- Android Studio / VS Code con extensiones de Flutter
- Dispositivo móvil con depuración USB activada o Emulador Android

### Pasos para ejecutar

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/cruizarlesemir/almuerzoya_app.git
   cd almuerzoya_app
   ```

2. Obtener las dependencias:
   ```bash
   flutter pub get
   ```

3. Ejecutar la aplicación en tu dispositivo o emulador:
   ```bash
   flutter run
   ```

4. Generar el APK de producción:
   ```bash
   flutter build apk --release
   ```
   *(El archivo APK se generará en `build/app/outputs/flutter-apk/app-release.apk`)*

---

## 📄 Permisos de Android
El permiso de acceso a internet requerido para la comunicación con la API REST se encuentra configurado en `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.INTERNET"/>
```
