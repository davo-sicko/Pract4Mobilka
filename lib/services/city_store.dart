import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/city.dart';

class CityStore extends ChangeNotifier {
  CityStore(this.preferences) {
    for (final item
        in preferences.getStringList('favorite_cities') ?? <String>[]) {
      try {
        favorites.add(City.fromJson(jsonDecode(item) as Map<String, dynamic>));
      } catch (_) {
        /* Пропускаем повреждённую запись, сохраняя остальные города. */
      }
    }
  }
  final SharedPreferences preferences;
  final List<City> favorites = [];
  final List<City> comparison = [];

  /// Проверяет, сохранён ли город в избранном.
  bool isFavorite(City city) => favorites.any((item) => item.id == city.id);

  /// Сохраняет обновлённое избранное и сообщает интерфейсу об изменениях.
  Future<void> toggleFavorite(City city) async {
    final next = List<City>.of(favorites);
    if (isFavorite(city)) {
      next.removeWhere((item) => item.id == city.id);
    } else {
      next.add(city);
    }
    final saved = await preferences.setStringList(
      'favorite_cities',
      next.map((item) => jsonEncode(item.toJson())).toList(),
    );
    if (!saved) {
      throw Exception('Не удалось сохранить избранное');
    }
    favorites
      ..clear()
      ..addAll(next);
    notifyListeners();
  }

  /// Добавляет город в сравнение или убирает его; одновременно доступны два города.
  void toggleComparison(City city) {
    if (comparison.any((item) => item.id == city.id)) {
      comparison.removeWhere((item) => item.id == city.id);
    } else if (comparison.length < 2) {
      comparison.add(city);
    }
    notifyListeners();
  }
}
