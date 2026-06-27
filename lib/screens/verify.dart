import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fuel/wrapper.dart';
import 'package:get/get.dart';
import 'signin.dart';

class Verify extends StatefulWidget {
  final VoidCallback onToggleTheme; // ✅ REQUIRED

  const Verify({
    super.key,
    required this.onToggleTheme,
  });

  @override
  State<Verify> createState() => _VerifyState();
}

class _VerifyState extends State<Verify> {
  bool canResend = false;
  Timer? timer;
  int countdown = 60;

  @override
  void initState() {
    super.initState();
    sendVerificationEmail();
    startTimer();
    autoCheckVerification();
  }

  // ---------------- SEND EMAIL ----------------
  Future<void> sendVerificationEmail() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();

        Get.snackbar(
          "Verification Sent",
          "Check your email inbox.",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar("Error", e.toString());
    }
  }

  // ---------------- AUTO CHECK EVERY 5s ----------------
  void autoCheckVerification() {
    Timer.periodic(const Duration(seconds: 5), (timer) async {
      final user = FirebaseAuth.instance.currentUser;
      await user?.reload();

      if (user != null && user.emailVerified) {
        timer.cancel();
        Get.offAll(
          () => Wrapper(onToggleTheme: widget.onToggleTheme),
        );
      }
    });
  }

  // ---------------- RESEND TIMER ----------------
  void startTimer() {
    countdown = 60;
    canResend = false;

    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      setState(() {
        countdown--;
        if (countdown == 0) {
          canResend = true;
          timer.cancel();
        }
      });
    });
  }

  // ---------------- BACK TO SIGN IN ----------------
  void goBack() async {
    await FirebaseAuth.instance.signOut();
    Get.offAll(
      () => Signin(onToggleTheme: widget.onToggleTheme),
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Verify Email"),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: goBack,
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.email_outlined, size: 90, color: Colors.orange),

            const SizedBox(height: 20),

            const Text(
              "A verification link has been sent.\nPlease verify your email.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 25),

            Text(
              canResend
                  ? "You can resend the email."
                  : "Resend in $countdown seconds",
              style: const TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: canResend
                  ? () {
                      sendVerificationEmail();
                      startTimer();
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
              ),
              child: const Text("Resend Email"),
            ),

            const SizedBox(height: 25),

            ElevatedButton(
              onPressed: () async {
                final user = FirebaseAuth.instance.currentUser;
                await user?.reload();

                if (user != null && user.emailVerified) {
                  Get.offAll(
                    () => Wrapper(onToggleTheme: widget.onToggleTheme),
                  );
                } else {
                  Get.snackbar(
                    "Not Verified",
                    "Please verify your email first.",
                    snackPosition: SnackPosition.BOTTOM,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
              ),
              child: const Text("Continue"),
            ),

            const SizedBox(height: 20),

            TextButton(
              onPressed: goBack,
              child: const Text(
                "Wrong email? Go back to Sign In",
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
