import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:gdjeides_admin/providers/auth_provider.dart';
import 'package:gdjeides_admin/screens/home_screen.dart';
import 'package:gdjeides_admin/utils/util.dart';
import 'package:gdjeides_admin/widgets/brand_mark.dart';
import 'package:gdjeides_admin/widgets/custom_input.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController(text: "desktop");
  final _password = TextEditingController(text: "test");
  final _formKey = GlobalKey<FormState>();
  String? _error;
  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _error = null;
      _loading = true;
    });
    final auth = context.read<AuthProvider>();
    try {
      await auth.login(_username.text.trim(), _password.text);
      if (!Authorization.isAdmin) {
        Authorization.clear();
        setState(() {
          _error = "Nemate administratorska ovlaštenja.";
          _loading = false;
        });
        return;
      }
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      setState(() {
        _error = e.toString().replaceAll("Exception: ", "");
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: Row(
        children: [
          Expanded(
            flex: 5,
            child: Container(
              color: AppColors.brandBlack,
              padding: const EdgeInsets.all(56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      const BrandMark(size: 56),
                      const SizedBox(width: 16),
                      const Text("Gdje Ideš?", style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  const SizedBox(height: 60),
                  RichText(
                    text: const TextSpan(
                      style: TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.w800, height: 1.1),
                      children: [
                        TextSpan(text: "Karte za sve što se dešava u "),
                        TextSpan(text: "BiH", style: TextStyle(color: AppColors.primary)),
                        TextSpan(text: "."),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "Admin panel za upravljanje događajima, izvođačima,\nnarudžbama i analitikom platforme.",
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.6), fontSize: 16, height: 1.6),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(48),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text("Prijava", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.textDark)),
                        const SizedBox(height: 8),
                        const Text("Prijavite se na administratorski račun",
                            style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
                        const SizedBox(height: 32),
                        if (_error != null)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: AppColors.dangerBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
                                const SizedBox(width: 8),
                                Expanded(child: Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13))),
                              ],
                            ),
                          ),
                        CustomInput(
                          labelText: "Korisničko ime",
                          controller: _username,
                          prefixIcon: Icons.person_outline,
                          validator: (v) => (v == null || v.isEmpty) ? 'Obavezno' : null,
                        ),
                        const SizedBox(height: 14),
                        CustomInput(
                          labelText: "Lozinka",
                          controller: _password,
                          prefixIcon: Icons.lock_outline,
                          obscuredText: true,
                          validator: (v) => (v == null || v.isEmpty) ? 'Obavezno' : null,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                              textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                            child: Text(_loading ? "Prijava..." : "Prijavi se"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
