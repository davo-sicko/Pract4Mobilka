import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/city_service.dart';
import '../services/city_store.dart';
import 'api_client.dart';

final getIt = GetIt.instance;

/// Регистрирует клиент Dio, сервис городов и локальное хранилище через GetIt.
Future<void> setupLocator() async {
  final preferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<Dio>(createDio);
  getIt.registerLazySingleton<CityService>(() => CityService(getIt<Dio>()));
  getIt.registerLazySingleton<CityStore>(() => CityStore(preferences));
}
