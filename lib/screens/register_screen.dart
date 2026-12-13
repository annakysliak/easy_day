import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_colors.dart';
import '../core/widgets/custom_button.dart';
import '../core/widgets/custom_text_field.dart';
import '../core/providers/auth_provider.dart';
import 'main_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  Future<void> _register() async {
    if (_formKey.currentState!.validate()) {
      try {
        await context.read<AuthProvider>().signUp(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
              (route) => false,
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', ''))),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('EasyDay', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 50),
                  CustomTextField(
                    hintText: "Введіть ім'я...",
                    controller: _nameController,
                    validator: (value) =>
                    value == null || value.isEmpty ? 'Обов\'язкове поле' : null,
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    hintText: "Введіть електронну пошту...",
                    controller: _emailController,
                    validator: (value) => value == null || !value.contains('@')
                        ? 'Неправильна пошта'
                        : null,
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    hintText: "Введіть пароль...",
                    obscureText: true,
                    controller: _passwordController,
                    validator: (value) =>
                    value == null || value.length < 6 ? 'Слабкий пароль' : null,
                  ),
                  const SizedBox(height: 20),
                  CustomTextField(
                    hintText: "Підтвердіть пароль...",
                    obscureText: true,
                    controller: _confirmController,
                    validator: (value) => value != _passwordController.text
                        ? 'Паролі не збігаються'
                        : null,
                  ),
                  const SizedBox(height: 35),
                  isLoading
                      ? const CircularProgressIndicator()
                      : CustomButton(
                      text: 'ЗАРЕЄСТРУВАТИСЯ', onPressed: _register),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}