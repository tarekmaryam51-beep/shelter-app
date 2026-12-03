import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_assets.dart';
import '../../core/routes/app_routes.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/utils/validators.dart';
import '../../data/models/shelter_request.dart';
import '../../data/models/volunteer_opportunity.dart';
import '../../providers/auth_provider.dart';
import '../../providers/requests_provider.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/opportunity_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/yes_no_field.dart';

/// Volunteer Form: the step between choosing an opportunity and Confirmation.
class VolunteerFormScreen extends StatefulWidget {
  const VolunteerFormScreen({super.key, required this.opportunity});

  final VolunteerOpportunity opportunity;

  @override
  State<VolunteerFormScreen> createState() => _VolunteerFormScreenState();
}

class _VolunteerFormScreenState extends State<VolunteerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  final _reasonController = TextEditingController();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSubmitting = true);
    await Future<void>.delayed(const Duration(milliseconds: 700)); // fake "sending"
    if (!mounted) return;
    final title = widget.opportunity.title;
    context.read<RequestsProvider>().addRequest(
          type: RequestType.volunteer,
          title: title,
          imagePath: AppAssets.volunteerBadge,
        );
    Navigator.pushNamed(
      context,
      AppRoutes.confirmation,
      arguments: 'You applied for "$title". Follow your application in My Requests.',
    );
    setState(() => _isSubmitting = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Volunteer Form')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          // Not a lazy ListView: every field must stay alive to be validated.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Tapping the chosen activity goes back to pick another one.
                OpportunityCard(
                  opportunity: widget.opportunity,
                  selected: true,
                  onTap: () => Navigator.pop(context),
                ),
                const SizedBox(height: AppSpacing.xl),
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
                YesNoField(question: 'Have you volunteered before?'),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Why do you want to volunteer?',
                  hint: 'Tell us your reason',
                  controller: _reasonController,
                  maxLines: 3,
                  validator: (v) => Validators.minLength(v, 10, field: 'Reason'),
                ),
                const SizedBox(height: AppSpacing.xl),
                PrimaryButton(label: 'Submit Application', isLoading: _isSubmitting, onPressed: _submit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
