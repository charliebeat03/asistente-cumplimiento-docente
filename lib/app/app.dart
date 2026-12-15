import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Raíz visual de DocenTrack. La navegación y los servicios globales se
/// incorporarán mediante contratos revisados por el líder.
class DocenTrackApp extends StatelessWidget {
  const DocenTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DocenTrack',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const _FoundationScreen(),
    );
  }
}

class _FoundationScreen extends StatelessWidget {
  const _FoundationScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('DocenTrack')),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.school_outlined, size: 56),
              SizedBox(height: 16),
              Text(
                'Base de la aplicación preparada',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 8),
              Text(
                'Los módulos de calendario, catálogos y persistencia se '
                'integrarán en las próximas iteraciones.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
