class Product {
  const Product({
    required this.id,
    required this.name,
    required this.supplier,
    required this.stock,
    required this.minimumStock,
    required this.costWithVat,
    required this.retailWithVat,
    required this.partnerWithVat,
  });

  final int id;
  final String name;
  final String supplier;
  final int stock;
  final int minimumStock;
  final double costWithVat;
  final double retailWithVat;
  final double partnerWithVat;

  bool get isLowStock => stock <= minimumStock;

  factory Product.fromMap(Map<String, Object?> map) => Product(
        id: _toInt(map['id']),
        name: map['nombre']?.toString() ?? '',
        supplier: map['proveedor']?.toString() ?? '',
        stock: _toInt(map['stock']),
        minimumStock: _toInt(map['stock_minimo']),
        costWithVat: _toDouble(map['coste_con_iva']),
        retailWithVat: _toDouble(map['pvp_con_iva']),
        partnerWithVat: _toDouble(map['colaborador_con_iva']),
      );

  Map<String, Object?> toMap() => {
        'nombre': name,
        'proveedor': supplier,
        'stock': stock,
        'stock_minimo': minimumStock,
        'coste_con_iva': costWithVat,
        'pvp_con_iva': retailWithVat,
        'colaborador_con_iva': partnerWithVat,
      };
}

int _toInt(Object? value) => int.tryParse(value?.toString() ?? '') ?? 0;

double _toDouble(Object? value) =>
    double.tryParse(value?.toString().replaceAll(',', '.') ?? '') ?? 0;
