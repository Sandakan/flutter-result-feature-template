import 'dart:async';
import 'package:dio/dio.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../core/exceptions/app_exception.dart';
import '../../../core/utils/result.dart';
import '../../../data/dio_client.dart';
import 'food.dart';

part 'food_repository.g.dart';

class FoodRepository {
  // ignore: unused_field
  final Dio _dio;
  FoodRepository(this._dio);

  // A local in-memory store so that the template actually works and shows live updates
  final List<Food> _inMemoryFoods = [
    const Food(name: 'Kothu Roti', priceLkr: 850.0),
    const Food(name: 'Egg Hoppers', priceLkr: 300.0),
    const Food(name: 'Chicken Curry', priceLkr: 1200.0),
  ];

  final _controller = StreamController<List<Food>>.broadcast();

  Stream<List<Food>> watchFoodsByCategory(String category) {
    // Seed initial data asynchronously after subscription
    scheduleMicrotask(() {
      if (!_controller.isClosed) {
        _controller.add(List.unmodifiable(_inMemoryFoods));
      }
    });
    return _controller.stream;
  }

  Future<Result<String, AppException>> savePlate(String name, double priceLkr) async {
    try {
      // We simulate network latency
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (name.trim().isEmpty) {
        return const Failure(AppException(AppErrorCode.unknown));
      }
      
      if (_inMemoryFoods.any((f) => f.name.toLowerCase() == name.toLowerCase().trim())) {
        return const Failure(AppException(AppErrorCode.duplicateItem));
      }

      final newFood = Food(name: name.trim(), priceLkr: priceLkr);
      _inMemoryFoods.add(newFood);
      _controller.add(List.unmodifiable(_inMemoryFoods));

      return const Success('Plate saved successfully');
    } catch (e) {
      return const Failure(AppException(AppErrorCode.serverError));
    }
  }
}

@riverpod
FoodRepository foodRepository(FoodRepositoryRef ref) {
  final dioClient = ref.watch(dioProvider);
  return FoodRepository(dioClient);
}

@riverpod
Stream<List<Food>> apiPlatesByCategory(ApiPlatesByCategoryRef ref, String category) {
  final repository = ref.watch(foodRepositoryProvider);
  return repository.watchFoodsByCategory(category);
}
