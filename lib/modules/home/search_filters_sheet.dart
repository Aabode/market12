import 'package:classified_marketplace_demo/data/repositories/location_repository.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/models/location_models.dart';
import 'package:flutter/material.dart';

class HomeSearchFilters {
  const HomeSearchFilters({
    this.minPrice,
    this.maxPrice,
    this.provinceId,
    this.cityId,
    this.condition,
    this.postedAfter,
    this.sort = 'newest',
  });

  final num? minPrice;
  final num? maxPrice;
  final String? provinceId;
  final int? cityId;
  final String? condition;
  final DateTime? postedAfter;
  final String sort;
}

class SearchFiltersSheet extends StatefulWidget {
  const SearchFiltersSheet({
    required this.initial,
    super.key,
  });

  final HomeSearchFilters initial;

  @override
  State<SearchFiltersSheet> createState() => _SearchFiltersSheetState();
}

class _SearchFiltersSheetState extends State<SearchFiltersSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _minimumController = TextEditingController();
  final TextEditingController _maximumController = TextEditingController();
  final LocationRepository _locations = LocationRepository();

  List<Province> _provinces = <Province>[];
  List<City> _cities = <City>[];
  String? _provinceId;
  int? _cityId;
  String? _condition;
  String _dateRange = 'any';
  String _sort = 'newest';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _minimumController.text = widget.initial.minPrice?.toString() ?? '';
    _maximumController.text = widget.initial.maxPrice?.toString() ?? '';
    _provinceId = widget.initial.provinceId;
    _cityId = widget.initial.cityId;
    _condition = widget.initial.condition;
    _sort = widget.initial.sort;
    _dateRange = _dateRangeFor(widget.initial.postedAfter);
    _loadProvinces();
  }

  @override
  void dispose() {
    _minimumController.dispose();
    _maximumController.dispose();
    super.dispose();
  }

  String _dateRangeFor(DateTime? date) {
    if (date == null) return 'any';
    final age = DateTime.now().difference(date);
    if (age <= const Duration(days: 1)) return 'day';
    if (age <= const Duration(days: 7)) return 'week';
    return 'month';
  }

  Future<void> _loadProvinces() async {
    try {
      final rows = await _locations.fetchProvinces();
      if (!mounted) return;
      setState(() {
        _provinces = rows;
        if (_provinceId != null &&
            !rows.any((province) => province.id == _provinceId)) {
          _provinceId = null;
          _cityId = null;
        }
      });
      if (_provinceId != null) {
        final selectedProvinceId = _provinceId!;
        final cities = await _locations.fetchCities(selectedProvinceId);
        if (mounted) {
          setState(() {
            _cities = cities;
            if (_cityId != null &&
                !cities.any((city) => city.id == _cityId)) {
              _cityId = null;
            }
          });
        }
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${_tr(context, 'Could not load locations.')}: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  num? _parsePrice(String value) {
    final text = value.trim().replaceAll(',', '');
    return text.isEmpty ? null : num.tryParse(text);
  }

  String _tr(BuildContext context, String value) =>
      AppLocalization.translate(value, context);

  void _apply() {
    if (!_formKey.currentState!.validate()) return;
    final min = _parsePrice(_minimumController.text);
    final max = _parsePrice(_maximumController.text);
    final now = DateTime.now();
    final postedAfter = switch (_dateRange) {
      'day' => now.subtract(const Duration(days: 1)),
      'week' => now.subtract(const Duration(days: 7)),
      'month' => now.subtract(const Duration(days: 30)),
      _ => null,
    };
    Navigator.of(context).pop(
      HomeSearchFilters(
        minPrice: min,
        maxPrice: max,
        provinceId: _provinceId,
        cityId: _cityId,
        condition: _condition,
        postedAfter: postedAfter,
        sort: _sort,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String tr(String value) => _tr(context, value);
    final language =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          12,
          20,
          20 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Form(
          key: _formKey,
          child: ListView(
            shrinkWrap: true,
            children: [
              Text(tr('Filters'), style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _minimumController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: tr('Minimum price (AFN)'),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        final price = _parsePrice(text);
                        if (text.isNotEmpty &&
                            (price == null || price < 0)) {
                          return tr('Enter a valid price.');
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _maximumController,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: tr('Maximum price (AFN)'),
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        final text = value?.trim() ?? '';
                        final price = _parsePrice(text);
                        if (text.isNotEmpty &&
                            (price == null || price < 0)) {
                          return tr('Enter a valid price.');
                        }
                        final min = _parsePrice(_minimumController.text);
                        final max = _parsePrice(text);
                        if (min != null && max != null && max < min) {
                          return tr('Maximum must be at least minimum.');
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_loading)
                const LinearProgressIndicator()
              else
                DropdownButtonFormField<String>(
                  initialValue: _provinceId,
                  decoration: InputDecoration(
                    labelText: tr('Province'),
                    border: const OutlineInputBorder(),
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(tr('All provinces')),
                    ),
                    for (final province in _provinces)
                      DropdownMenuItem<String>(
                        value: province.id,
                        child: Text(province.nameFor(language)),
                      ),
                  ],
                  onChanged: (value) async {
                    setState(() {
                      _provinceId = value;
                      _cityId = null;
                      _cities = <City>[];
                    });
                    if (value == null) return;
                    try {
                      final cities = await _locations.fetchCities(value);
                      if (mounted && _provinceId == value) {
                        setState(() => _cities = cities);
                      }
                    } catch (error) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              '${tr('Could not load locations.')}: $error',
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: _cityId,
                decoration: InputDecoration(
                  labelText: tr('City'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<int>(
                    value: null,
                    child: Text(tr('All cities')),
                  ),
                  for (final city in _cities)
                    if (city.id != null)
                      DropdownMenuItem<int>(
                        value: city.id,
                        child: Text(city.nameFor(language)),
                      ),
                ],
                onChanged: _cities.isEmpty
                    ? null
                    : (value) => setState(() => _cityId = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _condition,
                decoration: InputDecoration(
                  labelText: tr('Condition'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text(tr('Any condition')),
                  ),
                  DropdownMenuItem<String>(value: 'new', child: Text(tr('New'))),
                  DropdownMenuItem<String>(value: 'used', child: Text(tr('Used'))),
                  DropdownMenuItem<String>(
                    value: 'refurbished',
                    child: Text(tr('Refurbished')),
                  ),
                  DropdownMenuItem<String>(
                    value: 'not_applicable',
                    child: Text(tr('Not applicable')),
                  ),
                ],
                onChanged: (value) => setState(() => _condition = value),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _dateRange,
                decoration: InputDecoration(
                  labelText: tr('Date posted'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: 'any', child: Text(tr('Any time'))),
                  DropdownMenuItem(value: 'day', child: Text(tr('Last 24 hours'))),
                  DropdownMenuItem(value: 'week', child: Text(tr('Last 7 days'))),
                  DropdownMenuItem(value: 'month', child: Text(tr('Last 30 days'))),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _dateRange = value);
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _sort,
                decoration: InputDecoration(
                  labelText: tr('Sort by'),
                  border: const OutlineInputBorder(),
                ),
                items: [
                  DropdownMenuItem(value: 'newest', child: Text(tr('Newest'))),
                  DropdownMenuItem(
                    value: 'price_asc',
                    child: Text(tr('Price: low to high')),
                  ),
                  DropdownMenuItem(
                    value: 'price_desc',
                    child: Text(tr('Price: high to low')),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _sort = value);
                },
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _apply,
                child: Text(tr('Apply filters')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
