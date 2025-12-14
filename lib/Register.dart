import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'welcome_screen.dart';
import 'Login.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();

  @override
  void dispose() {
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  // ----------------------------- API Call -----------------------------
  Future<void> _registerUser() async {
    final url = Uri.parse("http://127.0.0.1:8000/api/register/");
    // Use 10.0.2.2 for Android emulator. Use 127.0.0.1 for Windows.

    final body = jsonEncode({
      "name": _usernameCtrl.text.trim(),
      "email": _emailCtrl.text.trim(),
      "password": _passwordCtrl.text.trim(),
      "confirm_password": _confirmPasswordCtrl.text.trim(),
    });

    final headers = {"Content-Type": "application/json"};

    final response = await http.post(url, headers: headers, body: body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data["message"])),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
      );
    } else {
      final err = jsonDecode(response.body);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${err['errors']}")),
      );
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      _registerUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topHeight = MediaQuery.of(context).size.height * 0.36;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Container(
                  height: topHeight,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFFFFD9B3),
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(26),
                      bottomRight: Radius.circular(26),
                    ),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'MOJI FOOD',
                          style: TextStyle(
                            fontSize: 30,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFCC6A2F),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: 110,
                          height: 110,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.blueAccent,
                              width: 3,
                            ),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/Logo.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(child: Container()),
              ],
            ),

            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(top: topHeight - 40, left: 18, right: 18),
                child: Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),

                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "Register",
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Register now and get a discount!",
                            style: TextStyle(fontSize: 12, color: Colors.black54),
                          ),

                          const SizedBox(height: 18),

                          TextFormField(
                            controller: _usernameCtrl,
                            decoration: const InputDecoration(hintText: "Username"),
                            validator: (v) =>
                                v!.isEmpty ? "Please enter username" : null,
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _emailCtrl,
                            decoration: const InputDecoration(hintText: 'Email'),
                            validator: (v) {
                              if (v!.isEmpty) return "Enter email";
                              if (!v.contains("@")) return "Invalid email";
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: !_passwordVisible,
                            decoration: InputDecoration(
                              hintText: 'Password',
                              suffixIcon: IconButton(
                                icon: Icon(
                                    _passwordVisible ? Icons.visibility : Icons.visibility_off),
                                onPressed: () {
                                  setState(() => _passwordVisible = !_passwordVisible);
                                },
                              ),
                            ),
                            validator: (v) =>
                                v!.length < 6 ? "Min 6 characters" : null,
                          ),
                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _confirmPasswordCtrl,
                            obscureText: !_confirmPasswordVisible,
                            decoration: InputDecoration(
                              hintText: 'Confirm Password',
                              suffixIcon: IconButton(
                                icon: Icon(_confirmPasswordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off),
                                onPressed: () {
                                  setState(() =>
                                      _confirmPasswordVisible = !_confirmPasswordVisible);
                                },
                              ),
                            ),
                            validator: (v) =>
                                v != _passwordCtrl.text ? "Passwords do not match" : null,
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text("Register", style: TextStyle(fontSize: 16)),
                            ),
                          ),

                          const SizedBox(height: 12),

                          GestureDetector(
                            onTap: () {
                              Navigator.pushReplacement(context,
                                MaterialPageRoute(builder: (_) => const LoginPage()));
                            },
                            child: const Text(
                              "Already have an account? Login",
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),

                          const Text(
                            "By continuing, you agree to Moji Food's Terms & Conditions.",
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 11),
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
      ),
    );
  }
}
