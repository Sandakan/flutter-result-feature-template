import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data_providers/food.dart';

part 'food_screen_state.freezed.dart';

@freezed
class FoodScreenState with _$FoodScreenState {
  const factory FoodScreenState({
    required String searchQuery,
    required AsyncValue<List<Food>> foodsData,
    required bool isSaving,
  }) = _FoodScreenState;
}
