import 'package:flutter/material.dart';
import 'package:team3/navigation/app_routes.dart';
import 'package:team3/pages/login_register/models/register_model.dart';
import 'package:team3/pages/login_register/view_models/register_view_model.dart';
import 'package:team3/shared/design/app_colors.dart';
import 'package:team3/shared/design/app_sizes.dart';
import 'package:team3/shared/design/app_text_styles.dart';
import 'package:team3/shared/helpers/validators.dart';
import 'package:team3/shared/mvvm/view_model_builder.dart';

/// TODO(login_register): дизайн, нишон/пинҳон кардани парол.
class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _userName = TextEditingController();
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [_userName, _fullName, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit(RegisterViewModel vm) async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await vm.register(
      RegisterModel(
        userName: _userName.text.trim(),
        fullName: _fullName.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        confirmPassword: _confirm.text,
      ),
    );
    if (ok && mounted) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.shell, (_) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ViewModelBuilder<RegisterViewModel>(
      create: RegisterViewModel.new,
      builder: (context, vm) => Scaffold(
        appBar: AppBar(),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Text('Instagram', style: AppTextStyles.logo),
                const SizedBox(height: AppSizes.xl),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(hintText: 'Email'),
                  validator: Validators.email,
                ),
                const SizedBox(height: AppSizes.s),
                TextFormField(
                  controller: _fullName,
                  decoration: const InputDecoration(hintText: 'Full name'),
                  validator: Validators.required,
                ),
                const SizedBox(height: AppSizes.s),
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
                  validator: Validators.password,
                ),
                const SizedBox(height: AppSizes.s),
                TextFormField(
                  controller: _confirm,
                  obscureText: true,
                  decoration: const InputDecoration(
                    hintText: 'Confirm password',
                  ),
                  validator: (v) =>
                      v == _password.text ? null : 'Паролҳо як нестанд',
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
                  child: Text(vm.isLoading ? '...' : 'Sign up'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
