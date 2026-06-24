import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:potsecsrcplatform/Executives/executives.dart';
import 'package:potsecsrcplatform/Students/page.dart';

import 'Homepage/homepage.dart';
import 'firebase_options.dart';

// ─── Colour tokens ──────────────────────────────────────────────
class C {
  static const navy      = Color(0xFF0A1628);
  static const navyLight = Color(0xFF142240);
  static const gold      = Color(0xFFC9A84C);
  static const goldPale  = Color(0xFFF7EDD5);
  static const goldLight = Color(0xFFE8C96A);
  static const cream     = Color(0xFFF8F5F0);
  static const slate     = Color(0xFF6B7A99);
  static const divider   = Color(0x1A0A1628);
  static const white     = Color(0xFFFFFFFF);
}

Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: C.navy,
    statusBarIconBrightness: Brightness.light,
  ));
  runApp(const PostsecSrcApp());
}

class PostsecSrcApp extends StatelessWidget {
  const PostsecSrcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Postsec SRC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: C.cream,
        fontFamily: GoogleFonts.inter().fontFamily,
      ),
      home: Homepage(),
    );
  }
}

// ════════════════════════════════════════════════════════════════
//  HOMEPAGE  —  same logic as your original:
//  Scaffold → body → ListView → [greeting, stat row, dept row]
// ════════════════════════════════════════════════════════════════
