import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fuel/authmanagement/google_signin_services.dart';

import 'package:fuel/screens/forget.dart';
import 'package:fuel/screens/signup.dart';
import 'package:get/get.dart';

class Signin extends StatefulWidget {
  final VoidCallback onToggleTheme; // ✅ ADD THIS
  final String? initialError;

  const Signin({
    super.key,
    required this.onToggleTheme, // ✅ REQUIRED
    this.initialError,
  });

  @override
  State<Signin> createState() => _SigninState();
}

class _SigninState extends State<Signin> {
  bool isPasswordHidden = true;
  final _signInFormKey = GlobalKey<FormState>();

  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialError != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.initialError!)),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Form(
          key: _signInFormKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              SizedBox(
                height: 220,
                child: Image.asset(
                  "assets/images/signin.png",
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "Sign In",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 30),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: email,
                  validator: (email) {
                    if (email!.isEmpty) return 'Enter your Email';
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: "Email",
                    hintText: "Enter your email",
                    prefixIcon: const Icon(Icons.person, color: Colors.blueGrey),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  controller: password,
                  obscureText: isPasswordHidden,
                  validator: (password) {
                    if (password!.isEmpty) return 'Enter your Password';
                    return null;
                  },
                  decoration: InputDecoration(
                    labelText: "Password",
                    prefixIcon: const Icon(Icons.lock, color: Colors.blueGrey),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isPasswordHidden
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          isPasswordHidden = !isPasswordHidden;
                        });
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(17),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(17),
                  ),
                ),
                onPressed: () async {
                  if (_signInFormKey.currentState!.validate()) {
                    try {
                      final cred = await FirebaseAuth.instance
                          .signInWithEmailAndPassword(
                        email: email.text.trim(),
                        password: password.text.trim(),
                      );

                      final user = cred.user;
                      if (user != null) {
                        final tokenResult = await user.getIdTokenResult(true);
                        final role = tokenResult.claims?['role'];
                        if (role != null && role.toString().trim().isNotEmpty) {
                          await FirebaseAuth.instance.signOut();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("This account is not allowed in this app"),
                            ),
                          );
                          return;
                        }
                      }

                      // ✅ PASS THEME TO MAINSCREEN
                      Get.offAllNamed('/home');
                    } on FirebaseAuthException catch (e) {
                      String message = "Login failed";

                      if (e.code == 'user-not-found') {
                        message = "No account found for this email";
                      } else if (e.code == 'wrong-password') {
                        message = "Incorrect password";
                      }

                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(message)),
                      );
                    }
                  }
                },
                child: const Text(
                  "Login",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),

              const SizedBox(height: 10),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) =>  Forget(onToggleTheme: widget.onToggleTheme)),
                    );
                  },
                  child: const Text("Forget password?"),
                ),
              ),

              const SizedBox(height: 10),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("New user?"),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => Signup(onToggleTheme: widget.onToggleTheme)),
                      );
                    },
                    child: const Text(
                      "Signup Now",
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              GoogleSignInWidget(onToggleTheme: widget.onToggleTheme),
            ],
          ),
        ),
      ),
    );
  }
}
