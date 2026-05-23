import 'dart:ui';
import 'package:flutter/material.dart';
import 'api_service.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 700),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
      begin: Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    _animController.dispose();
    super.dispose();
  }

  void _login() async {
    final username = _userController.text.trim();
    final password = _passController.text.trim();

    if (username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Username dan Password harus diisi"),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final response = await ApiService().login(username, password);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response['status'] == 'success') {
      Navigator.pushReplacementNamed(context, '/dashboard');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response['message'] ?? "Username atau Password Salah!"),
          backgroundColor: Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  Widget _buildUnderlineField({
    required TextEditingController controller,
    required String label,
    bool obscure = false,
    Widget? suffix,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
        SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscure,
          style: TextStyle(color: Colors.white, fontSize: 15),
          cursorColor: Colors.cyanAccent.shade200,
          decoration: InputDecoration(
            isDense: true,
            contentPadding: EdgeInsets.symmetric(vertical: 8),
            suffix: suffix,
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: Colors.white.withOpacity(0.4),
                width: 1.2,
              ),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: Colors.cyanAccent.shade200,
                width: 1.5,
              ),
            ),
            border: UnderlineInputBorder(),
            filled: false,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ── Gradient background ────────────────────────────────────────
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF6B4FA8),
                  Color(0xFF8F5BB5),
                  Color(0xFF5B8DD9),
                  Color(0xFF4A7FC1),
                ],
                stops: [0.0, 0.35, 0.7, 1.0],
              ),
            ),
          ),

          // ── Dekorasi lingkaran ─────────────────────────────────────────
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),

          // ── Siluet kota ────────────────────────────────────────────────
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Opacity(
              opacity: 0.15,
              child: CustomPaint(
                size: Size(double.infinity, 160),
                painter: _CitySkylinePainter(),
              ),
            ),
          ),

          // ── Card login (tanpa BackdropFilter) ──────────────────────────
          Center(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: FadeTransition(
                opacity: _fadeAnim,
                child: SlideTransition(
                  position: _slideAnim,
                  child: Container(
                    width: 360,
                    padding: EdgeInsets.fromLTRB(32, 36, 32, 36),
                    decoration: BoxDecoration(
                      // Glassmorphism tanpa BackdropFilter
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.25),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 30,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ── Logo & Nama ──────────────────────────────
                        Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Center(
                                child: Icon(
                                  Icons.store_rounded,
                                  color: Color(0xFF6B4FA8),
                                  size: 22,
                                ),
                              ),
                            ),
                            SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Toko Rama",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  "Collection",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),

                        SizedBox(height: 28),

                        // ── Judul ────────────────────────────────────
                        Text(
                          "Selamat Datang",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          "Masuk untuk melanjutkan",
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 13,
                          ),
                        ),

                        SizedBox(height: 32),

                        // ── Username ─────────────────────────────────
                        _buildUnderlineField(
                          controller: _userController,
                          label: "Username",
                        ),

                        SizedBox(height: 24),

                        // ── Password ─────────────────────────────────
                        _buildUnderlineField(
                          controller: _passController,
                          label: "Password",
                          obscure: _obscurePassword,
                          suffix: GestureDetector(
                            onTap: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            child: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 18,
                              color: Colors.white.withOpacity(0.6),
                            ),
                          ),
                        ),

                        SizedBox(height: 36),

                        // ── Tombol Login ─────────────────────────────
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _login,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color(0xFF00B4D8),
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: Color(
                                0xFF00B4D8,
                              ).withOpacity(0.5),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: _isLoading
                                ? SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 2,
                                    ),
                                  )
                                : Text(
                                    "Login",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Footer ────────────────────────────────────────────────────
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: FadeTransition(
              opacity: _fadeAnim,
              child: Text(
                "© 2025 Toko Rama Collection",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Painter siluet kota ──────────────────────────────────────────────────────
class _CitySkylinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    final w = size.width;
    final h = size.height;

    path.moveTo(0, h);
    path.lineTo(0, h * 0.55);
    path.lineTo(w * 0.04, h * 0.55);
    path.lineTo(w * 0.04, h * 0.4);
    path.lineTo(w * 0.07, h * 0.4);
    path.lineTo(w * 0.07, h * 0.25);
    path.lineTo(w * 0.10, h * 0.25);
    path.lineTo(w * 0.10, h * 0.55);
    path.lineTo(w * 0.14, h * 0.55);
    path.lineTo(w * 0.14, h * 0.35);
    path.lineTo(w * 0.18, h * 0.35);
    path.lineTo(w * 0.18, h * 0.55);
    path.lineTo(w * 0.22, h * 0.55);
    path.lineTo(w * 0.22, h * 0.20);
    path.lineTo(w * 0.25, h * 0.20);
    path.lineTo(w * 0.25, h * 0.12);
    path.lineTo(w * 0.28, h * 0.12);
    path.lineTo(w * 0.28, h * 0.20);
    path.lineTo(w * 0.31, h * 0.20);
    path.lineTo(w * 0.31, h * 0.45);
    path.lineTo(w * 0.35, h * 0.45);
    path.lineTo(w * 0.35, h * 0.30);
    path.lineTo(w * 0.40, h * 0.30);
    path.lineTo(w * 0.40, h * 0.50);
    path.lineTo(w * 0.55, h * 0.50);
    path.lineTo(w * 0.55, h * 0.28);
    path.lineTo(w * 0.58, h * 0.28);
    path.lineTo(w * 0.58, h * 0.15);
    path.lineTo(w * 0.61, h * 0.15);
    path.lineTo(w * 0.61, h * 0.28);
    path.lineTo(w * 0.64, h * 0.28);
    path.lineTo(w * 0.64, h * 0.50);
    path.lineTo(w * 0.70, h * 0.50);
    path.lineTo(w * 0.70, h * 0.35);
    path.lineTo(w * 0.74, h * 0.35);
    path.lineTo(w * 0.74, h * 0.22);
    path.lineTo(w * 0.77, h * 0.22);
    path.lineTo(w * 0.77, h * 0.35);
    path.lineTo(w * 0.80, h * 0.35);
    path.lineTo(w * 0.80, h * 0.50);
    path.lineTo(w * 0.84, h * 0.50);
    path.lineTo(w * 0.84, h * 0.40);
    path.lineTo(w * 0.88, h * 0.40);
    path.lineTo(w * 0.88, h * 0.55);
    path.lineTo(w * 0.93, h * 0.55);
    path.lineTo(w * 0.93, h * 0.45);
    path.lineTo(w, h * 0.45);
    path.lineTo(w, h);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
