import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/pocetna_screen.dart';
import 'package:gdjeides_mobile/screens/register_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController(text: "mobile");
  final _password = TextEditingController(text: "test");
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final data = await Api.post("auth/login", {"korisnickoIme": _username.text.trim(), "lozinka": _password.text});
      final lr = LoginResponse.fromJson(data);
      Authorization.token = lr.token;
      Authorization.expiresAt = lr.expiresAt;
      Authorization.id = lr.user.id;
      Authorization.username = lr.user.korisnickoIme;
      Authorization.fullName = lr.user.fullName;
      Authorization.email = lr.user.email;
      Authorization.roles = lr.user.uloge;
      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const PocetnaScreen()));
    } catch (e) {
      setState(() { _error = e.toString().replaceAll("Exception: ", ""); _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SizedBox(height: 24),
            const BrandG(size: 60),
            const SizedBox(height: 24),
            RichText(text: const TextSpan(
              style: TextStyle(color: AppColors.textDark, fontSize: 32, fontWeight: FontWeight.w800, height: 1.1),
              children: [
                TextSpan(text: "Karte za sve\nšto se dešava u "),
                TextSpan(text: "BiH.", style: TextStyle(color: AppColors.primary)),
              ],
            )),
            const SizedBox(height: 12),
            const Text("Prijavi se i pronađi sljedeći događaj.", style: TextStyle(color: AppColors.textMuted, fontSize: 14)),
            const SizedBox(height: 32),
            if (_error != null) Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(10)),
              child: Row(children: [
                const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13))),
              ]),
            ),
            Form(key: _formKey, child: Column(children: [
              _input(_username, "Korisničko ime", Icons.person_outline),
              const SizedBox(height: 12),
              _input(_password, "Lozinka", Icons.lock_outline, obscure: true),
            ])),
            const SizedBox(height: 20),
            PrimaryBtn(label: "Prijavi se", loading: _loading, onTap: _submit),
            const SizedBox(height: 12),
            Center(child: TextButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
              child: const Text.rich(TextSpan(
                style: TextStyle(color: AppColors.textMuted),
                children: [
                  TextSpan(text: "Nemaš nalog? "),
                  TextSpan(text: "Registruj se", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                ],
              )),
            )),
          ]),
        ),
      ),
    );
  }

  Widget _input(TextEditingController c, String label, IconData icon, {bool obscure = false}) {
    return TextFormField(
      controller: c, obscureText: obscure,
      validator: (v) => v == null || v.isEmpty ? "Obavezno" : null,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.textMuted),
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      ),
    );
  }
}
