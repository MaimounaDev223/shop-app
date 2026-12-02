import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/storage/token_storage.dart';

class AuthController extends AsyncNotifier<Map<String, dynamic>?> {
  /// Au démarrage : si un jeton est gardé, on demande au serveur qui est connectée.
  @override
  Future<Map<String, dynamic>?> build() async {
    final token = await ref.read(tokenStorageProvider).read();
    if (token == null) return null;

    try {
      final res = await ref.read(dioProvider).get('/me');
      return Map<String, dynamic>.from(res.data as Map);
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        await ref.read(tokenStorageProvider).clear();
      }
      return null;
    }
  }

  Future<void> login(String login, String password) async {
    final res = await ref.read(dioProvider).post(
      '/login',
      data: {'login': login, 'password': password},
    );
    final data = res.data as Map;
    await ref.read(tokenStorageProvider).save(data['token'] as String);
    state = AsyncData(Map<String, dynamic>.from(data['user'] as Map));
  }

  Future<void> logout() async {
    try {
      await ref.read(dioProvider).post('/logout');
    } catch (_) {
      // Même si le serveur ne répond pas, on se déconnecte localement.
    }
    await ref.read(tokenStorageProvider).clear();
    state = const AsyncData(null);
  }
}

final authProvider =
    AsyncNotifierProvider<AuthController, Map<String, dynamic>?>(
  AuthController.new,
);