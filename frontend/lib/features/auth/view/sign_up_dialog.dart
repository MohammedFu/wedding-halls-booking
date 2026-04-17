import 'package:awesome_extensions/awesome_extensions.dart';
import 'package:core/models/auth/dta_user.dart';
import 'package:core/models/auth/register_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:frontend/common/view/app_colors.dart';
import 'package:frontend/common/view/dta_button.dart';
import 'package:frontend/common/view/dta_text_field.dart';
import 'package:frontend/common/view/zoom_tap_animation.dart';
import 'package:frontend/features/auth/provider/auth_providers.dart';
import 'package:frontend/features/auth/utils/password_validator.dart';
import 'package:frontend/utils/extensions.dart';

class SignUpDialog extends ConsumerStatefulWidget {
  const SignUpDialog({super.key});

  @override
  ConsumerState<SignUpDialog> createState() => _SignUpDialogState();
}

class _SignUpDialogState extends ConsumerState<SignUpDialog> {
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final repeatPasswordController = TextEditingController();
  Gender gender = Gender.male;

  @override
  Widget build(BuildContext context) {
    final registerState = ref.watch(authenticationProvider);

    return AlertDialog(
      backgroundColor: appColors.accent,
      title: Text(
        context.l10n.signUp,
        style: TextStyle(
          color: appColors.surface,
          fontSize: 40,
          fontFamily: context.displayFontFamily,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DTATextField(
                labelText: context.l10n.firstNameLabel,
                controller: nameController,
                keyboardType: TextInputType.name,
                maxLength: 10,
                validator: (value) {
                  if (value?.isEmpty ?? false) {
                    return context.l10n.nameCannotBeEmpty;
                  }
                  return null;
                },
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: Gender.values.map((g) {
                    return ZoomTapDetector(
                      onTap: () => setState(() => gender = g),
                      child: AnimatedContainer(
                        duration: Durations.short4,
                        decoration: BoxDecoration(
                          color: gender == g
                              ? appColors.primaryLight
                              : appColors.secondaryDark,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            context.l10n.genderLabel(g),
                            style: context.bodyMedium?.copyWith(
                              color: gender == g
                                  ? appColors.secondaryDark
                                  : appColors.primaryLight,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              DTATextField(
                labelText: context.l10n.emailLabel,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isEmpty ?? false) {
                    return context.l10n.emailCannotBeEmpty;
                  }
                  if (!(value?.isEmail ?? false)) {
                    return context.l10n.invalidEmail;
                  }
                  return null;
                },
              ),
              DTATextField(
                labelText: context.l10n.passwordLabel,
                controller: passwordController,
                keyboardType: TextInputType.visiblePassword,
                isSecure: true,
                validator: (value) => PasswordValidator.validateSignUpPassword(
                  value,
                  l10n: context.l10n,
                ),
              ),
              DTATextField(
                labelText: context.l10n.repeatPasswordLabel,
                controller: repeatPasswordController,
                keyboardType: TextInputType.visiblePassword,
                isLastField: true,
                isSecure: true,
                validator: (value) {
                  if (value != passwordController.text) {
                    return context.l10n.passwordsDoNotMatch;
                  }
                  return null;
                },
              ),
              if (registerState.hasError)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    registerState.error?.toString() ??
                        context.l10n.unexpectedErrorTryLater,
                    style: context.labelSmall?.copyWith(
                      color: appColors.primaryMedium,
                    ),
                    textAlign: TextAlign.justify,
                  ),
                )
              else
                const SizedBox(height: 24),
              DTAButton.filled(
                enabled: !registerState.isLoading,
                text: context.l10n.submit,
                backgroundColor: appColors.primaryDark,
                onTap: () async {
                  if (formKey.currentState?.validate() ?? false) {
                    await ref
                        .read(authenticationProvider.notifier)
                        .registerUser(
                          RegisterRequest(
                            firstName: nameController.text.trim(),
                            email: emailController.text.trim(),
                            gender: gender,
                            password: passwordController.text.trim(),
                          ),
                        );

                    if (!mounted) {
                      return;
                    }
                    final registerState = ref.read(authenticationProvider);
                    if (!registerState.hasError) {
                      context
                        ..pop<void>()
                        ..showSnackbar(context.l10n.registrationSuccessful);
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
