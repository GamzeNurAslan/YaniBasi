import 'package:flutter/material.dart';

import '../../../core/constants/disclaimers.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/info_banner.dart';
import '../domain/auth_validators.dart';
import 'auth_form_layout.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({
    super.key,
    required this.onSubmit,
    required this.onGoToSignIn,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final Future<void> Function(String displayName, String email, String password)
  onSubmit;
  final VoidCallback onGoToSignIn;
  final bool isSubmitting;
  final String? errorMessage;

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(_name.text.trim(), _email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      title: 'Hesap oluştur',
      errorMessage: widget.errorMessage,
      children: [
        const InfoBanner(
          text: Disclaimers.studentProject,
          tone: InfoBannerTone.warning,
        ),
        const SizedBox(height: 24),
        Form(
          key: _formKey,
          child: Column(
            children: [
              AppTextField(
                label: 'Ad',
                controller: _name,
                validator: displayNameError,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.givenName],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'E-posta',
                controller: _email,
                validator: emailError,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Şifre',
                controller: _password,
                validator: passwordError,
                obscureText: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
              ),
              const SizedBox(height: 16),
              AppTextField(
                label: 'Şifre tekrar',
                controller: _confirm,
                validator: (v) => passwordConfirmError(_password.text, v),
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: 'Kayıt ol',
          onPressed: _submit,
          isLoading: widget.isSubmitting,
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Hesabın var mı? Giriş yap',
          variant: AppButtonVariant.text,
          onPressed: widget.onGoToSignIn,
        ),
      ],
    );
  }
}
