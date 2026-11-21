import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/locator.dart';
import '../models/city.dart';
import '../services/city_service.dart';
import '../services/city_store.dart';

class CitiesPage extends StatefulWidget {
  const CitiesPage({super.key});

  /// Создаёт состояние экрана поиска, избранного и сравнения.
  @override
  State<CitiesPage> createState() => _CitiesPageState();
}

class _CitiesPageState extends State<CitiesPage> {
  final query = TextEditingController();
  final store = getIt<CityStore>();
  List<City> results = [];
  String country = '', message = '';
  bool loading = false, searched = false;
  int tab = 0;

  /// Освобождает контроллер поля поиска при закрытии экрана.
  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  /// Выполняет поиск и переводит сетевые ошибки в понятные сообщения.
  Future<void> search() async {
    if (loading) return;
    if (query.text.trim().isEmpty) {
      setState(() => message = 'Введите название города, например Moscow.');
      return;
    }
    if (apiKey.isEmpty) {
      setState(
        () => message =
            'Не задан API-ключ. Вставьте его в lib/core/api_config.dart и перезапустите приложение.',
      );
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      loading = true;
      message = '';
      results = [];
      searched = true;
    });
    try {
      final cities = await getIt<CityService>().search(query.text, country);
      if (mounted) setState(() => results = cities);
    } on DioException catch (error) {
      final status = error.response?.statusCode;
      if (mounted) {
        setState(
          () => message = switch (status) {
            401 || 403 => 'Проверьте API-ключ и доступ к City API.',
            429 => 'Лимит запросов исчерпан. Попробуйте позже.',
            _ =>
              'Не удалось получить города. Проверьте интернет и повторите поиск.',
          },
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () =>
              message = 'Не удалось обработать ответ сервера. Повторите поиск.',
        );
      }
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  /// Сохраняет избранное и показывает ошибку записи при необходимости.
  Future<void> favorite(City city) async {
    try {
      await store.toggleFavorite(city);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Не удалось сохранить избранное.')),
        );
      }
    }
  }

  /// Переключает участие города в сравнении с ограничением в два города.
  void compare(City city) {
    if (store.comparison.length == 2 &&
        !store.comparison.any((item) => item.id == city.id)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Сначала уберите один город из сравнения.'),
        ),
      );
      return;
    }
    store.toggleComparison(city);
  }

  /// Открывает карточку с населением, координатами и статусом столицы.
  void details(City city) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.location_city, size: 48),
                const SizedBox(height: 16),
                Text(
                  city.name,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 16),
                ...facts(city),
                const SizedBox(height: 16),
                const Text('Источник: API Ninjas • City API'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Формирует строки характеристик города для карточки и сравнения.
  List<Widget> facts(City city) => [
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Страна (ISO)'),
      trailing: Text(city.country),
    ),
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Население'),
      subtitle: Text('${city.population} чел.'),
    ),
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Координаты'),
      subtitle: Text(
        '${city.latitude.toStringAsFixed(4)}, ${city.longitude.toStringAsFixed(4)}',
      ),
    ),
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Столица'),
      trailing: Text(city.isCapital ? 'Да' : 'Нет'),
    ),
  ];

  /// Строит карточку города с действиями избранного и сравнения.
  Widget cityCard(City city) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          ListTile(
            onTap: () => details(city),
            leading: const CircleAvatar(child: Icon(Icons.location_city)),
            title: Text(city.name),
            subtitle: Text('${city.country} • ${city.population} жителей'),
            trailing: const Icon(Icons.chevron_right),
          ),
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => favorite(city),
                icon: Icon(
                  store.isFavorite(city)
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                ),
                label: const Text('Избранное'),
              ),
              TextButton.icon(
                onPressed: () => compare(city),
                icon: Icon(
                  store.comparison.any((item) => item.id == city.id)
                      ? Icons.check_circle
                      : Icons.compare_arrows,
                ),
                label: const Text('Сравнить'),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  /// Отображает поиск, сохранённые города и адаптивное сравнение.
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('Города мира'), centerTitle: false),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Поиск',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            label: 'Избранное',
          ),
          NavigationDestination(
            icon: Icon(Icons.compare_arrows),
            label: 'Сравнение',
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  [
                    'Откройте новый город',
                    'Ваши сохранённые места',
                    'Два города — один взгляд',
                  ][tab],
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                if (tab == 0) ...[
                  const Text(
                    'Узнайте население, координаты и статус столицы. Названия вводите на английском.',
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: query,
                    onSubmitted: (_) => search(),
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      labelText: 'Название города',
                      hintText: 'Например, London',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: country,
                    decoration: const InputDecoration(
                      labelText: 'Страна',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(value: '', child: Text('Все страны')),
                      DropdownMenuItem(value: 'RU', child: Text('Россия')),
                      DropdownMenuItem(value: 'US', child: Text('США')),
                      DropdownMenuItem(
                        value: 'GB',
                        child: Text('Великобритания'),
                      ),
                      DropdownMenuItem(value: 'FR', child: Text('Франция')),
                      DropdownMenuItem(value: 'JP', child: Text('Япония')),
                    ],
                    onChanged: loading
                        ? null
                        : (value) => setState(() => country = value ?? ''),
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: loading ? null : search,
                    icon: const Icon(Icons.travel_explore),
                    label: Text(loading ? 'Ищем…' : 'Найти город'),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: ['Moscow', 'Paris', 'Tokyo', 'London']
                        .map(
                          (name) => ActionChip(
                            label: Text(name),
                            onPressed: loading
                                ? null
                                : () {
                                    query.text = name;
                                    setState(() => country = '');
                                    search();
                                  },
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 20),
                  if (loading) const Center(child: CircularProgressIndicator()),
                  if (message.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(message),
                      ),
                    ),
                  if (!loading &&
                      message.isEmpty &&
                      searched &&
                      results.isEmpty)
                    const Text(
                      'Город не найден. Проверьте название и фильтр страны.',
                    ),
                  ...results.map(cityCard),
                  if (!searched)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Icon(
                        Icons.public,
                        size: 110,
                        color: Color(0xFF176B69),
                      ),
                    ),
                  const Text(
                    'Бесплатный тариф API возвращает один город за запрос.',
                  ),
                ],
                if (tab == 1) ...[
                  const Text('Сохранённые города доступны даже без интернета.'),
                  const SizedBox(height: 16),
                  if (store.favorites.isEmpty)
                    const Text(
                      'Здесь пока пусто. Найдите город и добавьте его в избранное.',
                    ),
                  ...store.favorites.map(cityCard),
                ],
                if (tab == 2) ...[
                  const Text(
                    'Добавьте до двух городов через кнопку «Сравнить».',
                  ),
                  const SizedBox(height: 16),
                  if (store.comparison.isEmpty)
                    const Text('Вы пока не выбрали города.'),
                  ...store.comparison.map(
                    (city) => Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    city.name,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleLarge,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Убрать из сравнения',
                                  onPressed: () => compare(city),
                                  icon: const Icon(Icons.close),
                                ),
                              ],
                            ),
                            ...facts(city),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (store.comparison.length == 2)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Разница населения: ${(store.comparison[0].population - store.comparison[1].population).abs()} чел.',
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

