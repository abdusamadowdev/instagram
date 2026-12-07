import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/login_register/view_models/login_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/validators.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';

/// Login аллакай кор мекунад, то ҳама дар рӯзи 1 token гиранд.
/// TODO(login_register): дизайнро мисли Instagram кунед.
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _userName = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _userName.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit(LoginViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;
    if (await vm.login(_userName.text, _password.text) && mounted) {
      Navigator.pushReplacementNamed(context, AppRoutes.shell);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<LoginViewModel>(
      create: LoginViewModel.new,
      builder: (context, vm) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.xl),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const Text('Instagram', style: AppTextStyles.logo),
                    const SizedBox(height: AppSizes.xxl),
                    TextFormField(
                      controller: _userName,
                      decoration: const InputDecoration(hintText: 'Username'),
                      validator: Validators.required,
                    ),
                    const SizedBox(height: AppSizes.s),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration: const InputDecoration(hintText: 'Password'),
                      validator: Validators.required,
                      onFieldSubmitted: (_) => _submit(vm),
                    ),
                    if (vm.error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSizes.m),
                        child: Text(
                          vm.error!,
                          style: AppTextStyles.secondary.copyWith(
                            color: AppColors.error,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSizes.l),
                    ElevatedButton(
                      onPressed: vm.isLoading ? null : () => _submit(vm),
                      child: Text(vm.isLoading ? '...' : 'Log in'),
                    ),
                    const SizedBox(height: AppSizes.xl),
                    TextButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.register),
                      child: const Text('Sign up'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
