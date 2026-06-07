import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import '../../features/foods/screens/food_screen.dart';

part 'routing.g.dart';

@TypedGoRoute<FoodRoute>(
  path: '/foods/:category',
)
class FoodRoute extends GoRouteData {
  final String category;
  const FoodRoute({required this.category});

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return FoodScreen(category: category);
  }
}

final goRouter = GoRouter(
  initialLocation: '/foods/all',
  routes: $appRoutes,
);
