import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:wayagram/core/components/components.dart';
import 'package:wayagram/core/theme/extension/colors_extension.dart';
import 'package:wayagram/core/theme/theme.dart';
import 'package:wayagram/core/utils/utils.dart';
import 'package:wayagram/features/auth/account_creation/view/loading_state.dart';
import 'package:wayagram/features/auth/account_creation/vm/verify_account_vm.dart';
import 'package:wayagram/features/auth/forgot_password/vm/create_new_password_vm.dart';

import '../../../../core/components/modals/error.dart';

class CreateNewPassword extends ConsumerStatefulWidget {
  final String email;
  const CreateNewPassword({super.key, required this.email});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _CreateNewPasswordState();
}

class _CreateNewPasswordState extends ConsumerState<CreateNewPassword> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController password = TextEditingController();
  final TextEditingController confirmPassword = TextEditingController();

  @override
  void dispose() {
    password.dispose();
    confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(createNewPasswordProvider);
    final verify = ref.watch(verifyAccountProvider);
    final wayaTheme = Theme.of(context);

    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text("Create New Password", style: WayaTextStyles.titleLarge),
        const Gap(5),
        Text(
          "Create new password and try not forget this time",
          style: WayaTextStyles.hintStyle,
        ),
        const Gap(30),
        Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap(20),
              FormField<String>(
                validator: (value) {
                  if (password.text.isEmpty) {
                    return 'Password is required';
                  }
                  if (password.text.length < 8) {
                    return 'Password must be at least 8';
                  }

                  return null;
                },
                builder: (formState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WayaTextFormField(
                        keyboardType: TextInputType.visiblePassword,
                        controller: password,
                        borderColor: formState.hasError && password.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                        hintText: 'Enter Your Password',
                        label: 'Password',
                        obscureText: !viewModel.isPasswordVisible,
                        suffixIcon: IconButton(
                          onPressed: () {
                            ref
                                .read(createNewPasswordProvider.notifier)
                                .togglePasswordVisibility();
                          },
                          icon: Icon(
                            viewModel.isPasswordVisible
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          color: wayaTheme.colorScheme.greyColor300,
                        ),
                        helperText:
                            "Password must be 8 or more character and contain at least 1 number and 1 special character",
                      ),
                      if (formState.hasError && password.text.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            formState.errorText!,
                            style: TextStyle(
                              color: wayaTheme.colorScheme.error,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const Gap(5),
              FormField<String>(
                validator: (value) {
                  if (confirmPassword.text.isEmpty) {
                    return 'Password is required';
                  }
                  if (confirmPassword.text.length < 8) {
                    return 'Password must be at least 8';
                  }
                  if (password.text != confirmPassword.text) {
                    return 'Password does not match';
                  }

                  return null;
                },
                builder: (formState) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      WayaTextFormField(
                        keyboardType: TextInputType.visiblePassword,
                        controller: confirmPassword,
                        borderColor:
                            formState.hasError && confirmPassword.text.isEmpty
                            ? wayaTheme.colorScheme.error
                            : null,
                        hintText: 'Enter your Password',
                        label: 'Confirm Password',
                        obscureText: !viewModel.isConfirmPasswordVisible,
                        suffixIcon: IconButton(
                          onPressed: () {
                            ref
                                .read(createNewPasswordProvider.notifier)
                                .toggleConfirmPasswordVisibility();
                          },
                          icon: Icon(
                            viewModel.isConfirmPasswordVisible
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          color: wayaTheme.colorScheme.greyColor300,
                        ),
                      ),
                      if (formState.hasError && confirmPassword.text.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 5),
                          child: Text(
                            formState.errorText!,
                            style: TextStyle(
                              color: wayaTheme.colorScheme.error,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const Gap(50),
              WayaButton(
                callback: !viewModel.isLoading
                    ? () {
                        if (password.text != confirmPassword.text) {
                          WayaUtils.showModalSheet(
                            WayaNav.context,
                            child: WayaErrorDialog(
                              title: 'Password does not match',
                            ),
                          );
                          return;
                        }
                        if (_formKey.currentState!.validate()) {
                          ref
                              .read(createNewPasswordProvider.notifier)
                              .onSubmit(
                                widget.email,
                                verify.inputCode,
                                password.text,
                                confirmPassword.text,
                              );
                        }
                      }
                    : null,
                centerWidget: LoadingState(
                  loading: viewModel.isLoading,
                  text: "Save New Password",
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
