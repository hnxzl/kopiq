import 'package:get/get.dart';
import '../models/coffee.dart';
import '../models/coffee_model.dart';
import 'favorite_controller.dart';

class CoffeeController extends GetxController {
  var favorites = <Coffee>[].obs;
  var ratings = <String, double>{}.obs;
  var selectedCategory = 'Semua'.obs;
  var searchQuery = ''.obs;

  void toggleFavorite(Coffee coffee) async {
    try {
      final favCtrl = Get.find<FavoriteController>();
      final model = CoffeeModel(
        id: coffee.id,
        name: coffee.name,
        origin: coffee.origin,
        flavor: coffee.flavor,
        acidity: coffee.acidity,
        imageUrl: coffee.image,
        price: coffee.price,
        description: coffee.description,
      );

      await favCtrl.toggleFavorite(model);
      if (favCtrl.isFavorite(model.id)) {
        if (!favorites.any((c) => c.id == coffee.id)) {
          favorites.add(coffee);
        }
      } else {
        favorites.removeWhere((c) => c.id == coffee.id);
      }
      return;
    } catch (_) {
      if (favorites.any((c) => c.id == coffee.id)) {
        favorites.removeWhere((c) => c.id == coffee.id);
      } else {
        favorites.add(coffee);
      }
    }
  }

  bool isFavorite(Coffee coffee) {
    return favorites.any((c) => c.id == coffee.id);
  }

  void setRating(Coffee coffee, double rating) {
    ratings[coffee.id] = rating;
  }

  double getRating(Coffee coffee) {
    return ratings[coffee.id] ?? coffee.defaultRating;
  }

  void setCategory(String category) {
    selectedCategory.value = category;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query;
  }

  List<Coffee> getFilteredCoffee(List<Coffee> coffeeList) {
    final selectedCat = selectedCategory.value;

    if (selectedCat == 'Semua') {
      return coffeeList;
    }

    return coffeeList.where((coffee) {
      if (selectedCat == 'Arabica') {
        return coffee.name.toLowerCase().contains('arabica');
      } else if (selectedCat == 'Robusta') {
        return coffee.name.toLowerCase().contains('robusta');
      } else if (selectedCat == 'Specialty') {
        return coffee.price > 50000;
      } else if (selectedCat == 'Signature') {
        return coffee.defaultRating >= 4.7;
      }
      return true;
    }).toList();
  }
}
