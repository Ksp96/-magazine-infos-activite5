import 'package:flutter/material.dart';
import 'views/redacteur_interface.dart';

void main() {
  runApp(const MonApplication());
}

/// Widget principal de l'application : configure le MaterialApp
/// et définit RedacteurInterface comme page d'accueil.
class MonApplication extends StatelessWidget {
  const MonApplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestion des rédacteurs - Magazine Infos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.lime,
        useMaterial3: true,
      ),
      home: const RedacteurInterface(),
    );
  }
}
