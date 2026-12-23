import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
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
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _type;
  String? _age;
  String? _gender;
  String? _status;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  int get _ageYears => switch (_age) {
        '< 1 year' => 0,
        '1–3 years' => 2,
        '3–6 years' => 4,
        _ => 7,
      };

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final isDog = _type == 'Dog';
    context.read<PetsProvider>().addPet(
          Pet(
            name: _nameController.text.trim(),
            type: isDog ? PetType.dog : PetType.cat,
            ageYears: _ageYears,
            gender: _gender == 'Female' ? PetGender.female : PetGender.male,
            health: 'Healthy',
            location: 'Cairo',
            description: _descriptionController.text.trim(),
            imagePath: isDog ? AppAssets.puppy : AppAssets.strayCat,
            status: PetStatus.values.firstWhere((s) => s.label == _status),
          ),
        );
    AppFeedback.snack(context, '${_nameController.text.trim()} was added to the shelter list');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add New Animal')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // Not a lazy ListView: every field must stay alive to be validated.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PhotoUploadBox(title: 'Upload Animal Photo'),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: 'Animal Name',
                  hint: 'Enter name',
                  controller: _nameController,
                  validator: (v) => Validators.required(v, field: 'Name'),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SelectField(
                        label: 'Type',
                        hint: 'Select type',
                        options: const ['Dog', 'Cat'],
                        onChanged: (v) => _type = v,
                        validator: (v) => Validators.required(v, field: 'Type'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: SelectField(
                        label: 'Age',
                        hint: 'Select age',
                        options: const ['< 1 year', '1–3 years', '3–6 years', '6+ years'],
                        onChanged: (v) => _age = v,
                        validator: (v) => Validators.required(v, field: 'Age'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SelectField(
                        label: 'Gender',
                        hint: 'Select gender',
                        options: FormOptions.genders,
                        onChanged: (v) => _gender = v,
                        validator: (v) => Validators.required(v, field: 'Gender'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: SelectField(
                        label: 'Status',
                        hint: 'Select status',
                        options: [for (final status in PetStatus.values) status.label],
                        onChanged: (v) => _status = v,
                        validator: (v) => Validators.required(v, field: 'Status'),
                      ),
                    ),
                  ],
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
                PrimaryButton(label: 'Save Animal', onPressed: _save),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
