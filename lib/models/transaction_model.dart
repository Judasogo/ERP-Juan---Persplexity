class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.type,
    required this.productId,
    required this.productName,
    required this.contactName,
    required this.quantity,
    required this.totalWithVat,
    required this.paymentStatus,
    required this.date,
    required this.saleReference,
  });

  final int id;
  final String type;
  final int productId;
  final String productName;
  final String contactName;
  final int quantity;
  final double totalWithVat;
  final String paymentStatus;
  final DateTime date;
  final String saleReference;

  bool get isSale => type == 'VENTA';
  bool get isPaid => paymentStatus == 'COBRADO';

  factory TransactionModel.fromMap(Map<String, Object?> map) {
    final dateString = map['fecha_iso']?.toString() ?? '';
    return TransactionModel(
      id: _safeInt(map['id']),
      type: map['tipo']?.toString() ?? 'VENTA',
      productId: _safeInt(map['producto_id']),
      productName: map['producto_nombre']?.toString() ?? '',
      contactName: map['contacto_nombre']?.toString() ?? '',
      quantity: _safeInt(map['cantidad']),
      totalWithVat: _safeDouble(map['total_con_iva']),
      paymentStatus: map['estado_pago']?.toString() ?? 'COBRADO',
      date: DateTime.tryParse(dateString) ?? DateTime.now(),
      saleReference: map['venta_ref']?.toString() ?? '',
    );
  }
}

int _safeInt(Object? value) => int.tryParse(value?.toString() ?? '') ?? 0;

double _safeDouble(Object? value) =>
    double.tryParse(value?.toString().replaceAll(',', '.') ?? '') ?? 0;
