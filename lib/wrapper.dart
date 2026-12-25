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
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasData && snapshot.data != null) {
            final user = snapshot.data!;
            return FutureBuilder<IdTokenResult>(
              future: user.getIdTokenResult(true),
              builder: (context, tokenSnapshot) {
                if (tokenSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final role = tokenSnapshot.data?.claims?['role'];
                if (role != null && role.toString().trim().isNotEmpty) {
                  FirebaseAuth.instance.signOut();
                  return Signin(
                    onToggleTheme: widget.onToggleTheme,
                    initialError: "This account is not allowed in this app",
                  );
                }

                if (user.emailVerified) {
                  return MainScreen(onToggleTheme: widget.onToggleTheme);
                } else {
                  return Verify(onToggleTheme: widget.onToggleTheme);
                }
              },
            );
          } else {
            return Signin(
              onToggleTheme: widget.onToggleTheme,
            );
          }
        },
      ),
    );
  }
}
