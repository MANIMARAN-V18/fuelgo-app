import 'package:flutter/material.dart';
import 'package:fuel/config/demo_config.dart';
import 'package:fuel/mainScreen.dart';
import 'package:fuel/screens/signin.dart';
import 'package:fuel/screens/signup.dart';
import 'package:fuel/splash_screen.dart';
import 'package:fuel/wrapper.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (kUseEmulator) {
    FirebaseFirestore.instance.useFirestoreEmulator(kEmulatorHost, 8080);
    await FirebaseAuth.instance.useAuthEmulator(kEmulatorHost, 9099);
  }

  runApp(const FuelApp());
}

class FuelApp extends StatefulWidget {
  const FuelApp({super.key});

  @override
  State<FuelApp> createState() => _FuelAppState();
}

class _FuelAppState extends State<FuelApp> {
  ThemeMode _themeMode = ThemeMode.light;

  void toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Petroleum',
      themeMode: _themeMode,
      builder: (context, child) {
        if (!kDemoMode) return child ?? const SizedBox.shrink();
        final topPadding = MediaQuery.of(context).padding.top;
        return Column(
          children: [
            Material(
              color: const Color(0xFFD97706),
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                  top: topPadding > 0 ? topPadding : 4,
                  bottom: 4,
                  left: 8,
                  right: 8,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.school_rounded, size: 13, color: Colors.white),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        kDemoBannerText,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.3,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ],
        );
      },

      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6F7F9),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,

        scaffoldBackgroundColor: const Color(0xFF090909),

        colorScheme: const ColorScheme.dark(
          surface: Color(0xFF121212), 
          primary: Colors.deepOrange,
        ),

        

        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Color(0xFF121212),
          border: OutlineInputBorder(),
        ),

        bottomSheetTheme: const BottomSheetThemeData(
          backgroundColor: Color(0xFF121212),
        ),

        

        listTileTheme: const ListTileThemeData(tileColor: Color(0xFF121212)),

        textTheme: GoogleFonts.poppinsTextTheme(
          ThemeData(brightness: Brightness.dark).textTheme,
        ),
      ),

      initialRoute: '/splash',
      getPages: [
        GetPage(name: '/splash', page: () => const SplashScreen()),
        GetPage(
          name: '/wrapper',
          page: () => Wrapper(onToggleTheme: toggleTheme),
        ),
        GetPage(
          name: '/signin',
          page: () => Signin(onToggleTheme: toggleTheme),
        ),
        GetPage(
          name: '/signup',
          page: () => Signup(onToggleTheme: toggleTheme),
        ),
        GetPage(
          name: '/home',
          page: () => MainScreen(onToggleTheme: toggleTheme),
        ),
      ],
    );
  }
}
