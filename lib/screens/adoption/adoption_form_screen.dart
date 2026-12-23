import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../data/models/pet.dart';
import '../../data/models/shelter_request.dart';
import '../../providers/auth_provider.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/app_feedback.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/paw_logo.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/yes_no_field.dart';

class AdoptionFormScreen extends StatefulWidget {
  const AdoptionFormScreen({super.key, required this.pet});

  final Pet pet;

  @override
  State<AdoptionFormScreen> createState() => _AdoptionFormScreenState();
}

class _AdoptionFormScreenState extends State<AdoptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _addressController = TextEditingController();
  final _reasonController = TextEditingController();
  bool? _ownsPets;
  bool? _hasSpace;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill from the logged-in user to save typing.
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    final requests = context.read<RequestsProvider>();
    final sent = await AppFeedback.attempt(
      context,
      () => requests.addRequest(
        type: RequestType.adoption,
        title: '${widget.pet.name} – Adoption',
        imagePath: widget.pet.imagePath,
        petId: widget.pet.id,
        contactName: _nameController.text.trim(),
        contactPhone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        ownsPets: _ownsPets,
        hasSpace: _hasSpace,
        reason: _reasonController.text.trim(),
      ),
    );
    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (!sent) return;
    Navigator.pushNamed(
      context,
      AppRoutes.confirmation,
      arguments: 'Your adoption request for ${widget.pet.name} was sent. '
          'You can review its status in My Requests.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const PawLogo(size: 48)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // Not a lazy ListView: every field must stay alive to be validated.
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Adoption Application', textAlign: TextAlign.center, style: theme.textTheme.titleLarge),
                Text('for ${widget.pet.name}', textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Full Name',
                  hint: 'Enter your name',
                  controller: _nameController,
                  validator: (v) => Validators.minLength(v, 3, field: 'Name'),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Phone Number',
                  hint: 'Enter your phone number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: Validators.phone,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Address',
                  hint: 'Enter your address',
                  controller: _addressController,
                  validator: (v) => Validators.required(v, field: 'Address'),
                ),
                const SizedBox(height: AppSpacing.lg),
                YesNoField(question: 'Do you own pets?', onChanged: (v) => _ownsPets = v),
                const SizedBox(height: AppSpacing.md),
                YesNoField(question: 'Do you have enough space for a pet?', onChanged: (v) => _hasSpace = v),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Why do you want to adopt?',
                  hint: 'Tell us your reason',
                  controller: _reasonController,
                  maxLines: 3,
                  validator: (v) => Validators.minLength(v, 10, field: 'Reason'),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(label: 'Submit Request', isLoading: _isSubmitting, onPressed: _submit),
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
