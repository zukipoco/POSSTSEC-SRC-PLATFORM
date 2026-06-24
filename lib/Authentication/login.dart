import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:potsecsrcplatform/Authentication/register.dart';
import 'package:sizer/sizer.dart';

import '../Homepage/homepage.dart';


class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {

  // ── Original logic fields (unchanged) ──
  bool _loginFormLoading = false;
  String _loginEmail    = '';
  String _loginPassword = '';

  late FocusNode _passwordFocusNode;
  late FocusNode _emailFocusNode;

  final TextEditingController _emailController    = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;

  // ── Animation Controllers ──
  late AnimationController _bgController;
  late AnimationController _entryController;
  late AnimationController _orbitController;
  late AnimationController _shimmerController;
  late AnimationController _btnController;

  late Animation<double> _bgRotate;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<Offset> _formSlide;
  late Animation<double> _formFade;
  late Animation<double> _orbit;
  late Animation<double> _shimmer;
  late Animation<double> _btnScale;

  // ── Theme ──
  static const Color _bgDark      = Color(0xFF0A0E21);
  static const Color _cardDark    = Color(0xFF1D1E33);
  static const Color _surfaceColor= Color(0xFF151829);
  static const Color _accentBlue  = Color(0xFF00D4FF);
  static const Color _accentPurple= Color(0xFF7B2FFF);
  static const Color _accentGold  = Color(0xFFFFCC00);

  // ── Demo credentials ──
  static const String _demoEmail    = 'mustapha@gmail.com';
  static const String _demoPassword = 'mustapha';

  @override
  void initState() {
    super.initState();

    _passwordFocusNode = FocusNode();
    _emailFocusNode    = FocusNode();

    // ── Bg blob rotation ──
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 20))..repeat();
    _bgRotate = Tween<double>(begin: 0, end: 2 * pi).animate(_bgController);

    // ── Entry stagger ──
    _entryController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
    _logoScale = Tween<double>(begin: 0.6, end: 1.0)
        .animate(CurvedAnimation(parent: _entryController, curve: const Interval(0.0, 0.55, curve: Curves.elasticOut)));
    _logoFade = CurvedAnimation(parent: _entryController, curve: const Interval(0.0, 0.4, curve: Curves.easeOut));
    _formSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero)
        .animate(CurvedAnimation(parent: _entryController, curve: const Interval(0.35, 1.0, curve: Curves.easeOutCubic)));
    _formFade = CurvedAnimation(parent: _entryController, curve: const Interval(0.35, 1.0, curve: Curves.easeOut));

    // ── Orbiting dots on logo ──
    _orbitController = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat();
    _orbit = Tween<double>(begin: 0, end: 2 * pi).animate(_orbitController);

    // ── Shimmer on demo badge ──
    _shimmerController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
    _shimmer = Tween<double>(begin: -1.5, end: 1.5).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.linear),
    );

    // ── Button press ──
    _btnController = AnimationController(vsync: this,
        duration: const Duration(milliseconds: 100),
        reverseDuration: const Duration(milliseconds: 180));
    _btnScale = Tween<double>(begin: 1.0, end: 0.96)
        .animate(CurvedAnimation(parent: _btnController, curve: Curves.easeIn));

    _entryController.forward();
  }

  @override
  void dispose() {
    _passwordFocusNode.dispose();
    _emailFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _bgController.dispose();
    _entryController.dispose();
    _orbitController.dispose();
    _shimmerController.dispose();
    _btnController.dispose();
    super.dispose();
  }

  // ── Original alert dialog (logic unchanged) ──
  Future<void> _alertDialogBuilder(String error) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: _cardDark,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.redAccent.withOpacity(0.4)),
              boxShadow: [
                BoxShadow(color: Colors.redAccent.withOpacity(0.2), blurRadius: 30),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 36),
                ),
                const SizedBox(height: 16),
                const Text('Login Error',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text(error,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white54, fontSize: 13, height: 1.5)),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Original login logic (unchanged) ──
  Future<void> _loginAccount() async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .signInWithEmailAndPassword(email: _loginEmail, password: _loginPassword);

      DocumentSnapshot userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!userDoc.exists) {
        _alertDialogBuilder("User data not found.");
        return;
      }

      String role = userDoc['role'] ?? 'Seller';
      if (role != "Seller") {
        _alertDialogBuilder("Only Buyer can log in to this app.");
        await FirebaseAuth.instance.signOut();
        return;
      }

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => Homepage(),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          ),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } on FirebaseAuthException catch (e) {
      _alertDialogBuilder(e.message ?? 'Login failed');
    } catch (e) {
      _alertDialogBuilder(e.toString());
    }
  }

  // ── Original submit (unchanged) ──
  void _submitForm() async {
    setState(() => _loginFormLoading = true);
    await _loginAccount();
    setState(() => _loginFormLoading = false);
  }

  // ── Demo login: fills credentials then submits ──
  void _fillDemoCredentials() {
    setState(() {
      _loginEmail    = _demoEmail;
      _loginPassword = _demoPassword;
      _emailController.text    = _demoEmail;
      _passwordController.text = _demoPassword;
    });
    // Brief delay so user sees the fill animation, then submit
    Future.delayed(const Duration(milliseconds: 400), _submitForm);
  }

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return Scaffold(
          backgroundColor: _bgDark,
          body: Stack(
            children: [
              // ── Animated background blobs ──
              _buildBackground(),

              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      SizedBox(height: 3.h),

                      // ── Logo / Hero ──
                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: _buildLogoSection(),
                        ),
                      ),

                      SizedBox(height: 4.h),

                      // ── Demo Login Badge ──
                      FadeTransition(
                        opacity: _formFade,
                        child: _buildDemoBadge(),
                      ),

                      SizedBox(height: 2.h),

                      // ── Form Card ──
                      SlideTransition(
                        position: _formSlide,
                        child: FadeTransition(
                          opacity: _formFade,
                          child: _buildFormCard(context),
                        ),
                      ),

                      SizedBox(height: 3.h),

                      // ── Footer ──
                      FadeTransition(
                        opacity: _formFade,
                        child: _buildFooter(),
                      ),

                      SizedBox(height: 3.h),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ── Animated background blobs ──
  Widget _buildBackground() {
    return AnimatedBuilder(
      animation: _bgRotate,
      builder: (_, __) {
        return Stack(
          children: [
            // Top-left blob
            Positioned(
              top: -80,
              left: -80,
              child: Transform.rotate(
                angle: _bgRotate.value * 0.3,
                child: Container(
                  width: 280,
                  height: 280,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [_accentPurple.withOpacity(0.25), Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),
            // Bottom-right blob
            Positioned(
              bottom: -60,
              right: -60,
              child: Transform.rotate(
                angle: -_bgRotate.value * 0.2,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [_accentBlue.withOpacity(0.18), Colors.transparent],
                    ),
                  ),
                ),
              ),
            ),
            // Middle accent
            Positioned(
              top: 200,
              right: -40,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [_accentGold.withOpacity(0.1), Colors.transparent],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ── Logo section with orbiting dots ──
  Widget _buildLogoSection() {
    return Column(
      children: [
        SizedBox(
          width: 130,
          height: 130,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer glow
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [_accentPurple.withOpacity(0.2), Colors.transparent],
                  ),
                ),
              ),
              // Dashed ring
              CustomPaint(
                size: const Size(115, 115),
                painter: _DashedCirclePainter(_accentBlue.withOpacity(0.2)),
              ),
              // Orbiting dot
              AnimatedBuilder(
                animation: _orbit,
                builder: (_, __) {
                  final x = 52 * cos(_orbit.value);
                  final y = 52 * sin(_orbit.value);
                  return Transform.translate(
                    offset: Offset(x, y),
                    child: Container(
                      width: 10, height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _accentBlue,
                        boxShadow: [BoxShadow(color: _accentBlue.withOpacity(0.7), blurRadius: 8)],
                      ),
                    ),
                  );
                },
              ),
              // Counter-orbiting dot
              AnimatedBuilder(
                animation: _orbit,
                builder: (_, __) {
                  final x = 52 * cos(_orbit.value + pi);
                  final y = 52 * sin(_orbit.value + pi);
                  return Transform.translate(
                    offset: Offset(x, y),
                    child: Container(
                      width: 7, height: 7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _accentGold,
                        boxShadow: [BoxShadow(color: _accentGold.withOpacity(0.6), blurRadius: 6)],
                      ),
                    ),
                  );
                },
              ),
              // Logo circle
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [_accentPurple, _accentBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(color: _accentPurple.withOpacity(0.5), blurRadius: 24, offset: const Offset(0, 8)),
                  ],
                ),
                child: const Icon(Icons.wifi_rounded, color: Colors.white, size: 40),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [_accentBlue, _accentPurple],
          ).createShader(bounds),
          child: Text(
            'Fidaus Shop',
            style: TextStyle(
              fontSize: 18.sp,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 3,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Welcome back — please sign in',
          style: TextStyle(color: Colors.white38, fontSize: 10.sp, letterSpacing: 0.5),
        ),
      ],
    );
  }

  // ── Demo login shimmer badge ──
  Widget _buildDemoBadge() {
    return GestureDetector(
      onTap: _fillDemoCredentials,
      child: AnimatedBuilder(
        animation: _shimmer,
        builder: (_, child) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(40),
              border: Border.all(color: _accentGold.withOpacity(0.4)),
              gradient: LinearGradient(
                colors: [
                  _accentGold.withOpacity(0.08),
                  _accentGold.withOpacity(0.18),
                  _accentGold.withOpacity(0.08),
                ],
                stops: [
                  (_shimmer.value - 0.5).clamp(0.0, 1.0),
                  _shimmer.value.clamp(0.0, 1.0),
                  (_shimmer.value + 0.5).clamp(0.0, 1.0),
                ],
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: _accentGold.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.bolt_rounded, color: _accentGold, size: 14),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Try Demo Account',
                        style: TextStyle(color: _accentGold, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                    const SizedBox(height: 1),
                    Text('mustapha@gmail.com  •  mustapha',
                        style: TextStyle(color: _accentGold.withOpacity(0.6), fontSize: 10)),
                  ],
                ),
                const SizedBox(width: 10),
                const Icon(Icons.arrow_forward_ios_rounded, color: _accentGold, size: 12),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Form card ──
  Widget _buildFormCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: _cardDark,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 30, offset: const Offset(0, 12)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // ── Section label ──
          const Text('SIGN IN', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 3)),
          const SizedBox(height: 20),

          // ── Email field ──
          _buildInputField(
            controller: _emailController,
            hint: 'Email Address',
            icon: Icons.email_outlined,
            focusNode: _emailFocusNode,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onChanged: (v) => _loginEmail = v,
            onSubmitted: (_) => FocusScope.of(context).requestFocus(_passwordFocusNode),
          ),

          const SizedBox(height: 14),

          // ── Password field ──
          _buildInputField(
            controller: _passwordController,
            hint: 'Password',
            icon: Icons.lock_outline_rounded,
            focusNode: _passwordFocusNode,
            keyboardType: TextInputType.visiblePassword,
            textInputAction: TextInputAction.done,
            onChanged: (v) => _loginPassword = v,
            onSubmitted: (_) => _submitForm(),
            isPassword: true,
          ),

          const SizedBox(height: 10),

          // ── Forgot password ──
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () {}, // original TODO preserved
              child: const Text(
                'Forgot password?',
                style: TextStyle(color: _accentBlue, fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),

          const SizedBox(height: 24),

          // ── Login button ──
          ScaleTransition(
            scale: _btnScale,
            child: GestureDetector(
              onTapDown: (_) { _btnController.forward(); _submitForm(); },
              onTapUp:   (_) => _btnController.reverse(),
              onTapCancel: () => _btnController.reverse(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: _loginFormLoading
                        ? [_accentPurple.withOpacity(0.6), _accentBlue.withOpacity(0.6)]
                        : [_accentPurple, _accentBlue],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(color: _accentPurple.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 8)),
                  ],
                ),
                child: Center(
                  child: _loginFormLoading
                      ? const SizedBox(
                    width: 24, height: 24,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                  )
                      : const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.login_rounded, color: Colors.white, size: 20),
                      SizedBox(width: 10),
                      Text('Sign In', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.5)),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // ── Divider ──
          Row(
            children: [
              Expanded(child: Divider(color: Colors.white12)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text('OR', style: TextStyle(color: Colors.white24, fontSize: 11, fontWeight: FontWeight.w700)),
              ),
              Expanded(child: Divider(color: Colors.white12)),
            ],
          ),

          const SizedBox(height: 16),

          // ── Register button ──
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              PageRouteBuilder(
                pageBuilder: (_, __, ___) => const RegisterPage(),
                transitionsBuilder: (_, animation, __, child) => FadeTransition(
                  opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
                  child: child,
                ),
                transitionDuration: const Duration(milliseconds: 350),
              ),
            ),
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: _accentBlue.withOpacity(0.35)),
              ),
              child: const Center(
                child: Text(
                  'Create New Account',
                  style: TextStyle(color: _accentBlue, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Custom input field ──
  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required FocusNode focusNode,
    required TextInputType keyboardType,
    required TextInputAction textInputAction,
    required ValueChanged<String> onChanged,
    required ValueChanged<String> onSubmitted,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _surfaceColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        obscureText: isPassword ? _obscurePassword : false,
        style: const TextStyle(color: Colors.white, fontSize: 14),
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
          prefixIcon: Icon(icon, color: Colors.white38, size: 20),
          suffixIcon: isPassword
              ? GestureDetector(
            onTap: () => setState(() => _obscurePassword = !_obscurePassword),
            child: Icon(
              _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: Colors.white38, size: 20,
            ),
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
        ),
      ),
    );
  }

  // ── Footer ──
  Widget _buildFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _footerBadge(Icons.lock_outline_rounded, 'Secure'),
            const SizedBox(width: 20),
            _footerBadge(Icons.verified_user_outlined, 'Verified'),
            const SizedBox(width: 20),
            _footerBadge(Icons.bolt_rounded, 'Instant'),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          '© 2025 Mustapha Rahman',
          style: TextStyle(color: Colors.white24, fontSize: 9.sp),
        ),
      ],
    );
  }

  Widget _footerBadge(IconData icon, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.white24, size: 16),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white24, fontSize: 10, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ── Dashed circle painter ──
class _DashedCirclePainter extends CustomPainter {
  final Color color;
  _DashedCirclePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const dashCount = 20;
    const gapFraction = 0.38;

    for (int i = 0; i < dashCount; i++) {
      final startAngle = (2 * pi / dashCount) * i;
      final sweepAngle = (2 * pi / dashCount) * (1 - gapFraction);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle, sweepAngle, false, paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}