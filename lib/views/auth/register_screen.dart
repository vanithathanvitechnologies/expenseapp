import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/language_provider.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_strings.dart';
import '../../widgets/expense_background.dart';
import '../../widgets/thanvibiz_logo.dart';
import '../main_navigation_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _enableBiometrics = true;

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = Provider.of<AuthProvider>(context, listen: false);

    final success = await auth.login(
      _emailController.text.trim(),
      _passwordController.text.trim(),
    );

    if (success && mounted) {
      if (_enableBiometrics) {
        await auth.toggleBiometric(true);
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final langProv = context.watch<LanguageProvider>();
    final isTa = langProv.isTamil;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ThanvibizLogo.appBarBadge(
              context,
              size: 30,
              isTamil: isTa,
              allowTapToChange: false,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                AppStrings.createAccount(isTa),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: AppColors.textPrimary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: ExpenseBackground(
        showFloatingElements: true,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ThanvibizLogo(
                      size: 72,
                      showText: true,
                      isTamil: isTa,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // White Card Overlay Container
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: AppColors.cardBorder),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF6C5CE7).withOpacity(0.06),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _nameController,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: AppStrings.fullNameLabel(isTa),
                            prefixIcon: const Icon(Icons.person_outline, color: AppColors.primary),
                            fillColor: const Color(0xFFF9F8FE),
                          ),
                          validator: (v) => (v == null || v.isEmpty) ? AppStrings.pleaseEnterName(isTa) : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: AppStrings.emailLabel(isTa),
                            prefixIcon: const Icon(Icons.email_outlined, color: AppColors.primary),
                            fillColor: const Color(0xFFF9F8FE),
                          ),
                          validator: (v) => (v == null || !v.contains('@')) ? AppStrings.pleaseEnterValidEmail(isTa) : null,
                        ),
                        const SizedBox(height: 16),

                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          style: const TextStyle(color: AppColors.textPrimary),
                          decoration: InputDecoration(
                            labelText: AppStrings.passwordLabel(isTa),
                            prefixIcon: const Icon(Icons.lock_outline, color: AppColors.primary),
                            fillColor: const Color(0xFFF9F8FE),
                          ),
                          validator: (v) => (v == null || v.length < 6) ? AppStrings.passwordMinLength(isTa) : null,
                        ),
                        const SizedBox(height: 20),

                        SwitchListTile(
                          title: Text(AppStrings.biometricTitle(isTa), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.textPrimary)),
                          subtitle: Text(AppStrings.biometricDesc(isTa), style: const TextStyle(fontSize: 11, color: AppColors.textSecondary)),
                          value: _enableBiometrics,
                          activeThumbColor: AppColors.primary,
                          contentPadding: EdgeInsets.zero,
                          onChanged: (val) => setState(() => _enableBiometrics = val),
                        ),
                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _handleRegister,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            child: Text(AppStrings.registerAndContinue(isTa), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
