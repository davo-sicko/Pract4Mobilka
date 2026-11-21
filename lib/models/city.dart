class City {
  const City({
    required this.name,
    required this.country,
    required this.population,
    required this.latitude,
    required this.longitude,
    required this.isCapital,
  });
  final String name, country;
  final int population;
  final double latitude, longitude;
  final bool isCapital;

  /// Преобразует ответ API или сохранённый JSON в модель города.
  factory City.fromJson(Map<String, dynamic> json) => City(
    name: json['name'] as String,
    country: json['country'] as String,
    population: (json['population'] as num).toInt(),
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    isCapital: json['is_capital'] as bool,
  );

  /// Возвращает стабильный идентификатор города для избранного.
  String get id => '$country:$name:$latitude:$longitude';

  /// Сериализует город для сохранения на устройстве.
  Map<String, dynamic> toJson() => {
    'name': name,
    'country': country,
    'population': population,
    'latitude': latitude,
    'longitude': longitude,
    'is_capital': isCapital,
  };
}
