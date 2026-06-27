import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'package:fuel/mainScreen.dart';
import 'package:fuel/screens/signin.dart';
import 'package:fuel/screens/verify.dart';

class Wrapper extends StatefulWidget {
  final VoidCallback onToggleTheme; // ✅ ADD THIS

  const Wrapper({
    super.key,
    required this.onToggleTheme, // ✅ REQUIRED
  });

  @override
  State<Wrapper> createState() => _WrapperState();
}

class _WrapperState extends State<Wrapper> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            if (snapshot.data!.emailVerified) {
              return MainScreen(onToggleTheme: widget.onToggleTheme);

            } else {
              return Verify(onToggleTheme: widget.onToggleTheme);
            }
          } else {
            return Signin(
              onToggleTheme: widget.onToggleTheme, // ✅ PASS IT
            );
          }
        },
      ),
    );
  }
}
