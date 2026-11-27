
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/product.dart';
import 'cart_event.dart';
import 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  CartBloc() : super(const CartState()) {
    on<AddProductEvent>(_onAddProduct);
    on<DecreaseProductEvent>(_onDecreaseProduct);
    on<RemoveProductEvent>(_onRemoveProduct);
    on<ClearCartEvent>(_onClearCart);
  }

  void _onAddProduct(
      AddProductEvent event,
      Emitter<CartState> emit,
      ) {
    final items = List<Product>.from(state.items);
    final quantities = Map<int, int>.from(state.quantities);

    if (!items.any((item) => item.id == event.product.id)) {
      items.add(event.product);
      quantities[event.product.id] = 1;
    } else {
      quantities[event.product.id] =
          (quantities[event.product.id] ?? 0) + 1;
    }

    emit(_createState(items, quantities));
  }

  void _onDecreaseProduct(
      DecreaseProductEvent event,
      Emitter<CartState> emit,
      ) {
    final items = List<Product>.from(state.items);
    final quantities = Map<int, int>.from(state.quantities);

    final currentQuantity = quantities[event.productId] ?? 0;

    if (currentQuantity <= 1) {
      items.removeWhere(
            (product) => product.id == event.productId,
      );
      quantities.remove(event.productId);
    } else {
      quantities[event.productId] = currentQuantity - 1;
    }

    emit(_createState(items, quantities));
  }

  void _onRemoveProduct(
      RemoveProductEvent event,
      Emitter<CartState> emit,
      ) {
    final items = state.items
        .where((product) => product.id != event.productId)
        .toList();

    final quantities = Map<int, int>.from(state.quantities);
    quantities.remove(event.productId);

    emit(_createState(items, quantities));
  }

  void _onClearCart(
      ClearCartEvent event,
      Emitter<CartState> emit,
      ) {
    emit(const CartState());
  }

  CartState _createState(
      List<Product> items,
      Map<int, int> quantities,
      ) {
    final totalPrice = items.fold<double>(
      0,
          (total, product) {
        return total +
            product.price * (quantities[product.id] ?? 0);
      },
    );

    final count = quantities.values.fold<int>(
      0,
          (sum, quantity) => sum + quantity,
    );

    return CartState(
      items: List.unmodifiable(items),
      quantities: Map.unmodifiable(quantities),
      totalPrice: totalPrice,
      count: count,
    );
  }
}
