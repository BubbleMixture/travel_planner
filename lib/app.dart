import 'package:flutter/material.dart';
import 'package:travel_planner/screens/currency_screen.dart';
import 'package:travel_planner/screens/home_screen.dart';
import 'package:travel_planner/screens/settings_screen.dart';

/// Epic Games 风格设计系统
class EpicColors {
  static const bg = Color(0xFF0D0D0D);
  static const surface = Color(0xFF141420);
  static const surfaceCard = Color(0xFF1A1A2E);
  static const surfaceElevated = Color(0xFF222240);
  static const neonPurple = Color(0xFF7B2FFF);
  static const neonBlue = Color(0xFF0066FF);
  static const neonCyan = Color(0xFF00E5FF);
  static const neonPink = Color(0xFFFF2D55);
  static const textPrimary = Color(0xFFF5F5F5);
  static const textSecondary = Color(0xFFA0A0B8);
  static const textMuted = Color(0xFF6B6B80);
  static const border = Color(0xFF2A2A40);

  static const LinearGradient accentGradient = LinearGradient(
    colors: [neonPurple, neonBlue],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const LinearGradient accentHorizontal = LinearGradient(
    colors: [neonPurple, neonBlue, neonCyan],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}

class TravelPlannerApp extends StatelessWidget {
  const TravelPlannerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '旅行规划',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.dark,
      theme: _buildDarkTheme(),
      darkTheme: _buildDarkTheme(),
      home: const MainScreen(),
    );
  }

  ThemeData _buildDarkTheme() {
    final cs = ColorScheme.dark(
      primary: EpicColors.neonPurple,
      secondary: EpicColors.neonBlue,
      tertiary: EpicColors.neonCyan,
      surface: EpicColors.surface,
      surfaceContainerLow: EpicColors.surfaceCard,
      surfaceContainerHighest: EpicColors.surfaceElevated,
      error: EpicColors.neonPink,
      onPrimary: EpicColors.textPrimary,
      onSecondary: EpicColors.textPrimary,
      onSurface: EpicColors.textPrimary,
      onSurfaceVariant: EpicColors.textSecondary,
      outline: EpicColors.border,
      outlineVariant: EpicColors.border,
    );

    return ThemeData(
      colorScheme: cs,
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: EpicColors.bg,
      visualDensity: VisualDensity.standard,

      // AppBar
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: EpicColors.bg,
        foregroundColor: EpicColors.textPrimary,
        titleTextStyle: const TextStyle(
          color: EpicColors.textPrimary,
          fontSize: 20,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.5,
        ),
        shadowColor: EpicColors.neonPurple.withAlpha(40),
      ),

      // Card
      cardTheme: CardThemeData(
        color: EpicColors.surfaceCard,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: EpicColors.border, width: 0.5),
        ),
      ),

      // Input
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: EpicColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: EpicColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: EpicColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: EpicColors.neonPurple, width: 2),
        ),
        labelStyle: const TextStyle(color: EpicColors.textSecondary),
        hintStyle: const TextStyle(color: EpicColors.textMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),

      // Bottom Nav
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: EpicColors.surface,
        indicatorColor: EpicColors.neonPurple.withAlpha(50),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: EpicColors.neonPurple,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            );
          }
          return const TextStyle(
            color: EpicColors.textMuted,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: EpicColors.neonPurple);
          }
          return const IconThemeData(color: EpicColors.textMuted);
        }),
        height: 64,
        shadowColor: EpicColors.neonPurple.withAlpha(30),
        elevation: 8,
      ),

      // TabBar
      tabBarTheme: TabBarThemeData(
        labelColor: EpicColors.neonPurple,
        unselectedLabelColor: EpicColors.textMuted,
        indicatorColor: EpicColors.neonPurple,
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),

      // Divider
      dividerTheme: const DividerThemeData(
        color: EpicColors.border,
        thickness: 0.5,
      ),

      // FAB
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: EpicColors.neonPurple,
        foregroundColor: EpicColors.textPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),

      // Chip
      chipTheme: ChipThemeData(
        backgroundColor: EpicColors.surfaceElevated,
        labelStyle: const TextStyle(color: EpicColors.textSecondary),
        side: BorderSide(color: EpicColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),

      // Switch
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return EpicColors.neonPurple;
          }
          return EpicColors.textMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return EpicColors.neonPurple.withAlpha(80);
          }
          return EpicColors.border;
        }),
      ),

      // Dialog
      dialogTheme: DialogThemeData(
        backgroundColor: EpicColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: EpicColors.border),
        ),
        titleTextStyle: const TextStyle(
          color: EpicColors.textPrimary,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
        contentTextStyle: const TextStyle(
          color: EpicColors.textSecondary,
          fontSize: 14,
        ),
      ),

      // Bottom Sheet
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: EpicColors.surfaceCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),

      // SnackBar
      snackBarTheme: SnackBarThemeData(
        backgroundColor: EpicColors.surfaceCard,
        contentTextStyle: const TextStyle(color: EpicColors.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),

      // Text Theme
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          color: EpicColors.textPrimary,
          fontWeight: FontWeight.w900,
          letterSpacing: -1,
        ),
        displayMedium: TextStyle(
          color: EpicColors.textPrimary,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.5,
        ),
        headlineLarge: TextStyle(
          color: EpicColors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
        headlineMedium: TextStyle(
          color: EpicColors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
        headlineSmall: TextStyle(
          color: EpicColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: EpicColors.textPrimary,
          fontWeight: FontWeight.w800,
        ),
        titleMedium: TextStyle(
          color: EpicColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
        titleSmall: TextStyle(
          color: EpicColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: EpicColors.textPrimary, fontSize: 16),
        bodyMedium: TextStyle(color: EpicColors.textSecondary, fontSize: 14),
        bodySmall: TextStyle(color: EpicColors.textMuted, fontSize: 12),
        labelLarge: TextStyle(
          color: EpicColors.textPrimary,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
        labelMedium: TextStyle(
          color: EpicColors.textSecondary,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        labelSmall: TextStyle(
          color: EpicColors.textMuted,
          fontWeight: FontWeight.w500,
          fontSize: 11,
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  final _screens = const [HomeScreen(), CurrencyScreen(), SettingsScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: EpicColors.border.withAlpha(80)),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected:
              (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.flight_takeoff_outlined),
              selectedIcon: Icon(Icons.flight_takeoff),
              label: '行程',
            ),
            NavigationDestination(
              icon: Icon(Icons.currency_exchange_outlined),
              selectedIcon: Icon(Icons.currency_exchange),
              label: '汇率',
            ),
            NavigationDestination(
              icon: Icon(Icons.settings_outlined),
              selectedIcon: Icon(Icons.settings),
              label: '设置',
            ),
          ],
        ),
      ),
    );
  }
}
