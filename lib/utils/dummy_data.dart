import '../models/coffee.dart';

final List<Coffee> coffeeList = [
  Coffee(
    id: '1',
    name: 'Arabica Gayo',
    origin: 'Aceh, Indonesia',
    flavor: 'Fruity, Smooth',
    acidity: 'Medium',
    image: 'https://images.unsplash.com/photo-1559056199-641a0ac8b55e?w=500',
    price: 45000,
    description:
        'Kopi Arabica Gayo berasal dari dataran tinggi Aceh dengan cita rasa fruity yang khas dan body yang smooth. Cocok untuk pour over dan cold brew.',
    defaultRating: 4.8,
  ),
  Coffee(
    id: '2',
    name: 'Robusta Lampung',
    origin: 'Lampung, Indonesia',
    flavor: 'Strong, Bitter',
    acidity: 'Low',
    image: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=500',
    price: 35000,
    description:
        'Robusta dari Lampung memiliki karakter yang kuat dengan rasa bitter yang pekat. Ideal untuk espresso dan kopi susu.',
    defaultRating: 4.3,
  ),
  Coffee(
    id: '3',
    name: 'Toraja Sapan',
    origin: 'Sulawesi, Indonesia',
    flavor: 'Earthy, Herbal',
    acidity: 'Medium',
    image: 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=500',
    price: 52000,
    description:
        'Kopi legendaris dari Tana Toraja dengan karakter earthy dan herbal. Salah satu kopi premium Indonesia yang terkenal di dunia.',
    defaultRating: 4.9,
  ),
  Coffee(
    id: '4',
    name: 'Java Preanger',
    origin: 'Jawa Barat, Indonesia',
    flavor: 'Sweet, Chocolate',
    acidity: 'Low',
    image: 'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=500',
    price: 42000,
    description:
        'Kopi dari Priangan dengan rasa manis dan hint cokelat yang lembut. Sangat cocok untuk penikmat kopi yang suka rasa mild.',
    defaultRating: 4.6,
  ),
  Coffee(
    id: '5',
    name: 'Bali Kintamani',
    origin: 'Bali, Indonesia',
    flavor: 'Citrus, Fresh',
    acidity: 'High',
    image: 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=500',
    price: 48000,
    description:
        'Kopi Kintamani memiliki karakter citrus yang segar dengan tingkat keasaman yang tinggi. Diproses dengan teknik natural untuk rasa yang lebih kompleks.',
    defaultRating: 4.7,
  ),
  Coffee(
    id: '6',
    name: 'Flores Bajawa',
    origin: 'NTT, Indonesia',
    flavor: 'Spicy, Woody',
    acidity: 'Medium',
    image: 'https://images.unsplash.com/photo-1511537190424-bbbab87ac5eb?w=500',
    price: 50000,
    description:
        'Kopi dari Flores dengan karakter spicy dan woody yang unik. Cocok untuk yang mencari pengalaman rasa kopi eksotis.',
    defaultRating: 4.5,
  ),
  Coffee(
    id: '7',
    name: 'Sumatra Mandheling',
    origin: 'Sumatra Utara, Indonesia',
    flavor: 'Bold, Syrupy',
    acidity: 'Low',
    image: 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=500',
    price: 46000,
    description:
        'Mandheling terkenal dengan body yang full dan rasa syrupy. Salah satu kopi Indonesia yang paling populer di pasar internasional.',
    defaultRating: 4.8,
  ),
  Coffee(
    id: '8',
    name: 'Papua Wamena',
    origin: 'Papua, Indonesia',
    flavor: 'Floral, Berry',
    acidity: 'Medium-High',
    image: 'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?w=500',
    price: 55000,
    description:
        'Kopi dari dataran tinggi Wamena dengan karakter floral dan berry yang eksotis. Limited edition dan sangat dicari pecinta specialty coffee.',
    defaultRating: 4.9,
  ),
];

final List<String> carouselBanners = [
  'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=800',
  'https://images.unsplash.com/photo-1447933601403-0c6688de566e?w=800',
  'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=800',
];

final List<String> coffeeCategories = [
  'Semua',
  'Arabica',
  'Robusta',
  'Specialty',
  'Signature',
];
