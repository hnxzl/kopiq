import 'package:get/get.dart';
import '../models/coffee.dart';

class CoffeeController extends GetxController {
  var favorites = <Coffee>[].obs;
  var ratings = <String, double>{}.obs;
  var selectedCategory = 'Semua'.obs;
  var searchQuery = ''.obs;

  void toggleFavorite(Coffee coffee) {
    if (favorites.any((c) => c.id == coffee.id)) {
      favorites.removeWhere((c) => c.id == coffee.id);
    } else {
      favorites.add(coffee);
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

  // Get filtered coffee list based on selected category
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
