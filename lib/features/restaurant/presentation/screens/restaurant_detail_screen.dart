import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localbite/data/models/menu_item_model.dart';
import 'package:localbite/features/cart/presentation/providers/cart_provider.dart';

import 'package:localbite/core/router/app_router.dart';

class RestaurantDetailScreen extends ConsumerWidget {
  final String restaurantId;

  const RestaurantDetailScreen({
    super.key,
    required this.restaurantId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final cartNotifier = ref.read(cartProvider.notifier);
    final totalItems = cartNotifier.totalItems;
    final totalAmount = cartNotifier.totalAmount;

    final dummyMenu = List.generate(
      5,
      (index) => MenuItemModel(
        id: 'm_${restaurantId}_$index',
        restaurantId: restaurantId,
        name: 'Delicious Dish ${index + 1}',
        description: 'Tasty description for dish ${index + 1}',
        price: 150.0 + (index * 20),
        imageUrl: '',
        category: 'Fast Food',
        isVeg: index % 2 == 0,
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text('Restaurant $restaurantId')),
      body: Stack(
        children: [
          ListView.builder(
            padding: EdgeInsets.only(bottom: totalItems > 0 ? 100 : 16),
            itemCount: dummyMenu.length,
            itemBuilder: (context, index) {
              final item = dummyMenu[index];
              final cartItemIndex = cart.indexWhere((c) => c.menuItemId == item.id);
              final quantity = cartItemIndex != -1 ? cart[cartItemIndex].quantity : 0;

              return ListTile(
                title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('₹${item.price} • ${item.isVeg ? "Veg" : "Non-Veg"}'),
                trailing: quantity == 0
                  ? ElevatedButton(
                      onPressed: () => ref.read(cartProvider.notifier).addItem(item),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.orange,
                        side: const BorderSide(color: Colors.orange),
                        elevation: 0,
                      ),
                      child: const Text('ADD'),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => ref.read(cartProvider.notifier).removeItem(item.id),
                            icon: const Icon(Icons.remove, color: Colors.white, size: 20),
                          ),
                          Text('$quantity', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          IconButton(
                            onPressed: () => ref.read(cartProvider.notifier).addItem(item),
                            icon: const Icon(Icons.add, color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    ),
              );
            },
          ),
          if (totalItems > 0)
            Positioned(
              bottom: 24,
              left: 16,
              right: 16,
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, AppRouter.cart),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF60B246), // Swiggy green
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$totalItems ${totalItems == 1 ? "ITEM" : "ITEMS"}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '₹$totalAmount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: const [
                          Text(
                            'VIEW CART',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.shopping_bag_outlined, color: Colors.white),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
