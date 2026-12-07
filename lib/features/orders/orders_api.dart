import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../cart/cart_controller.dart';
import 'order_models.dart';

class PayResult {
  const PayResult({required this.success, this.order, this.message});

  final bool success;
  final Order? order;
  final String? message;
}

class OrdersApi {
  OrdersApi(this._dio);

  final Dio _dio;

  /// Enregistre la commande. Le serveur recalcule les prix et retire le stock.
  Future<Order> create(List<CartLine> lines, String address) async {
    final res = await _dio.post(
      '/orders',
      data: {
        'items': [
          for (final l in lines)
            {'variant_id': l.variant.id, 'quantity': l.quantity},
        ],
        if (address.isNotEmpty) 'delivery_address': address,
      },
    );
    return Order.fromJson(Map<String, dynamic>.from(res.data as Map));
  }

  /// Un refus de l'opérateur (402) n'est pas une panne : on le renvoie comme résultat.
  Future<PayResult> pay(int orderId, String operator, String phone) async {
    try {
      final res = await _dio.post(
        '/orders/$orderId/pay',
        data: {'operator': operator, 'phone': phone},
      );
      return PayResult(
        success: true,
        order: Order.fromJson(Map<String, dynamic>.from(res.data as Map)),
      );
    } on DioException catch (e) {
      final data = e.response?.data;
      if (e.response?.statusCode == 402 && data is Map) {
        return PayResult(
          success: false,
          message: (data['message'] as String?) ?? 'Paiement refusé.',
        );
      }
      rethrow;
    }
  }
}

final ordersApiProvider =
    Provider<OrdersApi>((ref) => OrdersApi(ref.read(dioProvider)));

/// Les 10 dernières commandes de la personne connectée.
final ordersProvider = FutureProvider.autoDispose<List<Order>>((ref) async {
  final res = await ref.read(dioProvider).get('/orders');
  final data = (res.data as Map)['data'] as List;
  return data
      .map((e) => Order.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
});

final orderProvider =
    FutureProvider.autoDispose.family<Order, int>((ref, id) async {
  final res = await ref.read(dioProvider).get('/orders/$id');
  return Order.fromJson(Map<String, dynamic>.from(res.data as Map));
});