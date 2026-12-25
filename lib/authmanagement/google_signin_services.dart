// import 'package:fuel/authmanagement/authmanage.dart';
// import 'package:flutter/material.dart';
// import 'package:fuel/mainScreen.dart';

// class GoogleSignInWidget extends StatelessWidget {
//   const GoogleSignInWidget({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.all(20.0),
//       child: ElevatedButton(
//         onPressed: () async {
//           final user = await Authmanage().signInWithGoogle();

//           if (user != null) {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (_) => const MainScreen()),
//             );
//           }
//         },

//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           spacing: 0,
//           children: [
//             Image.asset("assets/images/OIP.jpg", width: 30),
//             Text("Signin with Google", style: TextStyle(color: Colors.black)),
//           ],
//         ),
//       ),
//     );
//   }
// }
//import 'package:fuel/authmanagement/authmanage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fuel/authmanagement/authmanage.dart';

import 'package:get/get.dart';

class GoogleSignInWidget extends StatelessWidget {
  final VoidCallback onToggleTheme; // ✅ PASSED FROM PARENT

  const GoogleSignInWidget({
    super.key,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    Future<void> googleSignIn() async {
      try {
        User? user = await Authmanage().signInWithGoogle();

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
          Get.offAllNamed('/home');
        }
      } catch (error) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $error")),
        );
      }
    }

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: ElevatedButton(
        onPressed: googleSignIn,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset("assets/images/OIP.jpg", width: 30),
            const SizedBox(width: 10),
            const Text(
              "Sign in with Google",
              style: TextStyle(color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }
}
