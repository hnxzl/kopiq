import '../models/coffee.dart';
import '../models/coffee_model.dart';

Coffee coffeeModelToCoffee(CoffeeModel m) {
  return Coffee(
    id: m.id,
    name: m.name,
    origin: m.origin,
    flavor: m.flavor,
    acidity: m.acidity,
    image: m.imageUrl,
    price: m.price,
    description: m.description,
  );
}
