import 'product.dart';

class SaleLineItem {
  const SaleLineItem({
    required this.product,
    required this.quantity,
    required this.unitPriceWithVat,
  });

  final Product product;
  final int quantity;
  final double unitPriceWithVat;

  double get subtotalWithVat => quantity * unitPriceWithVat;

  SaleLineItem copyWith({int? quantity}) => SaleLineItem(
        product: product,
        quantity: quantity ?? this.quantity,
        unitPriceWithVat: unitPriceWithVat,
      );
}
