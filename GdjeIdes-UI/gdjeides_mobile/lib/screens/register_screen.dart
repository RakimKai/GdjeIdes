import 'package:flutter/material.dart';
import 'package:gdjeides_mobile/models/models.dart';
import 'package:gdjeides_mobile/providers/api.dart';
import 'package:gdjeides_mobile/screens/pocetna_screen.dart';
import 'package:gdjeides_mobile/utils/util.dart';
import 'package:gdjeides_mobile/widgets/widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _ime = TextEditingController();
  final _prezime = TextEditingController();
  final _email = TextEditingController();
  final _username = TextEditingController();
  final _telefon = TextEditingController();
  final _lokacija = TextEditingController();
  final _password = TextEditingController();
  final _potvrda = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    try {
      final data = await Api.post("auth/register", {
        "ime": _ime.text.trim(),
        "prezime": _prezime.text.trim(),
        "email": _email.text.trim(),
        "korisnickoIme": _username.text.trim(),
        "lozinka": _password.text,
        "lozinkaPotvrda": _potvrda.text,
        "telefon": _telefon.text.trim().isEmpty ? null : _telefon.text.trim(),
        "lokacija": _lokacija.text.trim().isEmpty ? null : _lokacija.text.trim(),
      });
      final lr = LoginResponse.fromJson(data);
      Authorization.token = lr.token;
      Authorization.expiresAt = lr.expiresAt;
      Authorization.id = lr.user.id;
      Authorization.username = lr.user.korisnickoIme;
      Authorization.fullName = lr.user.fullName;
      Authorization.email = lr.user.email;
      Authorization.roles = lr.user.uloge;
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PocetnaScreen()), (r) => false);
    } catch (e) {
      setState(() { _error = e.toString().replaceAll("Exception: ", ""); _loading = false; });
    }
  }

  String? _required(String? v) => (v == null || v.isEmpty) ? "Obavezno" : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBg,
      appBar: AppBar(backgroundColor: AppColors.scaffoldBg, elevation: 0, foregroundColor: AppColors.textDark),
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(28, 0, 28, 28),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const BrandG(size: 48),
          const SizedBox(height: 16),
          const Text("Kreiraj nalog", style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text("Pridruži se i otkrij događaje u BiH.", style: TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 24),
          if (_error != null) Container(
            margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.dangerBg, borderRadius: BorderRadius.circular(10)),
            child: Row(children: [
              const Icon(Icons.error_outline, color: AppColors.danger, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(_error!, style: const TextStyle(color: AppColors.danger, fontSize: 13))),
            ]),
          ),
          Form(key: _formKey, child: Column(children: [
            Row(children: [
              Expanded(child: _input(_ime, "Ime", Icons.person_outline, validator: _required)),
              const SizedBox(width: 10),
              Expanded(child: _input(_prezime, "Prezime", Icons.person_outline, validator: _required)),
            ]),
            const SizedBox(height: 12),
            _input(_email, "Email", Icons.email_outlined, keyboard: TextInputType.emailAddress,
              validator: (v) {
                if (v == null || v.isEmpty) return "Obavezno";
                if (!v.contains("@")) return "Neispravan email";
                return null;
              }),
            const SizedBox(height: 12),
            _input(_username, "Korisničko ime", Icons.alternate_email_rounded,
              validator: (v) => v == null || v.length < 3 ? "Najmanje 3 karaktera" : null),
            const SizedBox(height: 12),
            _input(_telefon, "Telefon (opcionalno)", Icons.phone_outlined, keyboard: TextInputType.phone),
            const SizedBox(height: 12),
            _input(_lokacija, "Lokacija (grad)", Icons.place_outlined),
            const SizedBox(height: 12),
            _input(_password, "Lozinka", Icons.lock_outline, obscure: true,
              validator: (v) => v == null || v.length < 6 ? "Najmanje 6 karaktera" : null),
            const SizedBox(height: 12),
            _input(_potvrda, "Potvrda lozinke", Icons.lock_outline, obscure: true,
              validator: (v) => v != _password.text ? "Lozinke se ne poklapaju" : null),
          ])),
          const SizedBox(height: 20),
          PrimaryBtn(label: "Kreiraj nalog", loading: _loading, onTap: _submit),
          const SizedBox(height: 10),
          Center(child: TextButton(onPressed: () => Navigator.pop(context),
            child: const Text.rich(TextSpan(
              style: TextStyle(color: AppColors.textMuted),
              children: [
                TextSpan(text: "Već imaš nalog? "),
                TextSpan(text: "Prijavi se", style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
              ])))),
        ]),
      )),
    );
  }

  Widget _input(TextEditingController c, String label, IconData icon, {bool obscure = false, TextInputType? keyboard, String? Function(String?)? validator}) {
    return TextFormField(
      controller: c, obscureText: obscure, keyboardType: keyboard, validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.textMuted, size: 20),
        filled: true, fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.primary, width: 1.5)),
      ),
    );
  }
}
