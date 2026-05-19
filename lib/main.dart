import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/inspection_report.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const MaterialInspectionApp());
}

class MaterialInspectionApp extends StatelessWidget {
  const MaterialInspectionApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => InspectionReport(),
      child: MaterialApp(
        title: '材料受入検査表作成',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF25635A),
            brightness: Brightness.light,
          ),
          inputDecorationTheme: const InputDecorationTheme(
            border: OutlineInputBorder(),
            filled: true,
            fillColor: Color(0xFFF7FAF9),
          ),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
