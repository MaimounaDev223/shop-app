class OrderItem {
  const OrderItem({
    required this.productName,
    required this.variantName,
    required this.unitPrice,
    required this.quantity,
  });

  final String productName;
  final String variantName;
  final int unitPrice;
  final int quantity;

  int get total => unitPrice * quantity;

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
    productName: j['product_name'] as String,
    variantName: j['variant_name'] as String,
    unitPrice: (j['unit_price'] as num).toInt(),
    quantity: (j['quantity'] as num).toInt(),
  );
}

class Order {
  const Order({
    required this.id,
    required this.total,
    required this.status,
    required this.paymentStatus,
    this.paymentMethod,
    this.paymentReference,
    this.deliveryAddress,
    this.createdAt,
    required this.items,
  });

  final int id;
  final int total;
  final String status;
  final String paymentStatus;
  final String? paymentMethod;
  final String? paymentReference;
  final String? deliveryAddress;
  final DateTime? createdAt;
  final List<OrderItem> items;

  /// Une commande peut être payée si elle n'est ni annulée, ni déjà réglée.
  bool get canPay =>
      status != 'cancelled' &&
      (paymentStatus == 'pending' || paymentStatus == 'failed');

  factory Order.fromJson(Map<String, dynamic> j) => Order(
    id: j['id'] as int,
    total: (j['total'] as num).toInt(),
    status: (j['status'] as String?) ?? 'pending',
    paymentStatus: (j['payment_status'] as String?) ?? 'pending',
    paymentMethod: j['payment_method'] as String?,
    paymentReference: j['payment_reference'] as String?,
    deliveryAddress: j['delivery_address'] as String?,
    createdAt: DateTime.tryParse((j['created_at'] as String?) ?? '')?.toLocal(),
    items: ((j['items'] as List?) ?? [])
        .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}

const orderStatusLabels = <String, String>{
  'pending': 'En attente',
  'confirmed': 'Confirmée',
  'ready': 'Prête',
  'delivered': 'Livrée',
  'cancelled': 'Annulée',
};

const paymentStatusLabels = <String, String>{
  'pending': 'À payer',
  'paid': 'Payée',
  'failed': 'Paiement échoué',
  'refunded': 'Remboursée',
};

String operatorLabel(String? method) => switch (method) {
  'orange' => 'Orange Money',
  'moov' => 'Moov Money',
  _ => '-',
};

String formatDateTime(DateTime? d) {
  if (d == null) return '';
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.day)}/${two(d.month)}/${d.year} ${two(d.hour)}:${two(d.minute)}';
}
