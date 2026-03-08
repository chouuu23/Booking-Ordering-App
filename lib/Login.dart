import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'dart:async';

import 'Register.dart';
import 'home_screen.dart';
import 'auth_provider.dart';
import 'favorite_provider.dart';
import 'user_session.dart';
import 'api_config.dart';

class LoginPage extends StatefulWidget {
  final String? initialUsername;
  final String? initialPassword;

  const LoginPage({
    super.key,
    this.initialUsername,
    this.initialPassword,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}


class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();

  bool _passwordVisible = false;
  bool _isLoading = false;

  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Autofill from RegisterPage
    if (widget.initialUsername != null) {
      _emailCtrl.text = widget.initialUsername!;
    }

    if (widget.initialPassword != null) {
      _passwordCtrl.text = widget.initialPassword!;
    }
  }

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }


  Future<void> _loginUser() async {
  if (_isLoading) return;

  setState(() => _isLoading = true);

  final url = Uri.parse("https://lychou19.pythonanywhere.com/api/login/");

  try {
    final response = await http
    .post(
      url,
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        "username": _emailCtrl.text.trim(),
        "password": _passwordCtrl.text.trim(),
      }),
    )
    .timeout(const Duration(seconds: 60));


    if (!mounted) return;

    Map<String, dynamic> data = {};
    try {
      data = jsonDecode(response.body);
    } catch (_) {}

    if (response.statusCode == 200) {
      UserSession.saveLogin(
      accessToken: data["access"],
      refreshToken: data["refresh"],
    );


      context.read<FavoriteProvider>().favorites.clear();
      await context.read<FavoriteProvider>().loadFavorites();

      await context.read<AuthProvider>().setUser(
        name: data["username"],
        email: data["email"],
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Welcome ${data["username"]}")),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            data["detail"] ??
                data["error"] ??
                "Invalid username or password",
          ),
        ),
      );
    }
  } on TimeoutException {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Connection timeout")),
    );
  } catch (e) {
  debugPrint("LOGIN ERROR: $e");
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(e.toString())),
  );


  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}


  void _submit() {
    if (_formKey.currentState!.validate()) {
      _loginUser();
    }
  }

  @override
  Widget build(BuildContext context) {
    final topHeight = MediaQuery.of(context).size.height * 0.36;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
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
                const Expanded(child: SizedBox()),
              ],
            ),

            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: EdgeInsets.only(
                  top: topHeight - 40,
                  left: 18,
                  right: 18,
                ),
                child: Material(
                  elevation: 6,
                  borderRadius: BorderRadius.circular(18),
                  color: colors.surface,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Login",
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: 14),

                          TextFormField(
                            controller: _emailCtrl,
                            decoration: const InputDecoration(
                              hintText: "Username",
                            ),
                            validator: (v) => v != null && v.isNotEmpty
                                ? null
                                : "Enter username",
                          ),

                          const SizedBox(height: 12),

                          TextFormField(
                            controller: _passwordCtrl,
                            obscureText: !_passwordVisible,
                            decoration: InputDecoration(
                              hintText: "Password",
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _passwordVisible
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: () => setState(
                                  () => _passwordVisible = !_passwordVisible,
                                ),
                              ),
                            ),
                            validator: (v) => v != null && v.length >= 6
                                ? null
                                : "Password too short",
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : _submit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: colors.primary,
                                foregroundColor: colors.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: _isLoading
                                  ? CircularProgressIndicator(
                                      color: colors.onPrimary,
                                    )
                                  : const Text("Login"),
                            ),
                          ),

                          const SizedBox(height: 10),

                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text("Don’t have an account?"),
                              const SizedBox(width: 5),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const RegisterPage(),
                                    ),
                                  );
                                },
                                child: Text(
                                  "Register",
                                  style: TextStyle(
                                    color: colors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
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
