import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../core/constants/form_options.dart';
import '../../data/models/pet.dart';
import '../../providers/pets_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/photo_upload_box.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/select_field.dart';

class AddAnimalScreen extends StatefulWidget {
  const AddAnimalScreen({super.key, this.pet});

  /// The animal to edit, or null to add a new one.
  final Pet? pet;

  @override
  State<AddAnimalScreen> createState() => _AddAnimalScreenState();
}

class _AddAnimalScreenState extends State<AddAnimalScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.pet?.name);
  late final _descriptionController = TextEditingController(text: widget.pet?.description);

  // The form starts with the values of the animal being edited, if there is one.
  late String? _photoPath = widget.pet?.imagePath;
  late String? _type = widget.pet?.typeLabel;
  late String? _age = widget.pet == null ? null : FormOptions.ages[widget.pet!.ageYears];
  late String? _gender = widget.pet?.genderLabel;
  late String? _health = widget.pet?.health;
  late String? _city = widget.pet?.location;
  late PetSize? _size = widget.pet?.size;
  late PetEnergy? _energy = widget.pet?.energy;
  late PetStatus? _status = widget.pet?.status;
  bool _isSaving = false;

  bool get _isEditing => widget.pet != null;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final pet = Pet(
      id: widget.pet?.id ?? 0,
      name: _nameController.text.trim(),
      type: _type == 'Dog' ? PetType.dog : PetType.cat,
      ageYears: FormOptions.ages.indexOf(_age!),
      gender: _gender == 'Female' ? PetGender.female : PetGender.male,
      health: _health!,
      location: _city!,
      description: _descriptionController.text.trim(),
      imagePath: _photoPath!,
      status: _status!,
      isFeatured: widget.pet?.isFeatured ?? false,
      size: _size!,
      energy: _energy!,
    );

    setState(() => _isSaving = true);
    final provider = context.read<PetsProvider>();
    final saved = await AppFeedback.attempt(
      context,
      () => _isEditing ? provider.updatePet(pet) : provider.addPet(pet),
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    if (!saved) return;
    AppFeedback.snack(context, _isEditing ? '${pet.name} was updated' : '${pet.name} was added to the shelter list');
    Navigator.pop(context);
  }

  /// A required "Select…" field.
  Widget _select(String label, List<String> options, String? value, ValueChanged<String> onChanged) => SelectField(
        label: label,
        hint: 'Select',
        options: options,
        initialValue: value,
        onChanged: onChanged,
        validator: (v) => Validators.required(v, field: label),
      );

  /// Two fields next to each other.
  Widget _pair(Widget left, Widget right) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Expanded(child: left), const SizedBox(width: AppSpacing.md), Expanded(child: right)],
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit Animal' : 'Add New Animal')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // Not a lazy ListView: every field must stay alive to be validated.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PhotoUploadBox(
                  title: 'Upload Animal Photo',
                  initialValue: _photoPath,
                  onChanged: (path) => _photoPath = path,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: 'Animal Name',
                  hint: 'Enter name',
                  controller: _nameController,
                  validator: (v) => Validators.required(v, field: 'Name'),
                ),
                const SizedBox(height: AppSpacing.lg),
                _pair(
                  _select('Type', FormOptions.petTypes, _type, (v) => _type = v),
                  _select('Age', FormOptions.ages, _age, (v) => _age = v),
                ),
                const SizedBox(height: AppSpacing.lg),
                _pair(
                  _select('Gender', FormOptions.genders, _gender, (v) => _gender = v),
                  _select(
                    'Status',
                    [for (final status in PetStatus.values) status.label],
                    _status?.label,
                    (v) => _status = PetStatus.values.firstWhere((status) => status.label == v),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _pair(
                  _select('Health', FormOptions.health, _health, (v) => _health = v),
                  _select('Location', FormOptions.cities, _city, (v) => _city = v),
                ),
                const SizedBox(height: AppSpacing.lg),
                // Shelter AI uses these two to match the pet with a home.
                _pair(
                  _select(
                    'Size',
                    [for (final size in PetSize.values) size.label],
                    _size?.label,
                    (v) => _size = PetSize.values.firstWhere((size) => size.label == v),
                  ),
                  _select(
                    'Energy',
                    [for (final energy in PetEnergy.values) energy.label],
                    _energy?.label,
                    (v) => _energy = PetEnergy.values.firstWhere((energy) => energy.label == v),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Description',
                  hint: 'Tell us more…',
                  controller: _descriptionController,
                  maxLines: 3,
                  validator: (v) => Validators.required(v, field: 'Description'),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(label: 'Save Animal', isLoading: _isSaving, onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
