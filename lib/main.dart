import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // ← AGREGAR

// Importaciones de tus modelos y pantallas
import 'data/models/user.dart';
import 'providers/theme_provider.dart';
import 'screens/dashboard_screen.dart';

void main() async {
  // 1. Asegurar inicialización de widgets
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicializar localización de fechas
  await initializeDateFormatting('es_ES', null);

  // 3. Configuración de orientación y barra de estado
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const AlertaGuardApp(),
    ),
  );
}

class AlertaGuardApp extends StatelessWidget {
  const AlertaGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    final User mockUser = User(
      id: '999',
      nombre: 'Juan Pérez',
      email: 'juan.perez@seguridad.com',
      empresa: 'Atlas Seguridad',
      salarioBase: 1300000,
      tipoContrato: 'Término Indefinido',
      fechaIngreso: DateTime(2023, 5, 10),
    );

    return MaterialApp(
      title: 'AlertaGuard',
      debugShowCheckedModeBanner: false,
      
      // Configuración de Temas
      theme: themeProvider.currentTheme,
      darkTheme: themeProvider.darkTheme,
      themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,

      // ========== LOCALIZACIÓN (CRÍTICO) ==========
      locale: const Locale('es', 'ES'),
      supportedLocales: const [
        Locale('es', 'ES'),
        Locale('es', 'CO'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // ============================================

      home: DashboardScreen(
        user: mockUser,
        themeProvider: themeProvider,
        onLogout: () {
          _handleLogout(context);
        },
      ),
    );
  }

  void _handleLogout(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que deseas salir?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              debugPrint('Usuario deslogueado');
            },
            child: const Text('Salir', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}