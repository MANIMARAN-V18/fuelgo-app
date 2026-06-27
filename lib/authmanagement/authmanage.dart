import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
//import 'package:google_sign_in/google_sign_in.dart';

class Authmanage {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> signUp(String email, String password) async {
    UserCredential userCredential =
        await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    // 🔥 Send verification email
    await userCredential.user!.sendEmailVerification();
  }

  Future<User?>signInWithGoogle()async{
    try{
      await GoogleSignIn.instance.initialize();
      final GoogleSignInAccount googleUser =await GoogleSignIn.instance.authenticate();
      /*if(googleUser == null){
        throw Exception("Google Signin aborted by user");
      }*/
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;
      final credential =GoogleAuthProvider.credential(
        idToken: googleAuth.idToken
      );
      final userCred =await _auth.signInWithCredential(credential);
      final user =userCred.user;
      return user;
    }on FirebaseAuthException catch(error){
      throw Exception(error.message);
    }
  }
}