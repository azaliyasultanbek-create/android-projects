import 'package:equatable/equatable.dart';
import '../../models/product.dart';
class CartState extends Equatable {
  final List<Product> items;
  final Map<int, int> quantities;
  final double totalPrice;
  final int count;
  const CartState({
    this.items = const [],
    this.quantities = const {},
    this.totalPrice = 0,
    this.count = 0,
  });
  int quantityFor(Product product) {
    return quantities[product.id] ?? 0;
  }
  @override
  List<Object?> get props => [
    items,
    quantities,
    totalPrice,
    count,
  ];
}