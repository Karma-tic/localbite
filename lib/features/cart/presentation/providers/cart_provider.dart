import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localbite/data/models/cart_item_model.dart';
import 'package:localbite/data/models/menu_item_model.dart';

final cartProvider = NotifierProvider<CartNotifier, List<CartItemModel>>(() {
  return CartNotifier();
});

class CartNotifier extends Notifier<List<CartItemModel>> {
  @override
  List<CartItemModel> build() {
    return [];
  }

  void addItem(MenuItemModel item) {
    final existingIndex = state.indexWhere((element) => element.menuItemId == item.id);
    if (existingIndex != -1) {
      incrementItem(item.id);
    } else {
      state = [
        ...state,
        CartItemModel(
          id: DateTime.now().toString(),
          menuItemId: item.id,
          name: item.name,
          price: item.price,
          quantity: 1,
          imageUrl: item.imageUrl,
        )
      ];
    }
  }

  void incrementItem(String menuItemId) {
    state = [
      for (final item in state)
        if (item.menuItemId == menuItemId)
          item.copyWith(quantity: item.quantity + 1)
        else
          item
    ];
  }

  void removeItem(String menuItemId) {
    final existingIndex = state.indexWhere((element) => element.menuItemId == menuItemId);
    if (existingIndex != -1) {
      if (state[existingIndex].quantity > 1) {
        state = [
          for (int i = 0; i < state.length; i++)
            if (i == existingIndex)
              state[i].copyWith(quantity: state[i].quantity - 1)
            else
              state[i]
        ];
      } else {
        state = state.where((element) => element.menuItemId != menuItemId).toList();
      }
    }
  }

  void clearCart() {
    state = [];
  }

  double get totalAmount => state.fold(0, (sum, item) => sum + (item.price * item.quantity));
  int get totalItems => state.fold(0, (sum, item) => sum + item.quantity);
}
