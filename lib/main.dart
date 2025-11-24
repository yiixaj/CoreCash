import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/transaction.dart';
import 'models/category.dart';
import 'models/goal.dart';

import 'services/hive_service.dart';
import 'services/sync_service.dart';

import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializar Hive
  await Hive.initFlutter();

  // Registrar adapters con verificación
  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TransactionModelAdapter());
  }
  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(CategoryModelAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(GoalModelAdapter());
  }

  // Abrir boxes SIN tipo específico
  await Hive.openBox('transactions');
  await Hive.openBox('categories');
  await Hive.openBox('goals');
  await Hive.openBox('settings');

  // Crear servicios
  final hiveService = HiveService();
  final syncService = SyncService(hiveService: hiveService);

  runApp(MyApp(
    hiveService: hiveService,
    syncService: syncService,
  ));
}

// Paleta de colores personalizada
class AppColors {
  // Colores principales de la paleta
  static const orange = Color(0xFFFF6B4A); // Naranja vibrante
  static const black = Color(0xFF1F1F1F); // Negro cálido
  static const white = Color(0xFFF5F5F5); // Blanco suave
  static const yellow = Color(0xFFFFC947); // Amarillo
  static const teal = Color(0xFF4AA89D); // Verde azulado
  static const red = Color(0xFFE85D75); // Rojo coral
  static const blue = Color(0xFF0BA5C8); // Azul cyan
  static const purple = Color(0xFFB548B8); // Morado
  
  // Colores para modo claro
  static const lightBackground = Color(0xFFFAFAFA);
  static const lightSurface = Colors.white;
  static const lightText = Color(0xFF1F1F1F);
  
  // Colores para modo oscuro
  static const darkBackground = Color(0xFF121212);
  static const darkSurface = Color(0xFF1E1E1E);
  static const darkSurfaceVariant = Color(0xFF2A2A2A);
  static const darkText = Color(0xFFF5F5F5);
}

class MyApp extends StatefulWidget {
  final HiveService hiveService;
  final SyncService syncService;

  const MyApp({
    super.key,
    required this.hiveService,
    required this.syncService,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Box settingsBox;
  bool isDarkMode = false;

  @override
  void initState() {
    super.initState();
    settingsBox = Hive.box('settings');
    isDarkMode = settingsBox.get('darkMode', defaultValue: false);
  }

  void toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
      settingsBox.put('darkMode', isDarkMode);
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CoreCash',
      debugShowCheckedModeBanner: false,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      
      // ===== TEMA CLARO =====
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: AppColors.lightBackground,
        
        colorScheme: const ColorScheme.light(
          primary: AppColors.orange,
          secondary: AppColors.yellow,
          tertiary: AppColors.teal,
          surface: AppColors.lightSurface,
          error: AppColors.red,
          onPrimary: Colors.white,
          onSecondary: AppColors.black,
          onSurface: AppColors.lightText,
        ),
        
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        
        cardTheme: CardThemeData(
          color: AppColors.lightSurface,
          elevation: 2,
          shadowColor: Colors.black.withOpacity(0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: AppColors.orange,
          unselectedItemColor: Colors.grey,
          elevation: 8,
        ),
        
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.orange, width: 2),
          ),
        ),
        
        chipTheme: ChipThemeData(
          backgroundColor: Colors.grey[200]!,
          selectedColor: AppColors.orange,
          labelStyle: const TextStyle(color: AppColors.lightText),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
      
      // ===== TEMA OSCURO =====
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: AppColors.darkBackground,
        
        colorScheme: const ColorScheme.dark(
          primary: AppColors.orange,
          secondary: AppColors.yellow,
          tertiary: AppColors.teal,
          surface: AppColors.darkSurface,
          error: AppColors.red,
          onPrimary: Colors.white,
          onSecondary: AppColors.black,
          onSurface: AppColors.darkText,
        ),
        
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.darkSurface,
          foregroundColor: AppColors.darkText,
          elevation: 0,
          centerTitle: true,
        ),
        
        cardTheme: CardThemeData(
          color: AppColors.darkSurface,
          elevation: 4,
          shadowColor: Colors.black.withOpacity(0.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: AppColors.orange,
          foregroundColor: Colors.white,
          elevation: 4,
        ),
        
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.darkSurface,
          selectedItemColor: AppColors.orange,
          unselectedItemColor: Colors.grey,
          elevation: 8,
        ),
        
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.darkSurfaceVariant,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.orange, width: 2),
          ),
        ),
        
        chipTheme: const ChipThemeData(
          backgroundColor: AppColors.darkSurfaceVariant,
          selectedColor: AppColors.orange,
          labelStyle: TextStyle(color: AppColors.darkText),
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
      ),
      
      home: ThemeProvider(
        toggleTheme: toggleTheme,
        isDarkMode: isDarkMode,
        child: HomeScreen(
          hiveService: widget.hiveService,
          syncService: widget.syncService,
        ),
      ),
    );
  }
}

// Provider para pasar la función de cambio de tema
class ThemeProvider extends InheritedWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;

  const ThemeProvider({
    super.key,
    required this.toggleTheme,
    required this.isDarkMode,
    required super.child,
  });

  static ThemeProvider? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<ThemeProvider>();
  }

  @override
  bool updateShouldNotify(ThemeProvider oldWidget) {
    return isDarkMode != oldWidget.isDarkMode;
  }
}