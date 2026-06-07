import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/exceptions/app_exception.dart';
import '../../../core/utils/result.dart';
import '../data_providers/food_repository.dart';
import '../screen_states/food_screen_state.dart';

part 'food_screen_notifier.g.dart';

@riverpod
class FoodScreenNotifier extends _$FoodScreenNotifier {
  @override
  FoodScreenState build(String routeCategory) {
    // 1. Watch raw API provider data streams automatically using family parameters
    final apiPlatesAsync = ref.watch(apiPlatesByCategoryProvider(routeCategory));
    
    // 2. Compute a downstream projection using our active Driver filter
    final filteredPlates = apiPlatesAsync.whenData((foods) {
      final query = stateOrNull?.searchQuery.toLowerCase() ?? '';
      if (query.isEmpty) return foods;
      return foods.where((f) => f.name.toLowerCase().contains(query)).toList();
    });

    return FoodScreenState(
      searchQuery: stateOrNull?.searchQuery ?? '',
      foodsData: filteredPlates,
      isSaving: false,
    );
  }

  void updateSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  Future<Result<String, AppException>> submitNewPlate({
    required String name,
    required double priceLkr,
  }) async {
    state = state.copyWith(isSaving: true);
    final result = await ref.read(foodRepositoryProvider).savePlate(name, priceLkr);
    state = state.copyWith(isSaving: false);
    return result;
  }
}
