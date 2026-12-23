import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/form_options.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../data/models/shelter_request.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/photo_upload_box.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/select_field.dart';

class ReportStrayScreen extends StatefulWidget {
  const ReportStrayScreen({super.key});

  @override
  State<ReportStrayScreen> createState() => _ReportStrayScreenState();
}

class _ReportStrayScreenState extends State<ReportStrayScreen> {
  final _formKey = GlobalKey<FormState>();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  String? _animalType;
  String? _condition;
  String? _photoPath;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final requests = context.read<RequestsProvider>();
    final sent = await AppFeedback.attempt(
      context,
      () => requests.addRequest(
        type: RequestType.rescue,
        title: _animalType == 'Other' ? 'Stray animal report' : 'Stray ${_animalType!.toLowerCase()} report',
        imagePath: _photoPath!,
        animalType: _animalType,
        animalCondition: _condition,
        location: _locationController.text.trim(),
        description: _descriptionController.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (!sent) return;
    Navigator.pushNamed(
      context,
      AppRoutes.confirmation,
      arguments: 'Thank you! Our rescue team will check the location soon. '
          'Follow the report in My Requests.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report a Stray Animal')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // Not a lazy ListView: every field must stay alive to be validated.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                PhotoUploadBox(title: 'Upload Photo', onChanged: (path) => _photoPath = path),
                const SizedBox(height: AppSpacing.xl),
                SelectField(
                  label: 'Animal Type',
                  hint: 'Select type',
                  options: FormOptions.strayTypes,
                  onChanged: (v) => _animalType = v,
                  validator: (v) => Validators.required(v, field: 'Animal type'),
                ),
                const SizedBox(height: AppSpacing.lg),
                SelectField(
                  label: 'Animal Condition',
                  hint: 'Select condition',
                  options: FormOptions.conditions,
                  onChanged: (v) => _condition = v,
                  validator: (v) => Validators.required(v, field: 'Condition'),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Location',
                  hint: 'Enter location',
                  prefixIcon: Icons.location_on_outlined,
                  controller: _locationController,
                  validator: (v) => Validators.required(v, field: 'Location'),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Description',
                  hint: 'Tell us more...',
                  controller: _descriptionController,
                  maxLines: 3,
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(label: 'Submit Report', isLoading: _isSubmitting, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
