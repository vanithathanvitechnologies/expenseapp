import 'package:flutter/material.dart';

class IconHelper {
  static final Map<String, IconData> iconMap = {
    'restaurant': Icons.restaurant_rounded,
    'directions_car': Icons.directions_car_rounded,
    'shopping_cart': Icons.shopping_cart_rounded,
    'receipt_long': Icons.receipt_long_rounded,
    'shopping_bag': Icons.shopping_bag_rounded,
    'medical_services': Icons.medical_services_rounded,
    'movie': Icons.movie_rounded,
    'school': Icons.school_rounded,
    'flight': Icons.flight_rounded,
    'fitness_center': Icons.fitness_center_rounded,
    'home': Icons.home_rounded,
    'electrical_services': Icons.electrical_services_rounded,
    'local_gas_station': Icons.local_gas_station_rounded,
    'sports_esports': Icons.sports_esports_rounded,
    'pets': Icons.pets_rounded,
    'work': Icons.work_rounded,
    'badge': Icons.badge_rounded,
    'volunteer_activism': Icons.volunteer_activism_rounded,
    'menu_book': Icons.menu_book_rounded,
    'card_giftcard': Icons.card_giftcard_rounded,
    'face': Icons.face_rounded,
    'build': Icons.build_rounded,
    'payments': Icons.payments_rounded,
    'storefront': Icons.storefront_rounded,
    'trending_up': Icons.trending_up_rounded,
    'account_balance_wallet': Icons.account_balance_wallet_rounded,
    'savings': Icons.savings_rounded,
    'laptop_mac': Icons.laptop_mac_rounded,
    'more_horiz': Icons.more_horiz_rounded,
    'category': Icons.category_rounded,
  };

  static IconData getIcon(String? iconName) {
    if (iconName == null) return Icons.category_rounded;
    final cleanName = iconName.split('__u').first;
    return iconMap[cleanName] ?? Icons.category_rounded;
  }

  static Color parseColor(String? hexString, {Color defaultColor = Colors.blue}) {
    if (hexString == null || hexString.isEmpty) return defaultColor;
    try {
      final buffer = StringBuffer();
      if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
      buffer.write(hexString.replaceFirst('#', ''));
      return Color(int.parse(buffer.toString(), radix: 16));
    } catch (_) {
      return defaultColor;
    }
  }

  static String colorToHex(Color color) {
    return '#${color.value.toRadixString(16).substring(2).toUpperCase()}';
  }

  static final List<String> availableIcons = [
    'restaurant',
    'directions_car',
    'shopping_cart',
    'receipt_long',
    'shopping_bag',
    'medical_services',
    'movie',
    'school',
    'flight',
    'fitness_center',
    'home',
    'electrical_services',
    'local_gas_station',
    'sports_esports',
    'pets',
    'work',
    'badge',
    'volunteer_activism',
    'menu_book',
    'card_giftcard',
    'face',
    'build',
    'payments',
    'storefront',
    'trending_up',
    'account_balance_wallet',
    'savings',
    'laptop_mac',
    'more_horiz',
    'category',
  ];

  static final List<Color> availableColors = [
    const Color(0xFFEF4444), // Red
    const Color(0xFFF97316), // Orange
    const Color(0xFFF59E0B), // Amber
    const Color(0xFF10B981), // Emerald
    const Color(0xFF06B6D4), // Cyan
    const Color(0xFF3B82F6), // Blue
    const Color(0xFF6366F1), // Indigo
    const Color(0xFF8B5CF6), // Purple
    const Color(0xFFEC4899), // Pink
    const Color(0xFF64748B), // Slate
  ];
}
