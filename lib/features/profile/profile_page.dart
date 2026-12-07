import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../auth/auth_controller.dart';
import '../cart/cart_controller.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).value;
    final name = (user?['name'] as String?) ?? '';
    final email = (user?['email'] as String?) ?? '';
    final phone = user?['phone'] as String?;
    final initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const SizedBox(height: 12),
        Center(
          child: CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.primary,
            child: Text(
              initial,
              style: const TextStyle(
                  color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(name, style: Theme.of(context).textTheme.titleLarge),
        ),
        Center(
          child: Text(email, style: const TextStyle(color: AppColors.muted)),
        ),
        if (phone != null && phone.isNotEmpty)
          Center(
            child: Text(phone, style: const TextStyle(color: AppColors.muted)),
          ),
        const SizedBox(height: 24),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: ListTile(
            leading: const Icon(Icons.receipt_long_outlined,
                color: AppColors.primary),
            title: const Text('Mes commandes'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/orders'),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Les paramètres arrivent à l’étape suivante.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () {
            ref.read(cartProvider.notifier).clear();
            ref.read(authProvider.notifier).logout();
          },
          child: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}