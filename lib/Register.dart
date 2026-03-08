import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'Login.dart';
import 'api_config.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _loading = false;

  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  // ================= REGISTER API =================
  Future<void> _registerUser() async {
    setState(() => _loading = true);

    final url = Uri.parse("${ApiConfig.baseUrl}/register/");

    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "username": _usernameCtrl.text.trim(),
        "email": _emailCtrl.text.trim(),
        "phone": _phoneCtrl.text.trim(),
        // 🔴 If your backend requires password1/password2,
        // change these two lines accordingly
        "password": _passwordCtrl.text.trim(),
      }),
    );

    if (!mounted) return;
    setState(() => _loading = false);

    // DEBUG (you can remove later)
    print("STATUS: ${response.statusCode}");
    print("BODY: ${response.body}");

    if (response.statusCode == 201) {
      // ✅ SUCCESS TOAST
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Register successfully"),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );

      // ⏳ wait so user sees the toast
      Future.delayed(const Duration(seconds: 2), () {
        Navigator.pushReplacement(
  context,
  MaterialPageRoute(
    builder: (_) => LoginPage(
      initialUsername: _usernameCtrl.text.trim(),
      initialPassword: _passwordCtrl.text.trim(),
    ),
  ),
);

      });
    } else {
      // ✅ SHOW REAL BACKEND ERROR
      String errorMessage = "Registration failed";

      try {
        final body = jsonDecode(response.body);

        if (body is Map) {
          if (body["error"] != null) {
            errorMessage = body["error"];
          } else if (body["message"] != null) {
            errorMessage = body["message"];
          } else if (body.values.isNotEmpty) {
            errorMessage = body.values.first.toString();
          }
        }
      } catch (_) {}

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ================= SUBMIT =================
  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Passwords do not match"),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_loading) return;
    _registerUser();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.primaryContainer,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            children: [
              // HEADER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 40),
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(26),
                    bottomRight: Radius.circular(26),
                  ),
                ),
                child: Column(
                  children: [
                    

                    const SizedBox(height: 16),
                    Container(
                      width: 110,
                      height: 110,
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.surface,
                        border: Border.all(color: colors.primary, width: 3),
                      ),
                      child: ClipOval(
                        child: Image.asset(
                          "assets/images/Logo.jpg",
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Text(
                      "MOJI FOOD",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color.fromARGB(255, 255, 253, 253), // brand orange
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),

              // FORM CARD
              Padding(
                padding: const EdgeInsets.all(18),
                child: Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(18),
                  color: colors.surface,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          Text(
                            "Register",
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text("Register now and get a discount!"),
                          const SizedBox(height: 18),

                          _input(_usernameCtrl, "Username"),
                          _input(_emailCtrl, "Email"),
                          _input(
                            _phoneCtrl,
                            "Phone Number",
                            keyboard: TextInputType.phone,
                          ),

                          _passwordField(
                            controller: _passwordCtrl,
                            label: "Password",
                            visible: _passwordVisible,
                            toggle: () => setState(
                              () => _passwordVisible = !_passwordVisible,
                            ),
                          ),
                          _passwordField(
                            controller: _confirmPasswordCtrl,
                            label: "Confirm Password",
                            visible: _confirmPasswordVisible,
                            toggle: () => setState(
                              () => _confirmPasswordVisible =
                                  !_confirmPasswordVisible,
                            ),
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _loading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.white,
                                backgroundColor: const Color(
                                  0xFFFF6B35,
                                ), // darker brand orange
                                disabledBackgroundColor: const Color(
                                  0xFFFF6B35,
                                ),

                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(26),
                                ),
                              ),
                              child: _loading
                                  ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.5,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      "Register",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),

                          const SizedBox(height: 14),

                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginPage(),
                                ),
                              );
                            },
                            child: Text(
                              "Already have an account? Login",
                              style: TextStyle(
                                color: colors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HELPERS =================
  Widget _input(
    TextEditingController c,
    String hint, {
    TextInputType keyboard = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: keyboard,
        decoration: InputDecoration(hintText: hint),
        validator: (v) => v == null || v.isEmpty ? "Required" : null,
      ),
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required bool visible,
    required VoidCallback toggle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        obscureText: !visible,
        decoration: InputDecoration(
          hintText: label,
          suffixIcon: IconButton(
            icon: Icon(visible ? Icons.visibility : Icons.visibility_off),
            onPressed: toggle,
          ),
        ),
        validator: (v) => v != null && v.length < 6 ? "Min 6 characters" : null,
      ),
    );
  }
}
