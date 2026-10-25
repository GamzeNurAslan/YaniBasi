import 'package:flutter/material.dart';

import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../domain/auth_validators.dart';
import 'auth_form_layout.dart';

class ResetPasswordView extends StatefulWidget {
  const ResetPasswordView({
    super.key,
    required this.codeSent,
    required this.email,
    required this.onSendCode,
    required this.onConfirm,
    required this.onResendCode,
    required this.onBackToSignIn,
    this.isSubmitting = false,
    this.errorMessage,
    this.infoMessage,
  });

  final bool codeSent;
  final String email;
  final Future<void> Function(String email) onSendCode;
  final Future<void> Function(String code, String newPassword) onConfirm;
  final VoidCallback onResendCode;
  final VoidCallback onBackToSignIn;
  final bool isSubmitting;
  final String? errorMessage;
  final String? infoMessage;

  @override
  State<ResetPasswordView> createState() => _ResetPasswordViewState();
}

class _ResetPasswordViewState extends State<ResetPasswordView> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  String? _codeError(String? value) {
    final code = value?.trim() ?? '';
    if (!RegExp(r'^\d{6}$').hasMatch(code)) return '6 haneli kodu yaz.';
    return null;
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (widget.codeSent) {
      widget.onConfirm(_code.text.trim(), _password.text);
    } else {
      widget.onSendCode(_email.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final sent = widget.codeSent;
    return AuthFormLayout(
      title: 'Şifreni sıfırla',
      errorMessage: widget.errorMessage,
      infoMessage: widget.infoMessage,
      children: [
        Form(
          key: _formKey,
          child: Column(
            children: [
              if (!sent)
                AppTextField(
                  label: 'E-posta',
                  controller: _email,
                  validator: emailError,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                )
              else ...[
                AppTextField(
                  label: 'Kod',
                  controller: _code,
                  validator: _codeError,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.oneTimeCode],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Yeni şifre',
                  controller: _password,
                  validator: passwordError,
                  obscureText: true,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Yeni şifre tekrar',
                  controller: _confirm,
                  validator: (v) => passwordConfirmError(_password.text, v),
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.newPassword],
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: sent ? 'Şifremi güncelle' : 'Kod gönder',
          onPressed: _submit,
          isLoading: widget.isSubmitting,
        ),
        const SizedBox(height: 8),
        if (sent)
          AppButton(
            label: 'Kodu tekrar gönder',
            variant: AppButtonVariant.text,
            onPressed: widget.isSubmitting ? null : widget.onResendCode,
          ),
        AppButton(
          label: 'Giriş ekranına dön',
          variant: AppButtonVariant.text,
          onPressed: widget.onBackToSignIn,
        ),
      ],
    );
  }
}
