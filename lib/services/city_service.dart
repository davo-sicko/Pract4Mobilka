import 'package:dio/dio.dart';
import '../models/city.dart';

class CityService {
  CityService(this.dio);
  final Dio dio;

  /// Ищет город по названию и необязательному коду страны без платных параметров.
  Future<List<City>> search(String name, String country) async {
    final response = await dio.get<List<dynamic>>(
      'city',
      queryParameters: {
        'name': name.trim(),
        if (country.isNotEmpty) 'country': country,
      },
    );
    return (response.data ?? [])
        .map((item) => City.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
