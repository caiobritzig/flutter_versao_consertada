import 'package:flutter/material.dart';
import 'pages/optimized_list_page.dart';
import 'pages/optimized_grid_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Versão Otimizada',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 20),
        ),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VERSÃO OTIMIZADA ✅')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Lista BOA (ListView.builder)'),
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const OptimizedListPage()),
            ),
          ),
          ListTile(
            title: const Text('Grid BOM (GridView.builder)'),
            onTap: () => Navigator.push<void>(
              context,
              MaterialPageRoute(builder: (_) => const OptimizedGridPage()),
            ),
          ),
        ],
      ),
    );
  }
}
