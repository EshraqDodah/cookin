// features/customer/home/widgets/restaurant_list.dart
import 'package:cookin/features/chef/products/models/product_model.dart';
import 'package:cookin/features/chef/restaurant/model/restaurant_model.dart';
import 'package:cookin/features/customer/home/widgets/home_restaurant_card.dart';
import 'package:cookin/features/customer/restaurant/pages/restaurant_details_page.dart';
import 'package:flutter/material.dart';

class RestaurantList extends StatelessWidget {
  final List<Restaurant> restaurants;
  final List<Product> products;
  final Map<String, String> categoriesMap;

  const RestaurantList({
    super.key,
    required this.restaurants,
    required this.products,
    required this.categoriesMap,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: restaurants.length,
      itemBuilder: (context, index) {
        final restaurant = restaurants[index];

        final restaurantProducts = products
            .where((p) => p.restaurantId == restaurant.id)
            .toList();

        final categoryNames = restaurantProducts
            .map((p) => categoriesMap[p.categoryId] ?? '')
            .where((name) => name.isNotEmpty)
            .toSet()
            .take(3)
            .join(' - ');

        return InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RestaurantDetailsPage(restaurant: restaurant),
              ),
            );
          },
          child: HomeRestaurantCard(
            restaurant: restaurant,
            categoryNames: categoryNames,
          ),
        );
      },
    );
  }
}
