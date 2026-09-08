import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../bloc/auth_bloc.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _gstinController = TextEditingController(text: AppStrings.demoGstin);
  final _emailController = TextEditingController(text: AppStrings.demoEmail);
  String? _gstinError;
  String? _emailError;

  @override
  void dispose() {
    _gstinController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    final gErr = StoreValidators.validateGstin(_gstinController.text);
    final eErr = StoreValidators.validateEmail(_emailController.text);
    setState(() {
      _gstinError = gErr;
      _emailError = eErr;
    });
    if (gErr == null && eErr == null) {
      context.read<AuthBloc>().add(
            AuthSignInSubmitted(
              gstin: _gstinController.text,
              email: _emailController.text,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimens.spaceXl),
          child: AppCard(
            padding: const EdgeInsets.all(AppDimens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(AppStrings.loginTitle, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: AppDimens.spaceXs),
                const Text(
                  AppStrings.loginSubtitle,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppDimens.spaceLg),
                AppTextField(
                  controller: _gstinController,
                  hintText: AppStrings.gstinHint,
                  errorText: _gstinError,
                  prefixIcon: Icons.verified_user_outlined,
                ),
                const SizedBox(height: AppDimens.spaceMd),
                AppTextField(
                  controller: _emailController,
                  hintText: AppStrings.emailHint,
                  errorText: _emailError,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.alternate_email,
                ),
                const SizedBox(height: AppDimens.spaceLg),
                AppButton(
                  label: AppStrings.signInCta,
                  fullWidth: true,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
