import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Bouton « retour » : revient en arrière, ou va à une page de secours
/// quand il n'y a rien avant (par exemple après un rechargement).
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, required this.fallback});

  final String fallback;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Retour',
      icon: const Icon(Icons.arrow_back),
      onPressed: () => context.canPop() ? context.pop() : context.go(fallback),
    );
  }
}