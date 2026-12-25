
import 'package:flutter/material.dart';
import 'package:fuel/authmanagement/authmanage.dart';
import 'package:fuel/screens/privacy_terms_screen.dart';
import 'package:fuel/screens/signin.dart';

class Signup extends StatefulWidget {
  final VoidCallback onToggleTheme; // ✅ ADD THIS

  const Signup({
    super.key,
    required this.onToggleTheme, // ✅ REQUIRED
  });

  @override
  State<Signup> createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  bool passVisible1 = true;
  bool passVisible2 = true;
  bool _agreeToTerms = false;

  TextEditingController email = TextEditingController();
  TextEditingController name = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController confirmpassword = TextEditingController();

  final _appSignUp = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Form(
          key: _appSignUp,
          child: ListView(
            children: [
              SizedBox(
                height: 250,
                child: Image.asset("assets/images/signup.png"),
              ),

              // EMAIL
              Padding(
                padding: const EdgeInsets.all(20),
                child: TextFormField(
                  controller: email,
                  validator: (email) =>
                      email!.isEmpty ? 'Enter your Email' : null,
                  decoration: inputStyle("Email", Icons.email),
                ),
              ),

              // NAME
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: TextFormField(
                  controller: name,
                  validator: (name) =>
                      name!.isEmpty ? 'Enter your Username' : null,
                  decoration: inputStyle("Name", Icons.person),
                ),
              ),

              // PASSWORD
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: TextFormField(
                  controller: password,
                  obscureText: passVisible1,
                  validator: (value) =>
                      value!.isEmpty ? 'Enter your Password' : null,
                  decoration: inputStyle("Password", Icons.lock).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        passVisible1
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          passVisible1 = !passVisible1;
                        });
                      },
                    ),
                  ),
                ),
              ),

              // CONFIRM PASSWORD
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: TextFormField(
                  controller: confirmpassword,
                  obscureText: passVisible2,
                  validator: (value) =>
                      value!.isEmpty ? 'Confirm your password' : null,
                  decoration:
                      inputStyle("Confirm Password", Icons.lock).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(
                        passVisible2
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          passVisible2 = !passVisible2;
                        });
                      },
                    ),
                  ),
                ),
              ),

              // TERMS & PRIVACY NOTICE CHECKBOX
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Checkbox(
                      value: _agreeToTerms,
                      activeColor: Colors.orange,
                      onChanged: (val) {
                        setState(() {
                          _agreeToTerms = val ?? false;
                        });
                      },
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const PrivacyTermsScreen(),
                            ),
                          );
                        },
                        child: const Text.rich(
                          TextSpan(
                            text: "I agree to the ",
                            style: TextStyle(fontSize: 12, color: Colors.black87),
                            children: [
                              TextSpan(
                                text: "Terms and Privacy notice",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.underline,
                                  color: Colors.orange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // SIGN UP BUTTON
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: SizedBox(
                  height: 45,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    onPressed: () async {
                      if (!_agreeToTerms) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Please agree to the Terms and Privacy notice",
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }

                      if (_appSignUp.currentState!.validate()) {
                        try {
                          await Authmanage().signUp(
                            email.text.trim(),
                            password.text.trim(),
                          );

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Verification email sent! Please check inbox.",
                              ),
                            ),
                          );

                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => Signin(
                                onToggleTheme: widget.onToggleTheme, // ✅ FIXED
                              ),
                            ),
                          );
                        } catch (e) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Signup failed: $e")),
                          );
                        }
                      }
                    },
                    child: const Text(
                      "Signup",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ),
              ),

              // SIGN IN LINK
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Already have an account? "),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              Signin(onToggleTheme: widget.onToggleTheme),
                        ),
                      );
                    },
                    child: const Text(
                      "Signin",
                      style: TextStyle(color: Colors.orange),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.blueGrey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
      ),
    );
  }
}
