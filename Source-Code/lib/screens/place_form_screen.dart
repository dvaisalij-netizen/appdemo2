import 'package:material_ui/material_ui.dart';

import '../models/place.dart';
import '../state/app_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class PlaceFormScreen extends StatefulWidget {
  const PlaceFormScreen({super.key, this.place});

  final SafePlace? place;

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _addressController;
  late final TextEditingController _hoursController;
  late final TextEditingController _latitudeController;
  late final TextEditingController _longitudeController;
  late final TextEditingController _notesController;
  late PlaceCategory _category;
  bool _saving = false;
  String? _coordinateError;

  bool get _isEditing => widget.place != null;

  @override
  void initState() {
    super.initState();
    final place = widget.place;
    _nameController = TextEditingController(text: place?.name ?? '');
    _areaController = TextEditingController(text: place?.area ?? '');
    _addressController = TextEditingController(text: place?.address ?? '');
    _hoursController = TextEditingController(text: place?.openingHours ?? '');
    _latitudeController = TextEditingController(
      text: place?.latitude?.toString() ?? '',
    );
    _longitudeController = TextEditingController(
      text: place?.longitude?.toString() ?? '',
    );
    _notesController = TextEditingController(text: place?.notes ?? '');
    _category = place?.category ?? PlaceCategory.policeBooth;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _addressController.dispose();
    _hoursController.dispose();
    _latitudeController.dispose();
    _longitudeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter $label.';
    }
    return null;
  }

  String? _latitudeValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text);
    if (parsed == null || parsed < -90 || parsed > 90) {
      return 'Enter a latitude from -90 to 90.';
    }
    return null;
  }

  String? _longitudeValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final parsed = double.tryParse(text);
    if (parsed == null || parsed < -180 || parsed > 180) {
      return 'Enter a longitude from -180 to 180.';
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) return;

    final latText = _latitudeController.text.trim();
    final lngText = _longitudeController.text.trim();
    if ((latText.isEmpty) != (lngText.isEmpty)) {
      setState(() {
        _coordinateError =
            'Enter both latitude and longitude, or leave both empty.';
      });
      return;
    }
    setState(() {
      _coordinateError = null;
      _saving = true;
    });

    final controller = AppControllerScope.of(context);
    final now = DateTime.now().millisecondsSinceEpoch;
    final existing = widget.place;
    final place = SafePlace(
      id: existing?.id,
      name: _nameController.text.trim(),
      area: _areaController.text.trim(),
      address: _addressController.text.trim(),
      category: _category,
      openingHours: _hoursController.text.trim(),
      notes: _notesController.text.trim(),
      latitude: latText.isEmpty ? null : double.tryParse(latText),
      longitude: lngText.isEmpty ? null : double.tryParse(lngText),
      isSaved: existing?.isSaved ?? false,
      createdAt: existing?.createdAt ?? now,
      updatedAt: now,
    );

    final ok = existing == null
        ? await controller.addPlace(place)
        : await controller.updatePlace(place);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).pop(true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(controller.actionError ?? 'Could not save this place.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit place' : 'Add a safe place'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Only add details you know. All fields marked * are required.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('place-name-field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (value) => _requiredValidator(value, 'a place name'),
                decoration: const InputDecoration(
                  labelText: 'Place name *',
                  hintText: 'Name of the booth, desk or public place',
                  prefixIcon: Icon(Icons.place_rounded),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<PlaceCategory>(
                key: const Key('place-category-field'),
                initialValue: _category,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Category *',
                  prefixIcon: Icon(Icons.category_rounded),
                ),
                items: [
                  for (final category in PlaceCategory.values)
                    DropdownMenuItem(
                      value: category,
                      child: Row(
                        children: [
                          Icon(category.icon, size: 20, color: category.color),
                          const SizedBox(width: 10),
                          Flexible(child: Text(category.label)),
                        ],
                      ),
                    ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('place-area-field'),
                controller: _areaController,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: (value) => _requiredValidator(value, 'an area name'),
                decoration: const InputDecoration(
                  labelText: 'Area / locality *',
                  helperText: 'Used for area-based search',
                  prefixIcon: Icon(Icons.map_rounded),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('place-address-field'),
                controller: _addressController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLines: 2,
                validator: (value) => _requiredValidator(value, 'an address'),
                decoration: const InputDecoration(
                  labelText: 'Full address *',
                  prefixIcon: Icon(Icons.home_work_rounded),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const Key('place-hours-field'),
                controller: _hoursController,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                validator: (value) =>
                    _requiredValidator(value, 'the opening hours'),
                decoration: const InputDecoration(
                  labelText: 'Opening hours *',
                  hintText: 'Enter the timings you were told',
                  prefixIcon: Icon(Icons.schedule_rounded),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Optional map coordinates',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                'Add latitude and longitude to enable distance sorting and map navigation for this place.',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      key: const Key('place-latitude-field'),
                      controller: _latitudeController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: _latitudeValidator,
                      onChanged: (_) {
                        if (_coordinateError != null) {
                          setState(() => _coordinateError = null);
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Latitude',
                        hintText: 'e.g. 12.9716',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      key: const Key('place-longitude-field'),
                      controller: _longitudeController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                        signed: true,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: _longitudeValidator,
                      onChanged: (_) {
                        if (_coordinateError != null) {
                          setState(() => _coordinateError = null);
                        }
                      },
                      decoration: const InputDecoration(
                        labelText: 'Longitude',
                        hintText: 'e.g. 77.5946',
                      ),
                    ),
                  ),
                ],
              ),
              if (_coordinateError != null) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    _coordinateError!,
                    style: TextStyle(
                      color: theme.colorScheme.error,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('place-notes-field'),
                controller: _notesController,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Personal note (optional)',
                  hintText: 'Add something useful to remember about this place',
                  prefixIcon: Icon(Icons.sticky_note_2_outlined),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 8),
              PrimaryGradientButton(
                key: const Key('place-save-button'),
                label: _isEditing ? 'Update place' : 'Save place',
                loading: _saving,
                onPressed: _save,
                icon: Icons.check_rounded,
                gradient: _isEditing ? null : AppColors.brandGradient,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
