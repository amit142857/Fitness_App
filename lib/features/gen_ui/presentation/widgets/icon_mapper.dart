import 'package:material_ui/material_ui.dart';

/// Maps JSON string icon tokens into Material [IconData] safely.
IconData mapGenUiIcon(String name) {
  return switch (name.toLowerCase()) {
    'wallet' => Icons.account_balance_wallet_rounded,
    'speed' => Icons.speed_rounded,
    'sunny' => Icons.wb_sunny_rounded,
    'timer' => Icons.timer_rounded,
    'fitness' || 'fitness_center' => Icons.fitness_center_rounded,
    'fire' => Icons.local_fire_department_rounded,
    'hotel' => Icons.hotel_rounded,
    'kayaking' => Icons.kayaking_rounded,
    'restaurant' => Icons.restaurant_rounded,
    'wb_twilight' => Icons.wb_twilight_rounded,
    'water' => Icons.water_rounded,
    'hiking' => Icons.hiking_rounded,
    'coffee' => Icons.local_cafe_rounded,
    'shopping_bag' => Icons.shopping_bag_rounded,
    'directions_run' => Icons.directions_run_rounded,
    'self_improvement' => Icons.self_improvement_rounded,
    'analytics' => Icons.analytics_rounded,
    'place' => Icons.place_rounded,
    _ => Icons.auto_awesome_rounded,
  };
}
