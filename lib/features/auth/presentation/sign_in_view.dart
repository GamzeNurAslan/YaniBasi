import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/auth_validators.dart';
import 'auth_form_layout.dart';

class SignInView extends StatefulWidget {
  const SignInView({
    super.key,
    required this.onSubmit,
    required this.onGoToSignUp,
    required this.onForgotPassword,
    this.isSubmitting = false,
    this.errorMessage,
  });

  final Future<void> Function(String email, String password) onSubmit;
  final VoidCallback onGoToSignUp;
  final VoidCallback onForgotPassword;
  final bool isSubmitting;
  final String? errorMessage;

  @override
  State<SignInView> createState() => _SignInViewState();
}

class _SignInViewState extends State<SignInView> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onSubmit(_email.text.trim(), _password.text);
  }

  @override
  Widget build(BuildContext context) {
    return AuthFormLayout(
      title: 'Hoş geldin',
      errorMessage: widget.errorMessage,
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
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
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: 'Giriş yap',
          onPressed: _submit,
          isLoading: widget.isSubmitting,
        ),
        const SizedBox(height: 8),
        AppButton(
          label: 'Şifremi unuttum',
          variant: AppButtonVariant.text,
          onPressed: widget.onForgotPassword,
        ),
        AppButton(
          label: 'Hesabın yok mu? Kayıt ol',
          variant: AppButtonVariant.text,
          onPressed: widget.onGoToSignUp,
        ),
      ],
    );
  }
}
