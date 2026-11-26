import 'package:flutter/material.dart';
import 'models/auth_user.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AlmuerzoYaApp());
}

class AlmuerzoYaApp extends StatefulWidget {
  const AlmuerzoYaApp({super.key});

  @override
  State<AlmuerzoYaApp> createState() => _AlmuerzoYaAppState();
}

class _AlmuerzoYaAppState extends State<AlmuerzoYaApp> {
  AuthUser? _currentUser;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Configurar callback global cuando cualquier petición de la API devuelva 401
    AuthService.onSessionExpired = () {
      if (mounted) {
        setState(() {
          _currentUser = null;
        });
        final ctx = navigatorKey.currentContext;
        if (ctx != null) {
          ScaffoldMessenger.of(ctx).showSnackBar(
            const SnackBar(
              content: Text('Sesión expirada o no autorizada. Inicia sesión nuevamente.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      }
    };
    _checkInitialAuth();
  }

  Future<void> _checkInitialAuth() async {
    final user = await AuthService.getSavedUser();
    if (mounted) {
      setState(() {
        _currentUser = user;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AlmuerzoYa',
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE65100), // Naranja gastronómico
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      home: _isLoading
          ? const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            )
          : _currentUser == null
              ? AuthScreen(
                  onLoginSuccess: () {
                    _checkInitialAuth();
                  },
                )
              : HomeScreen(
                  user: _currentUser!,
                  onLogout: () {
                    setState(() {
                      _currentUser = null;
                    });
                  },
                ),
    );
  }
}
