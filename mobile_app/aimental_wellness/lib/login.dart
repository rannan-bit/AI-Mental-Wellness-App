import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;

import 'Doctor/Doctorhome.dart';
import 'Doctor/doctorsignup.dart';
import 'forgettpassword.dart';
import 'signup.dart';
import 'home.dart';
import 'main.dart';

class MyLoginPage extends StatefulWidget {
  const MyLoginPage({super.key, required this.title});
  final String title;

  @override
  State<MyLoginPage> createState() => _MyLoginPageState();
}

class _MyLoginPageState extends State<MyLoginPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _usernametextController = TextEditingController();
  final TextEditingController _passwordtextController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  late AnimationController _animController;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  // ── Design tokens ─────────────────────────────────────────────────────────
  static const Color _lavender     = Color(0xFFE0E7FF);
  static const Color _coolGray     = Color(0xFFF8FAFC);
  static const Color _skyBlue      = Color(0xFFDFF6FF);
  static const Color _mint         = Color(0xFFE6FFFA);
  static const Color _accentIndigo = Color(0xFF6366F1);
  static const Color _accentTeal   = Color(0xFF14B8A6);
  static const Color _textDark     = Color(0xFF1E293B);
  static const Color _textMuted    = Color(0xFF94A3B8);
  static const Color _cardBg       = Color(0xFFFEFEFF);

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _fadeAnim = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.07), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animController, curve: Curves.easeOut));
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    _usernametextController.dispose();
    _passwordtextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => const MyHomePage(title: '')));
        return false;
      },
      child: Scaffold(
        body: Stack(
          children: [
            // ── Pastel gradient background ─────────────────────────────
            Container(
              width: double.infinity,
              height: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  stops: [0.0, 0.35, 0.65, 1.0],
                  colors: [_lavender, _skyBlue, _mint, _coolGray],
                ),
              ),
            ),

            // ── Floating blurred depth blobs ───────────────────────────
            _blob(top: -70,  left: -70,  size: 230,
                color: const Color(0xFFC7D2FE).withOpacity(0.50)),
            _blob(top: size.height * 0.28, right: -90, size: 200,
                color: const Color(0xFFA5F3FC).withOpacity(0.38)),
            _blob(top: size.height * 0.58, left: -55, size: 175,
                color: const Color(0xFFBBF7D0).withOpacity(0.32)),
            _blob(bottom: -80, right: -50, size: 260,
                color: const Color(0xFFE0E7FF).withOpacity(0.55)),

            // ── Content ────────────────────────────────────────────────
            SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: size.height - MediaQuery.of(context).padding.top,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(height: 64),

                        FadeTransition(
                          opacity: _fadeAnim,
                          child: SlideTransition(
                              position: _slideAnim, child: _buildHeader()),
                        ),

                        const SizedBox(height: 36),

                        FadeTransition(
                          opacity: _fadeAnim,
                          child: SlideTransition(
                              position: _slideAnim, child: _buildGlassCard()),
                        ),

                        const SizedBox(height: 28),

                        FadeTransition(
                          opacity: _fadeAnim,
                          child: _buildFooterLinks(),
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Blurred pastel blob ───────────────────────────────────────────────────
  Widget _blob({
    double? top, double? left, double? right, double? bottom,
    required double size, required Color color,
  }) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 34, sigmaY: 34),
        child: Container(
          width: size, height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }

  // ── App header ────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 74, height: 74,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [_accentIndigo, _accentTeal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: _accentIndigo.withOpacity(0.28),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.self_improvement_rounded,
              color: Colors.white, size: 36),
        ),
        const SizedBox(height: 16),
        const Text(
          'Healify',
          style: TextStyle(
            fontSize: 33, fontWeight: FontWeight.w800,
            color: _textDark, letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Your journey to peace begins here.',
          style: TextStyle(fontSize: 14, color: _textMuted, letterSpacing: 0.1),
        ),
      ],
    );
  }

  // ── Glassmorphism login card ───────────────────────────────────────────────
  Widget _buildGlassCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          decoration: BoxDecoration(
            color: _cardBg.withOpacity(0.75),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
                color: Colors.white.withOpacity(0.72), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: _accentIndigo.withOpacity(0.07),
                blurRadius: 48, spreadRadius: 0,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome back',
                style: TextStyle(
                  fontSize: 21, fontWeight: FontWeight.w700,
                  color: _textDark, letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sign in to continue your wellness journey',
                style: TextStyle(fontSize: 13, color: _textMuted),
              ),
              const SizedBox(height: 28),

              _buildField(
                controller: _usernametextController,
                label: 'Email Address',
                hint: 'name@email.com',
                icon: Icons.mail_outline_rounded,
              ),
              const SizedBox(height: 18),

              _buildField(
                controller: _passwordtextController,
                label: 'Password',
                hint: '••••••••',
                icon: Icons.lock_outline_rounded,
                isPassword: true,
              ),

              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.push(context,
                      MaterialPageRoute(
                          builder: (_) => const ForgettPassword(title: ''))),
                  style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 4, vertical: 8)),
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(
                        color: _accentIndigo,
                        fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Gradient login button
              SizedBox(
                width: double.infinity, height: 54,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [_accentIndigo, _accentTeal],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _accentIndigo.withOpacity(0.32),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _sendData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16)),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5),
                    )
                        : const Text(
                      'Log In',
                      style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700,
                        color: Colors.white, letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Text input field ──────────────────────────────────────────────────────
  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w600,
                color: _textDark, letterSpacing: 0.2)),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword && _obscurePassword,
            style: const TextStyle(
                fontSize: 15, color: _textDark, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: _accentIndigo, size: 20),
              suffixIcon: isPassword
                  ? IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: _textMuted, size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
              )
                  : null,
              hintText: hint,
              hintStyle: const TextStyle(color: _textMuted, fontSize: 14),
              border: InputBorder.none,
              contentPadding:
              const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
            ),
          ),
        ),
      ],
    );
  }

  // ── Footer navigation links ───────────────────────────────────────────────
  Widget _buildFooterLinks() {
    return Column(
      children: [
        _navLink(
          "Don't have an account?", "Register",
              () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const usersignup(title: ''))),
        ),
        const SizedBox(height: 2),
        _navLink(
          "Are you a professional?", "Doctor Signup",
              () => Navigator.push(context,
              MaterialPageRoute(
                  builder: (_) => const DoctorSignupPage(title: ''))),
        ),
      ],
    );
  }

  Widget _navLink(String text, String action, VoidCallback onTap) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(text, style: const TextStyle(color: _textMuted, fontSize: 13)),
        TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 6)),
          child: Text(action,
              style: const TextStyle(
                  color: _accentIndigo,
                  fontWeight: FontWeight.w700, fontSize: 13)),
        ),
      ],
    );
  }

  // ── API Login ─────────────────────────────────────────────────────────────
  void _sendData() async {
    final uname    = _usernametextController.text.trim();
    final password = _passwordtextController.text.trim();

    if (uname.isEmpty || password.isEmpty) {
      Fluttertoast.showToast(msg: "Please fill all fields");
      return;
    }

    setState(() => _isLoading = true);

    try {
      final sh  = await SharedPreferences.getInstance();
      final url = sh.getString('url').toString();

      final response = await http.post(
        Uri.parse('$url/mobile_login/'),
        body: {'username': uname, 'password': password},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'ok') {
          sh.setString("lid", data['lid'].toString());
          if (data['type'] == 'user') {
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const WellnessHomeScreen()));
          } else if (data['type'] == 'doctor') {
            Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => const DoctorHome()));
          }
        } else {
          Fluttertoast.showToast(msg: 'Invalid Credentials');
        }
      }
    } catch (_) {
      Fluttertoast.showToast(msg: 'Connection Error');
    } finally {
      setState(() => _isLoading = false);
    }
  }
}
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:http/http.dart' as http;
//
// import 'Doctor/Doctorhome.dart';
// import 'Doctor/doctorsignup.dart';
// import 'forgettpassword.dart';
// import 'signup.dart';
// import 'home.dart';
// import 'main.dart';
//
// class MyLoginPage extends StatefulWidget {
//   const MyLoginPage({super.key, required this.title});
//   final String title;
//
//   @override
//   State<MyLoginPage> createState() => _MyLoginPageState();
// }
//
// class _MyLoginPageState extends State<MyLoginPage> {
//   final TextEditingController _usernametextController = TextEditingController();
//   final TextEditingController _passwordtextController = TextEditingController();
//   bool _isLoading = false;
//
//   @override
//   Widget build(BuildContext context) {
//     const primaryTeal = Color(0xFF4DB6AC);
//
//     return WillPopScope(
//       onWillPop: () async {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (context) => const MyHomePage(title: '')),
//         );
//         return false;
//       },
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF7F9FB),
//         body: SingleChildScrollView(
//           child: Column(
//             children: [
//               // 1. ZEN HEADER SECTION
//               Stack(
//                 children: [
//                   Container(
//                     height: 250,
//                     width: double.infinity,
//                     decoration: const BoxDecoration(
//                       color: primaryTeal,
//                       borderRadius: BorderRadius.only(bottomLeft: Radius.circular(80)),
//                     ),
//                   ),
//                   Positioned(
//                     top: 80,
//                     left: 30,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Icon(Icons.spa, color: Colors.white, size: 50),
//                         const SizedBox(height: 15),
//                         const Text(
//                           'Healify',
//                           style: TextStyle(fontSize: 34, color: Colors.white, fontWeight: FontWeight.bold),
//                         ),
//                         Text(
//                           'Your journey to peace begins here.',
//                           style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//
//               const SizedBox(height: 40),
//
//               // 2. INPUT SECTION
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 30),
//                 child: Column(
//                   children: [
//                     _buildInputField(
//                       controller: _usernametextController,
//                       label: "Email Address",
//                       hint: "name@email.com",
//                       icon: Icons.email_outlined,
//                     ),
//                     const SizedBox(height: 20),
//                     _buildInputField(
//                       controller: _passwordtextController,
//                       label: "Password",
//                       hint: "••••••••",
//                       icon: Icons.lock_outline,
//                       isPassword: true,
//                     ),
//
//                     Align(
//                       alignment: Alignment.centerRight,
//                       child: TextButton(
//                         onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgettPassword(title: ''))),
//                         child: const Text("Forgot Password?", style: TextStyle(color: Colors.grey)),
//                       ),
//                     ),
//
//                     const SizedBox(height: 20),
//
//                     // 3. LOGIN BUTTON
//                     SizedBox(
//                       width: double.infinity,
//                       height: 55,
//                       child: ElevatedButton(
//                         onPressed: _isLoading ? null : _sendData,
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: primaryTeal,
//                           foregroundColor: Colors.white,
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
//                           elevation: 0,
//                         ),
//                         child: _isLoading
//                             ? const CircularProgressIndicator(color: Colors.white)
//                             : const Text("LOGIN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
//                       ),
//                     ),
//
//                     const SizedBox(height: 30),
//
//                     // 4. NAVIGATION LINKS
//                     const Divider(),
//                     const SizedBox(height: 20),
//
//                     _buildBottomLink(
//                         context,
//                         "Don't have an account?",
//                         "Register",
//                             () => Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupPage(title: '')))
//                     ),
//
//                     _buildBottomLink(
//                         context,
//                         "Are you a professional?",
//                         "Doctor Signup",
//                             () => Navigator.push(context, MaterialPageRoute(builder: (context) => const DoctorSignupPage(title: '')))
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildInputField({required TextEditingController controller, required String label, required String hint, required IconData icon, bool isPassword = false}) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 14)),
//         const SizedBox(height: 8),
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
//           ),
//           child: TextField(
//             controller: controller,
//             obscureText: isPassword,
//             decoration: InputDecoration(
//               prefixIcon: Icon(icon, color: const Color(0xFF4DB6AC), size: 20),
//               hintText: hint,
//               border: InputBorder.none,
//               contentPadding: const EdgeInsets.symmetric(vertical: 15),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildBottomLink(BuildContext context, String text, String action, VoidCallback onTap) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         Text(text, style: const TextStyle(color: Colors.black54, fontSize: 14)),
//         TextButton(
//           onPressed: onTap,
//           child: Text(action, style: const TextStyle(color: Color(0xFF4DB6AC), fontWeight: FontWeight.bold)),
//         ),
//       ],
//     );
//   }
//
//   void _sendData() async {
//     String uname = _usernametextController.text.trim();
//     String password = _passwordtextController.text.trim();
//
//     if (uname.isEmpty || password.isEmpty) {
//       Fluttertoast.showToast(msg: "Please fill all fields");
//       return;
//     }
//
//     setState(() => _isLoading = true);
//
//     try {
//       SharedPreferences sh = await SharedPreferences.getInstance();
//       String url = sh.getString('url').toString();
//
//       final response = await http.post(Uri.parse('$url/mobile_login/'), body: {
//         'username': uname,
//         'password': password,
//       });
//
//       if (response.statusCode == 200) {
//         var data = jsonDecode(response.body);
//         if (data['status'] == 'ok') {
//           sh.setString("lid", data['lid'].toString());
//           if (data['type'] == 'user') {
//             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const WellnessHomeScreen()));
//           } else if (data['type'] == 'doctor') {
//             Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const DoctorHome()));
//           }
//         } else {
//           Fluttertoast.showToast(msg: 'Invalid Credentials');
//         }
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: 'Connection Error');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
// }// import 'dart:convert';
// // import 'package:aimental_wellness/forgettpassword.dart';
// // import 'package:aimental_wellness/signup.dart';
// // import 'package:flutter/material.dart';
// // import 'package:fluttertoast/fluttertoast.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import 'package:http/http.dart' as http;
// //
// // import 'Doctor/Doctorhome.dart';
// // import 'Doctor/doctorsignup.dart';
// // import 'home.dart';
// // import 'main.dart';
// //
// //
// // void main() {
// //   runApp(const MaterialApp(
// //     debugShowCheckedModeBanner: false,
// //     home: MyLoginPage(title: 'Login'),
// //   ));
// // }
// //
// // class MyLoginPage extends StatefulWidget {
// //   const MyLoginPage({super.key, required this.title});
// //   final String title;
// //
// //   @override
// //   State<MyLoginPage> createState() => _MyLoginPageState();
// // }
// //
// // class _MyLoginPageState extends State<MyLoginPage> {
// //   final TextEditingController _usernametextController = TextEditingController();
// //   final TextEditingController _passwordtextController = TextEditingController();
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return WillPopScope(
// //         onWillPop: () async {
// //           Navigator.pushReplacement(
// //             context,
// //             MaterialPageRoute(builder: (context) => const MyHomePage(title: '',)),
// //           );
// //           return false; // Prevent default pop
// //         },
// //         child:Scaffold(
// //           backgroundColor: const Color(0xFFEFF3FF), // Light blue background
// //           body: SingleChildScrollView(
// //             child: Column(
// //               children: [
// //                 // Top Shape and Logo
// //                 Stack(
// //                   children: [
// //                     Container(
// //                       height: 180,
// //                       decoration: const BoxDecoration(
// //                         color: Color(0xFF0047AB),
// //                         borderRadius:
// //                         BorderRadius.only(bottomLeft: Radius.circular(80)),
// //                       ),
// //                     ),
// //                     const Positioned(
// //                       top: 100,
// //                       left: 20,
// //                       child: Text(
// //                         'Smart Billing',
// //                         style: TextStyle(
// //                             fontSize: 32,
// //                             color: Colors.white,
// //                             fontWeight: FontWeight.bold),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //
// //                 const SizedBox(height: 40),
// //
// //                 Padding(
// //                   padding: const EdgeInsets.symmetric(horizontal: 24.0),
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     children: [
// //                       const Text("Email id",
// //                           style:
// //                           TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// //                       const SizedBox(height: 10),
// //                       TextField(
// //                         controller: _usernametextController,
// //                         decoration: InputDecoration(
// //                           hintText: "Enter your email",
// //                           filled: true,
// //                           fillColor: Colors.white,
// //                           border: OutlineInputBorder(
// //                               borderRadius: BorderRadius.circular(8),
// //                               borderSide: BorderSide.none),
// //                         ),
// //                       ),
// //                       const SizedBox(height: 20),
// //                       const Text("Password",
// //                           style:
// //                           TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
// //                       const SizedBox(height: 10),
// //                       TextField(
// //                         controller: _passwordtextController,
// //                         obscureText: true,
// //                         decoration: InputDecoration(
// //                           hintText: "••••••••",
// //                           filled: true,
// //                           fillColor: Colors.white,
// //                           border: OutlineInputBorder(
// //                               borderRadius: BorderRadius.circular(8),
// //                               borderSide: BorderSide.none),
// //                         ),
// //                       ),
// //                       const SizedBox(height: 30),
// //
// //                       // Login Button
// //                       SizedBox(
// //                         width: double.infinity,
// //                         child: ElevatedButton(
// //                           onPressed: _send_data,
// //                           style: ElevatedButton.styleFrom(
// //                             padding: const EdgeInsets.symmetric(vertical: 16),
// //                             backgroundColor: Colors.orange,
// //                             shape: RoundedRectangleBorder(
// //                                 borderRadius: BorderRadius.circular(12)),
// //                           ),
// //                           child: const Text("Login",
// //                               style: TextStyle(color: Colors.white, fontSize: 16)),
// //                         ),
// //                       ),
// //
// //                       const SizedBox(height: 10),
// //                       Align(
// //                         alignment: Alignment.centerRight,
// //                         child: TextButton(
// //                           onPressed: () {
// //                             Navigator.push(context, MaterialPageRoute(builder: (context)=>ForgettPassword(title: '',)));
// //                           },
// //                           child: const Text("Forgot Password ?",
// //                               style: TextStyle(color: Colors.black87)),
// //                         ),
// //                       ),
// //                       const SizedBox(height: 10),
// //
// //                       // Divider
// //                       Row(children: const <Widget>[
// //                         Expanded(child: Divider()),
// //                         Padding(
// //                           padding: EdgeInsets.symmetric(horizontal: 8),
// //                           child: Text("or"),
// //                         ),
// //                         Expanded(child: Divider()),
// //                       ]),
// //                       const SizedBox(height: 20),
// //
// //                       // Facebook Button
// //                       // SizedBox(
// //                       //   width: double.infinity,
// //                       //   child: ElevatedButton.icon(
// //                       //     onPressed: () {},
// //                       //     icon: const Icon(Icons.facebook, color: Colors.white),
// //                       //     label: const Text("Log in with Facebook"),
// //                       //     style: ElevatedButton.styleFrom(
// //                       //         backgroundColor: const Color(0xFF1877F2),
// //                       //         padding: const EdgeInsets.symmetric(vertical: 14),
// //                       //         shape: RoundedRectangleBorder(
// //                       //             borderRadius: BorderRadius.circular(8))),
// //                       //   ),
// //                       // ),
// //                       const SizedBox(height: 30),
// //
// //                       // Register Prompt
// //                       Row(
// //                         mainAxisAlignment: MainAxisAlignment.center,
// //                         children:  [
// //                           Text("Don't have an account? ",
// //                               style: TextStyle(color: Colors.black87)),
// //                           TextButton( onPressed: (){
// //                             Navigator.push(context, MaterialPageRoute(builder: (context)=>SignupPage(title: '',)));
// //                           },
// //                             child: Text("Register",
// //                                 style: TextStyle(
// //                                     fontWeight: FontWeight.bold,
// //                                     color: Colors.orange)),
// //                           ),
// //                         ],
// //                       ),
// //                       Row(
// //                         mainAxisAlignment: MainAxisAlignment.center,
// //                         children:  [
// //                           Text("Doctor? ",
// //                               style: TextStyle(color: Colors.black87)),
// //                           TextButton( onPressed: (){
// //                             Navigator.push(context, MaterialPageRoute(builder: (context)=>DoctorSignupPage(title: '',)));
// //                           },
// //                             child: Text("Signup?",
// //                                 style: TextStyle(
// //                                     fontWeight: FontWeight.bold,
// //                                     color: Colors.orange)),
// //                           ),
// //                         ],
// //                       ),
// //                     ],
// //                   ),
// //                 )
// //               ],
// //             ),
// //           ),
// //         ));
// //   }
// //
// //   void _send_data() async {
// //     String uname = _usernametextController.text;
// //     String password = _passwordtextController.text;
// //
// //     SharedPreferences sh = await SharedPreferences.getInstance();
// //     String url = sh.getString('url').toString();
// //
// //     final urls = Uri.parse('$url/mobile_login/');
// //     try {
// //       final response = await http.post(urls, body: {
// //         'username': uname,
// //         'password': password,
// //       });
// //       if (response.statusCode == 200) {
// //         String status = jsonDecode(response.body)['status'].toString();
// //         String type = jsonDecode(response.body)['type'].toString();
// //         if (status == 'ok') {
// //           String lid = jsonDecode(response.body)['lid'].toString();
// //           sh.setString("lid", lid);
// //           if (type == 'user'){
// //             Navigator.push(
// //               context,
// //               MaterialPageRoute(builder: (context) => BankingDashboard()),
// //             );
// //           }
// //           else if(type=='doctor'){
// //             Navigator.push(context, MaterialPageRoute(builder: (context)=>DoctorHome()));
// //           }
// //
// //
// //         } else {
// //           Fluttertoast.showToast(msg: 'Not Found');
// //         }
// //       } else {
// //         Fluttertoast.showToast(msg: 'Network Error');
// //       }
// //     } catch (e) {
// //       Fluttertoast.showToast(msg: e.toString());
// //     }
// //   }
// // }
