import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localbite/data/models/restaurant_model.dart';

// Dummy Data
final allRestaurantsProvider = Provider<List<RestaurantModel>>((ref) {
  return [
    const RestaurantModel(
      id: '1',
      name: 'The Burger Club',
      imageUrl: '',
      rating: 4.5,
      deliveryTime: '25-30 mins',
      categories: ['Burger', 'Fast Food'],
      address: 'Arera Colony, Bhopal',
    ),
    const RestaurantModel(
      id: '2',
      name: 'Spice Garden',
      imageUrl: '',
      rating: 4.2,
      deliveryTime: '35-40 mins',
      categories: ['Indian', 'Main Course'],
      address: 'MP Nagar, Bhopal',
    ),
    const RestaurantModel(
      id: '3',
      name: 'Pizza Hut',
      imageUrl: '',
      rating: 4.0,
      deliveryTime: '20-25 mins',
      categories: ['Pizza', 'Italian'],
      address: 'Gulmohar, Bhopal',
    ),
    const RestaurantModel(
      id: '4',
      name: 'Chinatown',
      imageUrl: '',
      rating: 4.3,
      deliveryTime: '30-35 mins',
      categories: ['Chinese', 'Fast Food'],
      address: 'Indrapuri, Bhopal',
    ),
    const RestaurantModel(
      id: '5',
      name: 'Biryani Blues',
      imageUrl: '',
      rating: 4.6,
      deliveryTime: '40-45 mins',
      categories: ['Biryani', 'Indian'],
      address: 'Koh-e-fiza, Bhopal',
    ),
    const RestaurantModel(
      id: '6',
      name: 'The Dessert Heaven',
      imageUrl: '',
      rating: 4.8,
      deliveryTime: '15-20 mins',
      categories: ['Desserts', 'Ice Cream'],
      address: 'New Market, Bhopal',
    ),
    const RestaurantModel(
      id: '7',
      name: 'Cafe Coffee Day',
      imageUrl: '',
      rating: 4.1,
      deliveryTime: '20-25 mins',
      categories: ['Coffee', 'Snacks'],
      address: 'Bawadiya Kalan, Bhopal',
    ),
    const RestaurantModel(
      id: '8',
      name: 'South Indian Hub',
      imageUrl: '',
      rating: 4.4,
      deliveryTime: '25-30 mins',
      categories: ['South Indian', 'Breakfast'],
      address: 'Misrod, Bhopal',
    ),
  ];
});

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() {
  return SearchQueryNotifier();
});

class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }
}

final filteredRestaurantsProvider = Provider<List<RestaurantModel>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase();
  final restaurants = ref.watch(allRestaurantsProvider);

  if (query.isEmpty) return restaurants;

  return restaurants.where((restaurant) {
    final nameMatch = restaurant.name.toLowerCase().contains(query);
    final categoryMatch = restaurant.categories.any((c) => c.toLowerCase().contains(query));
    final addressMatch = restaurant.address.toLowerCase().contains(query);
    return nameMatch || categoryMatch || addressMatch;
  }).toList();
});
