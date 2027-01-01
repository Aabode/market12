import 'dart:io';

import 'package:classified_marketplace_demo/data/repositories/location_repository.dart';
import 'package:classified_marketplace_demo/data/repositories/marketplace_repository.dart';
import 'package:classified_marketplace_demo/localization/app_localization.dart';
import 'package:classified_marketplace_demo/models/category.dart';
import 'package:classified_marketplace_demo/models/location_models.dart';
import 'package:classified_marketplace_demo/routes/route_names.dart';
import 'package:classified_marketplace_demo/services/image_service.dart';
import 'package:classified_marketplace_demo/services/supabase_service.dart';
import 'package:classified_marketplace_demo/views/widgets/custom_text.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class CreateAdvertisementScreen extends StatefulWidget {
  const CreateAdvertisementScreen({required this.category, super.key});

  final Category category;

  @override
  State<CreateAdvertisementScreen> createState() =>
      _CreateAdvertisementScreenState();
}

class _CreateAdvertisementScreenState extends State<CreateAdvertisementScreen> {
  static const int _maxImages = 5;
  static const Map<String, String> _conditions = <String, String>{
    'new': 'New',
    'used': 'Used',
    'refurbished': 'Refurbished',
    'not_applicable': 'Not applicable',
  };

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController =
      TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  final LocationRepository _locationRepository = LocationRepository();

  List<Province> _provinces = <Province>[];
  List<City> _cities = <City>[];
  List<XFile> _images = <XFile>[];
  Province? _province;
  City? _city;
  String _condition = 'used';
  bool _loadingLocations = true;
  bool _busy = false;
  int _uploadingImage = 0;

  @override
  void initState() {
    super.initState();
    _loadProvinces();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  String _tr(String value) => AppLocalization.translate(value, context);

  Future<void> _loadProvinces() async {
    try {
      final provinces = await _locationRepository.fetchProvinces();
      if (mounted) setState(() => _provinces = provinces);
    } catch (error) {
      if (mounted) _showMessage(error.toString(), isError: true);
    } finally {
      if (mounted) setState(() => _loadingLocations = false);
    }
  }

  Future<void> _selectProvince(Province? province) async {
    setState(() {
      _province = province;
      _city = null;
      _cities = <City>[];
    });
    if (province == null) return;
    try {
      final cities = await _locationRepository.fetchCities(province.id);
      if (mounted && _province?.id == province.id) {
        setState(() => _cities = cities);
      }
    } catch (error) {
      if (mounted) _showMessage(error.toString(), isError: true);
    }
  }

  Future<void> _pickImages() async {
    try {
      final picked = await _picker.pickMultiImage(imageQuality: 88);
      if (!mounted || picked.isEmpty) return;
      if (picked.length > _maxImages) {
        _showMessage(_tr('You can add up to 5 images.'), isError: true);
      }
      setState(() => _images = picked.take(_maxImages).toList());
    } catch (error) {
      if (mounted) _showMessage(error.toString(), isError: true);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (SupabaseService.client?.auth.currentUser == null) {
      _showMessage(_tr('Sign in to publish an advertisement.'), isError: true);
      Get.toNamed(AppRouteNames.signIn);
      return;
    }
    final province = _province;
    if (province == null) {
      _showMessage(_tr('Choose province'), isError: true);
      return;
    }
    final rawPrice = _priceController.text.trim().replaceAll(',', '');
    final price = rawPrice.isEmpty ? null : num.tryParse(rawPrice);
    if (rawPrice.isNotEmpty && price == null) {
      _showMessage(_tr('Enter a valid price.'), isError: true);
      return;
    }

    setState(() {
      _busy = true;
      _uploadingImage = 0;
    });
    String? advertisementId;
    var uploadErrors = 0;
    try {
      advertisementId = await Get.find<MarketplaceRepository>()
          .createAdvertisement(
        categoryId: widget.category.id,
        title: _titleController.text,
        description: _descriptionController.text,
        price: price,
        condition: _condition,
        provinceId: province.id,
        cityId: _city?.id?.toString(),
      );

      if (_images.isNotEmpty) {
        final imageService = Get.find<ImageService>();
        for (var index = 0; index < _images.length; index++) {
          if (mounted) setState(() => _uploadingImage = index + 1);
          try {
            final bytes = await _images[index].readAsBytes();
            await imageService.uploadAdvertisementImage(
              advertisementId,
              bytes,
              position: index,
            );
          } catch (_) {
            uploadErrors++;
          }
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() => _busy = false);
        _showMessage(error.toString(), isError: true);
      }
      return;
    }

    if (!mounted) return;
    setState(() => _busy = false);
    final title = _tr('Create advertisement');
    final message = uploadErrors == 0
        ? _tr('The advertisement is pending moderation.')
        : '${_tr('Some advertisement images failed to upload.')} '
            '$uploadErrors/${_images.length} ' +
            _tr('images failed to upload.');
    Get.back();
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? Theme.of(context).colorScheme.error : null,
      ),
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required String? Function(String?) validator,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      enabled: !_busy,
      validator: validator,
      decoration: InputDecoration(
        labelText: _tr(label),
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final language =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_tr('Create advertisement'))),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                widget.category.nameFor(language),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              _field(
                label: 'Title',
                controller: _titleController,
                validator: (value) {
                  final title = value?.trim() ?? '';
                  if (title.length < 3 || title.length > 120) {
                    return _tr('Enter a title from 3 to 120 characters.');
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              _field(
                label: 'Description',
                controller: _descriptionController,
                maxLines: 5,
                validator: (value) => (value?.length ?? 0) > 10000
                    ? _tr('Description must be 10,000 characters or less.')
                    : null,
              ),
              const SizedBox(height: 12),
              _field(
                label: 'Price in AFN',
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) {
                  final text = value?.trim().replaceAll(',', '') ?? '';
                  if (text.isEmpty) return null;
                  final number = num.tryParse(text);
                  return number == null || number < 0
                      ? _tr('Enter a non-negative price.')
                      : null;
                },
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _condition,
                decoration: InputDecoration(
                  labelText: _tr('Condition'),
                  border: const OutlineInputBorder(),
                ),
                items: _conditions.entries
                    .map(
                      (entry) => DropdownMenuItem<String>(
                        value: entry.key,
                        child: Text(_tr(entry.value)),
                      ),
                    )
                    .toList(),
                onChanged: _busy
                    ? null
                    : (value) {
                        if (value != null) setState(() => _condition = value);
                      },
              ),
              const SizedBox(height: 12),
              if (_loadingLocations)
                const LinearProgressIndicator()
              else
                DropdownButtonFormField<Province>(
                  initialValue: _province,
                  decoration: InputDecoration(
                    labelText: _tr('Province'),
                    border: const OutlineInputBorder(),
                  ),
                  items: _provinces
                      .map(
                        (province) => DropdownMenuItem<Province>(
                          value: province,
                          child: Text(province.nameFor(language)),
                        ),
                      )
                      .toList(),
                  onChanged: _busy ? null : _selectProvince,
                  validator: (_) =>
                      _province == null ? _tr('Choose province') : null,
                ),
              const SizedBox(height: 12),
              DropdownButtonFormField<City>(
                initialValue: _city,
                decoration: InputDecoration(
                  labelText: _tr('Choose city (optional)'),
                  border: const OutlineInputBorder(),
                ),
                items: _cities
                    .where((city) => city.id != null)
                    .map(
                      (city) => DropdownMenuItem<City>(
                        value: city,
                        child: Text(city.nameFor(language)),
                      ),
                    )
                    .toList(),
                onChanged: _busy || _cities.isEmpty
                    ? null
                    : (city) => setState(() => _city = city),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed: _busy || _images.length >= _maxImages
                    ? null
                    : _pickImages,
                icon: const Icon(Icons.add_photo_alternate_outlined),
                label: Text(_tr('Add images')),
              ),
              if (_images.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  '${_images.length}/$_maxImages',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                SizedBox(
                  height: 124,
                  child: ReorderableListView(
                    scrollDirection: Axis.horizontal,
                    onReorder: _busy
                        ? (_, __) {}
                        : (oldIndex, newIndex) {
                            setState(() {
                              if (newIndex > oldIndex) newIndex--;
                              final image = _images.removeAt(oldIndex);
                              _images.insert(newIndex, image);
                            });
                          },
                    children: [
                      for (final image in _images)
                        SizedBox(
                          key: ValueKey<String>(image.path),
                          width: 112,
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.file(
                                    File(image.path),
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: IconButton.filled(
                                    onPressed: _busy
                                        ? null
                                        : () => setState(
                                              () => _images.remove(image),
                                            ),
                                    icon: const Icon(Icons.close, size: 16),
                                    style: IconButton.styleFrom(
                                      backgroundColor: scheme.surface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
              if (_busy && _images.isNotEmpty) ...[
                const SizedBox(height: 12),
                LinearProgressIndicator(
                  value: _uploadingImage / _images.length,
                ),
                const SizedBox(height: 4),
                TextWidget(
                  text:
                      '${_tr('Uploading images')} $_uploadingImage/${_images.length}',
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_tr('Submit for review')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
