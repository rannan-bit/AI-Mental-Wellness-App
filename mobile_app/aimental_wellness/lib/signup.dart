//
// import 'dart:convert';
// import 'dart:io';
// import 'dart:ui' as ui;
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
// import 'package:image_picker/image_picker.dart';
// import 'package:shared_preferences/shared_preferences.dart';
//
// import 'login.dart';
//
// // ─────────────────────────────────────────────────────────────────────────────
// // Validation rules
// // ─────────────────────────────────────────────────────────────────────────────
// class _Validator {
//   static String? name(String? v) {
//     if (v == null || v.trim().isEmpty) return 'Full name is required';
//     if (v.trim().length < 3) return 'Name must be at least 3 characters';
//     if (!RegExp(r"^[a-zA-Z\s'-]+$").hasMatch(v.trim()))
//       return 'Name can only contain letters, spaces, hyphens, apostrophes';
//     return null;
//   }
//
//   static String? email(String? v) {
//     if (v == null || v.trim().isEmpty) return 'Email is required';
//     if (!RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$').hasMatch(v.trim()))
//       return 'Enter a valid email address';
//     return null;
//   }
//
//   /// Password rules:
//   ///  • 8–32 characters
//   ///  • At least 1 uppercase letter
//   ///  • At least 1 lowercase letter
//   ///  • At least 1 digit
//   ///  • At least 1 special character  (!@#\$%^&*()_+=-...)
//   static String? password(String? v) {
//     if (v == null || v.isEmpty) return 'Password is required';
//     if (v.length < 8) return 'Password must be at least 8 characters';
//     if (v.length > 32) return 'Password must be at most 32 characters';
//     if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Add at least 1 uppercase letter';
//     if (!RegExp(r'[a-z]').hasMatch(v)) return 'Add at least 1 lowercase letter';
//     if (!RegExp(r'[0-9]').hasMatch(v)) return 'Add at least 1 number';
//     if (!RegExp(r'[!@#\$%^&*()_+\-=\[\]{};:"\\|,.<>\/?`~]').hasMatch(v))
//       return 'Add at least 1 special character';
//     return null;
//   }
//
//   static String? confirmPassword(String? v, String original) {
//     if (v == null || v.isEmpty) return 'Please confirm your password';
//     if (v != original) return 'Passwords do not match';
//     return null;
//   }
//
//   static String? phone(String? v) {
//     if (v == null || v.trim().isEmpty) return 'Phone number is required';
//     if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(v.trim()))
//       return 'Enter a valid phone number (7–15 digits)';
//     return null;
//   }
//
//   static String? dob(String? v) {
//     if (v == null || v.trim().isEmpty) return 'Date of birth is required';
//     return null;
//   }
//
//   static String? required(String? v, String field) {
//     if (v == null || v.trim().isEmpty) return '$field is required';
//     return null;
//   }
//
//   static String? pin(String? v) {
//     if (v == null || v.trim().isEmpty) return 'PIN code is required';
//     if (!RegExp(r'^\d{4,10}$').hasMatch(v.trim()))
//       return 'PIN must be 4–10 digits';
//     return null;
//   }
//
//   static String? bloodGroup(String? v) {
//     if (v == null || v.trim().isEmpty) return 'Blood group is required';
//     if (!RegExp(r'^(A|B|AB|O)[+-]$', caseSensitive: false).hasMatch(v.trim()))
//       return 'Enter a valid blood group (e.g. A+, O-)';
//     return null;
//   }
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// // Password strength helper
// // ─────────────────────────────────────────────────────────────────────────────
// enum _Strength { empty, weak, fair, good, strong }
//
// _Strength _passwordStrength(String v) {
//   if (v.isEmpty) return _Strength.empty;
//   int score = 0;
//   if (v.length >= 8) score++;
//   if (RegExp(r'[A-Z]').hasMatch(v)) score++;
//   if (RegExp(r'[a-z]').hasMatch(v)) score++;
//   if (RegExp(r'[0-9]').hasMatch(v)) score++;
//   if (RegExp(r'[!@#\$%^&*()_+\-=\[\]{};:"\\|,.<>\/?`~]').hasMatch(v)) score++;
//   if (score <= 1) return _Strength.weak;
//   if (score == 2) return _Strength.fair;
//   if (score == 3) return _Strength.good;
//   return _Strength.strong;
// }
//
// // ─────────────────────────────────────────────────────────────────────────────
// // Main widget
// // ─────────────────────────────────────────────────────────────────────────────
// class SignupPage extends StatefulWidget {
//   const SignupPage({super.key, required this.title});
//   final String title;
//
//   @override
//   State<SignupPage> createState() => _SignupPageState();
// }
//
// class _SignupPageState extends State<SignupPage>
//     with SingleTickerProviderStateMixin {
//   // ── Controllers ────────────────────────────────────────────────────────────
//   final _formKey = GlobalKey<FormState>();
//   final _nameCtrl          = TextEditingController();
//   final _emailCtrl         = TextEditingController();
//   final _dobCtrl           = TextEditingController();
//   final _phoneCtrl         = TextEditingController();
//   final _placeCtrl         = TextEditingController();
//   final _pinCtrl           = TextEditingController();
//   final _stateCtrl         = TextEditingController();
//   final _countryCtrl       = TextEditingController();
//   final _cityCtrl          = TextEditingController();
//   final _bloodGroupCtrl    = TextEditingController();
//   final _passwordCtrl      = TextEditingController();
//   final _confirmPassCtrl   = TextEditingController();
//
//   // ── State ──────────────────────────────────────────────────────────────────
//   String _gender = '';
//   File? _selectedImage;
//   bool _obscurePass        = true;
//   bool _obscureConfirmPass = true;
//   bool _isLoading          = false;
//   _Strength _strength      = _Strength.empty;
//
//   late AnimationController _animCtrl;
//   late Animation<double>   _fadeAnim;
//   late Animation<Offset>   _slideAnim;
//
//   // ── Design tokens ──────────────────────────────────────────────────────────
//   static const _lavender      = Color(0xFFE8E4FF);
//   static const _babyBlue      = Color(0xFFDFF3FF);
//   static const _mint          = Color(0xFFE2FFF4);
//   static const _powderPink    = Color(0xFFFFE8F4);
//   static const _coolGray      = Color(0xFFF6F8FB);
//   static const _accentViolet  = Color(0xFF7C6FF7);
//   static const _accentAqua    = Color(0xFF34C7B5);
//   static const _textDark      = Color(0xFF1A1A2E);
//   static const _textMuted     = Color(0xFF8A93A8);
//   static const _cardWhite     = Color(0xFFFDFDFF);
//   static const _errorRed      = Color(0xFFFF5C7A);
//   static const _successGreen  = Color(0xFF38C98E);
//
//   @override
//   void initState() {
//     super.initState();
//     _animCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
//     _fadeAnim  = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
//     _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
//         .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
//     _animCtrl.forward();
//
//     _passwordCtrl.addListener(() {
//       setState(() => _strength = _passwordStrength(_passwordCtrl.text));
//     });
//   }
//
//   @override
//   void dispose() {
//     _animCtrl.dispose();
//     for (final c in [_nameCtrl,_emailCtrl,_dobCtrl,_phoneCtrl,_placeCtrl,_pinCtrl,
//       _stateCtrl,_countryCtrl,_cityCtrl,_bloodGroupCtrl,_passwordCtrl,_confirmPassCtrl]) {
//       c.dispose();
//     }
//     super.dispose();
//   }
//
//   // ── Image picker ───────────────────────────────────────────────────────────
//   Future<void> _pickImage() async {
//     final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
//     if (picked != null) setState(() => _selectedImage = File(picked.path));
//     else Fluttertoast.showToast(msg: "No image selected");
//   }
//
//   // ── Submit ─────────────────────────────────────────────────────────────────
//   Future<void> _sendData() async {
//     if (!_formKey.currentState!.validate()) return;
//     if (_gender.isEmpty) { Fluttertoast.showToast(msg: "Please select a gender"); return; }
//     setState(() => _isLoading = true);
//
//     try {
//       final sh  = await SharedPreferences.getInstance();
//       final url = sh.getString('url');
//       if (url == null) { Fluttertoast.showToast(msg: "Server URL not found."); return; }
//
//       final uri     = Uri.parse('$url/usersignup/');
//       final request = http.MultipartRequest('POST', uri)
//         ..fields['name']             = _nameCtrl.text.trim()
//         ..fields['email']            = _emailCtrl.text.trim()
//         ..fields['phone']            = _phoneCtrl.text.trim()
//         ..fields['gender']           = _gender
//         ..fields['dob']              = _dobCtrl.text.trim()
//         ..fields['place']            = _placeCtrl.text.trim()
//         ..fields['pin']              = _pinCtrl.text.trim()
//         ..fields['state']            = _stateCtrl.text.trim()
//         ..fields['country']          = _countryCtrl.text.trim()
//         ..fields['city']             = _cityCtrl.text.trim()
//         ..fields['bloodgroup']       = _bloodGroupCtrl.text.trim()
//         ..fields['password']         = _passwordCtrl.text
//         ..fields['uconfirmpassword'] = _confirmPassCtrl.text;
//
//       if (_selectedImage != null) {
//         request.files.add(
//             await http.MultipartFile.fromPath('photo', _selectedImage!.path));
//       }
//
//       final response = await request.send();
//       final respStr  = await response.stream.bytesToString();
//       final data     = jsonDecode(respStr);
//
//       if (response.statusCode == 200 && data['status'] == 'ok') {
//         Fluttertoast.showToast(msg: "Account created! Welcome 🎉");
//         Navigator.pushReplacement(context,
//             MaterialPageRoute(builder: (_) => const MyLoginPage(title: '')));
//       } else {
//         Fluttertoast.showToast(msg: data['message'] ?? "Submission failed.");
//       }
//     } catch (e) {
//       Fluttertoast.showToast(msg: "Error: $e");
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }
//
//   // ── Build ──────────────────────────────────────────────────────────────────
//   @override
//   Widget build(BuildContext context) {
//     final size = MediaQuery.of(context).size;
//
//     return Scaffold(
//       body: Stack(
//         children: [
//           // ── Gradient background ──────────────────────────────────────
//           Container(
//             width: double.infinity, height: double.infinity,
//             decoration: const BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft, end: Alignment.bottomRight,
//                 stops: [0.0, 0.3, 0.65, 1.0],
//                 colors: [_lavender, _babyBlue, _mint, _coolGray],
//               ),
//             ),
//           ),
//
//           // ── Depth blobs ──────────────────────────────────────────────
//           _blob(top: -80,  left: -80,  size: 240,
//               color: const Color(0xFFBDB4FF).withOpacity(0.40)),
//           _blob(top: size.height * 0.20, right: -100, size: 220,
//               color: const Color(0xFFA5E9FF).withOpacity(0.35)),
//           _blob(top: size.height * 0.55, left: -60,  size: 190,
//               color: const Color(0xFFBBF7D0).withOpacity(0.30)),
//           _blob(bottom: -90, right: -60, size: 280,
//               color: _powderPink.withOpacity(0.45)),
//
//           // ── Scrollable content ───────────────────────────────────────
//           SafeArea(
//             child: FadeTransition(
//               opacity: _fadeAnim,
//               child: SlideTransition(
//                 position: _slideAnim,
//                 child: SingleChildScrollView(
//                   physics: const BouncingScrollPhysics(),
//                   padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
//                   child: Form(
//                     key: _formKey,
//                     autovalidateMode: AutovalidateMode.onUserInteraction,
//                     child: Column(
//                       children: [
//                         // ── Logo / Header ────────────────────────────
//                         _buildHeader(),
//                         const SizedBox(height: 28),
//
//                         // ── Glass card ───────────────────────────────
//                         _buildGlassCard(),
//
//                         const SizedBox(height: 24),
//
//                         // ── Footer ───────────────────────────────────
//                         _buildFooter(),
//                         const SizedBox(height: 32),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ── Floating blob ──────────────────────────────────────────────────────────
//   Widget _blob({
//     double? top, double? left, double? right, double? bottom,
//     required double size, required Color color,
//   }) {
//     return Positioned(
//       top: top, left: left, right: right, bottom: bottom,
//       child: ImageFiltered(
//         imageFilter: ui.ImageFilter.blur(sigmaX: 36, sigmaY: 36),
//         child: Container(
//           width: size, height: size,
//           decoration: BoxDecoration(shape: BoxShape.circle, color: color),
//         ),
//       ),
//     );
//   }
//
//   // ── Header ─────────────────────────────────────────────────────────────────
//   Widget _buildHeader() {
//     return Column(
//       children: [
//         // Logo orb
//         Container(
//           width: 72, height: 72,
//           decoration: BoxDecoration(
//             shape: BoxShape.circle,
//             gradient: const LinearGradient(
//               colors: [_accentViolet, _accentAqua],
//               begin: Alignment.topLeft, end: Alignment.bottomRight,
//             ),
//             boxShadow: [
//               BoxShadow(color: _accentViolet.withOpacity(0.30),
//                   blurRadius: 28, offset: const Offset(0, 10)),
//             ],
//           ),
//           child: const Icon(Icons.spa_rounded, color: Colors.white, size: 34),
//         ),
//         const SizedBox(height: 14),
//         const Text(
//           'Create Account ✨',
//           style: TextStyle(
//             fontSize: 26, fontWeight: FontWeight.w800,
//             color: _textDark, letterSpacing: -0.5,
//           ),
//         ),
//         const SizedBox(height: 6),
//         const Text(
//           'Join us and start your wellness journey',
//           style: TextStyle(fontSize: 13, color: _textMuted, letterSpacing: 0.1),
//         ),
//       ],
//     );
//   }
//
//   // ── Glass card ─────────────────────────────────────────────────────────────
//   Widget _buildGlassCard() {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(28),
//       child: BackdropFilter(
//         filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
//         child: Container(
//           decoration: BoxDecoration(
//             color: _cardWhite.withOpacity(0.74),
//             borderRadius: BorderRadius.circular(28),
//             border: Border.all(color: Colors.white.withOpacity(0.70), width: 1.5),
//             boxShadow: [
//               BoxShadow(color: _accentViolet.withOpacity(0.06),
//                   blurRadius: 50, offset: const Offset(0, 20)),
//             ],
//           ),
//           padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//
//               // ── Profile picture ──────────────────────────────────────
//               _buildAvatarPicker(),
//               const SizedBox(height: 24),
//
//               // ── Section: Personal ────────────────────────────────────
//               _sectionLabel('Personal Details'),
//               const SizedBox(height: 14),
//
//               _field(controller: _nameCtrl, label: 'Full Name',
//                   hint: 'Jane Doe', icon: Icons.person_outline_rounded,
//                   validator: _Validator.name),
//               const SizedBox(height: 14),
//
//               _field(controller: _emailCtrl, label: 'Email Address',
//                   hint: 'jane@email.com', icon: Icons.mail_outline_rounded,
//                   keyboard: TextInputType.emailAddress,
//                   validator: _Validator.email),
//               const SizedBox(height: 14),
//
//               _field(controller: _phoneCtrl, label: 'Phone Number',
//                   hint: '+91 9876543210', icon: Icons.phone_outlined,
//                   keyboard: TextInputType.phone,
//                   inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[+\d]'))],
//                   validator: _Validator.phone),
//               const SizedBox(height: 14),
//
//               // DOB
//               _field(
//                 controller: _dobCtrl, label: 'Date of Birth',
//                 hint: 'YYYY-MM-DD', icon: Icons.cake_outlined,
//                 readOnly: true,
//                 validator: _Validator.dob,
//                 onTap: () async {
//                   final d = await showDatePicker(
//                     context: context,
//                     firstDate: DateTime(1920),
//                     lastDate: DateTime.now(),
//                     builder: (ctx, child) => Theme(
//                       data: Theme.of(ctx).copyWith(
//                         colorScheme: const ColorScheme.light(
//                             primary: _accentViolet, onPrimary: Colors.white),
//                       ),
//                       child: child!,
//                     ),
//                   );
//                   if (d != null) {
//                     _dobCtrl.text =
//                     '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';
//                     _formKey.currentState?.validate();
//                   }
//                 },
//               ),
//               const SizedBox(height: 16),
//
//               // Gender selector
//               _buildGenderPicker(),
//               const SizedBox(height: 22),
//
//               // ── Section: Address ─────────────────────────────────────
//               _sectionLabel('Address'),
//               const SizedBox(height: 14),
//
//               _field(controller: _placeCtrl, label: 'Place / Street',
//                   hint: 'MG Road', icon: Icons.location_on_outlined,
//                   validator: (v) => _Validator.required(v, 'Place')),
//               const SizedBox(height: 14),
//
//               Row(children: [
//                 Expanded(child: _field(controller: _cityCtrl, label: 'City',
//                     hint: 'Kozhikode', icon: Icons.location_city_outlined,
//                     validator: (v) => _Validator.required(v, 'City'))),
//                 const SizedBox(width: 12),
//                 Expanded(child: _field(controller: _pinCtrl, label: 'PIN Code',
//                     hint: '673001', icon: Icons.pin_drop_outlined,
//                     keyboard: TextInputType.number,
//                     inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                     validator: _Validator.pin)),
//               ]),
//               const SizedBox(height: 14),
//
//               Row(children: [
//                 Expanded(child: _field(controller: _stateCtrl, label: 'State',
//                     hint: 'Kerala', icon: Icons.map_outlined,
//                     validator: (v) => _Validator.required(v, 'State'))),
//                 const SizedBox(width: 12),
//                 Expanded(child: _field(controller: _countryCtrl, label: 'Country',
//                     hint: 'India', icon: Icons.public_outlined,
//                     validator: (v) => _Validator.required(v, 'Country'))),
//               ]),
//               const SizedBox(height: 22),
//
//               // ── Section: Health ──────────────────────────────────────
//               _sectionLabel('Health Info'),
//               const SizedBox(height: 14),
//
//               _field(controller: _bloodGroupCtrl, label: 'Blood Group',
//                   hint: 'A+', icon: Icons.bloodtype_outlined,
//                   validator: _Validator.bloodGroup),
//               const SizedBox(height: 22),
//
//               // ── Section: Security ────────────────────────────────────
//               _sectionLabel('Security'),
//               const SizedBox(height: 4),
//               _passwordRules(),
//               const SizedBox(height: 14),
//
//               _passwordField(),
//               const SizedBox(height: 8),
//               _strengthBar(),
//               const SizedBox(height: 14),
//
//               _confirmPasswordField(),
//               const SizedBox(height: 28),
//
//               // ── Submit button ────────────────────────────────────────
//               _buildSubmitButton(),
//               const SizedBox(height: 22),
//
//               // ── OR divider ───────────────────────────────────────────
//               _buildDivider(),
//               const SizedBox(height: 18),
//
//               // ── Social buttons ───────────────────────────────────────
//               _buildSocialButtons(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // ── Avatar picker ──────────────────────────────────────────────────────────
//   Widget _buildAvatarPicker() {
//     return Center(
//       child: GestureDetector(
//         onTap: _pickImage,
//         child: Stack(
//           children: [
//             Container(
//               width: 90, height: 90,
//               decoration: BoxDecoration(
//                 shape: BoxShape.circle,
//                 gradient: LinearGradient(
//                   colors: [_accentViolet.withOpacity(0.15), _accentAqua.withOpacity(0.15)],
//                   begin: Alignment.topLeft, end: Alignment.bottomRight,
//                 ),
//                 border: Border.all(color: _accentViolet.withOpacity(0.30), width: 2),
//               ),
//               child: ClipOval(
//                 child: _selectedImage != null
//                     ? Image.file(_selectedImage!, fit: BoxFit.cover)
//                     : const Icon(Icons.person_rounded, size: 48, color: _textMuted),
//               ),
//             ),
//             Positioned(
//               bottom: 0, right: 0,
//               child: Container(
//                 width: 28, height: 28,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: const LinearGradient(
//                       colors: [_accentViolet, _accentAqua]),
//                   boxShadow: [BoxShadow(
//                       color: _accentViolet.withOpacity(0.4), blurRadius: 8)],
//                 ),
//                 child: const Icon(Icons.camera_alt_rounded,
//                     size: 16, color: Colors.white),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ── Section label ──────────────────────────────────────────────────────────
//   Widget _sectionLabel(String label) {
//     return Row(
//       children: [
//         Container(
//           width: 4, height: 18,
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//                 colors: [_accentViolet, _accentAqua], begin: Alignment.topCenter, end: Alignment.bottomCenter),
//             borderRadius: BorderRadius.circular(4),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Text(label,
//             style: const TextStyle(
//                 fontSize: 13, fontWeight: FontWeight.w700,
//                 color: _textDark, letterSpacing: 0.3)),
//       ],
//     );
//   }
//
//   // ── Gender picker ──────────────────────────────────────────────────────────
//   Widget _buildGenderPicker() {
//     const options = ['Male', 'Female', 'Other'];
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text('Gender',
//             style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
//                 color: _textDark, letterSpacing: 0.2)),
//         const SizedBox(height: 10),
//         Row(
//           children: options.map((g) {
//             final selected = _gender == g;
//             return Expanded(
//               child: Padding(
//                 padding: EdgeInsets.only(right: g != options.last ? 10 : 0),
//                 child: GestureDetector(
//                   onTap: () => setState(() => _gender = g),
//                   child: AnimatedContainer(
//                     duration: const Duration(milliseconds: 200),
//                     curve: Curves.easeOut,
//                     height: 44,
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(12),
//                       color: selected ? _accentViolet : const Color(0xFFF1F3F9),
//                       boxShadow: selected
//                           ? [BoxShadow(color: _accentViolet.withOpacity(0.30),
//                           blurRadius: 12, offset: const Offset(0, 4))]
//                           : [],
//                     ),
//                     alignment: Alignment.center,
//                     child: Text(g,
//                         style: TextStyle(
//                             fontSize: 13, fontWeight: FontWeight.w600,
//                             color: selected ? Colors.white : _textMuted)),
//                   ),
//                 ),
//               ),
//             );
//           }).toList(),
//         ),
//       ],
//     );
//   }
//
//   // ── Password rules hint ────────────────────────────────────────────────────
//   Widget _passwordRules() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: _accentViolet.withOpacity(0.06),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: _accentViolet.withOpacity(0.14), width: 1),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text('Password must include:',
//               style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
//                   color: _textDark)),
//           const SizedBox(height: 6),
//           ...[
//             '8–32 characters',
//             'At least 1 uppercase letter (A–Z)',
//             'At least 1 lowercase letter (a–z)',
//             'At least 1 number (0–9)',
//             'At least 1 special character (!@#\$%^&*...)',
//           ].map((rule) => Padding(
//             padding: const EdgeInsets.only(top: 3),
//             child: Row(children: [
//               const Icon(Icons.check_circle_outline_rounded,
//                   size: 12, color: _accentViolet),
//               const SizedBox(width: 6),
//               Text(rule, style: const TextStyle(fontSize: 11, color: _textMuted)),
//             ]),
//           )),
//         ],
//       ),
//     );
//   }
//
//   // ── Password field ─────────────────────────────────────────────────────────
//   Widget _passwordField() {
//     return _field(
//       controller: _passwordCtrl,
//       label: 'Password',
//       hint: '••••••••',
//       icon: Icons.lock_outline_rounded,
//       isPassword: true,
//       obscure: _obscurePass,
//       onToggleObscure: () => setState(() => _obscurePass = !_obscurePass),
//       validator: _Validator.password,
//     );
//   }
//
//   // ── Strength bar ───────────────────────────────────────────────────────────
//   Widget _strengthBar() {
//     if (_strength == _Strength.empty) return const SizedBox.shrink();
//
//     final labels = {
//       _Strength.weak:   ('Weak',   _errorRed,          1),
//       _Strength.fair:   ('Fair',   Colors.orange,       2),
//       _Strength.good:   ('Good',   Colors.amber.shade600, 3),
//       _Strength.strong: ('Strong', _successGreen,       4),
//     };
//     final (label, color, bars) = labels[_strength]!;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(children: List.generate(4, (i) => Expanded(
//           child: Padding(
//             padding: EdgeInsets.only(right: i < 3 ? 4 : 0),
//             child: AnimatedContainer(
//               duration: const Duration(milliseconds: 280),
//               height: 4,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(4),
//                 color: i < bars ? color : const Color(0xFFE8EDF5),
//               ),
//             ),
//           ),
//         ))),
//         const SizedBox(height: 4),
//         Text(label,
//             style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
//       ],
//     );
//   }
//
//   // ── Confirm password field ─────────────────────────────────────────────────
//   Widget _confirmPasswordField() {
//     return _field(
//       controller: _confirmPassCtrl,
//       label: 'Confirm Password',
//       hint: '••••••••',
//       icon: Icons.lock_person_outlined,
//       isPassword: true,
//       obscure: _obscureConfirmPass,
//       onToggleObscure: () =>
//           setState(() => _obscureConfirmPass = !_obscureConfirmPass),
//       validator: (v) => _Validator.confirmPassword(v, _passwordCtrl.text),
//     );
//   }
//
//   // ── Generic text field ─────────────────────────────────────────────────────
//   Widget _field({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     bool isPassword    = false,
//     bool? obscure,
//     VoidCallback? onToggleObscure,
//     TextInputType keyboard = TextInputType.text,
//     List<TextInputFormatter>? inputFormatters,
//     String? Function(String?)? validator,
//     bool readOnly      = false,
//     VoidCallback? onTap,
//   }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: isPassword ? (obscure ?? true) : false,
//       keyboardType: keyboard,
//       inputFormatters: inputFormatters,
//       readOnly: readOnly,
//       onTap: onTap,
//       validator: validator,
//       style: const TextStyle(fontSize: 14, color: _textDark, fontWeight: FontWeight.w500),
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         labelStyle: const TextStyle(fontSize: 13, color: _textMuted, fontWeight: FontWeight.w500),
//         hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBCC4D4)),
//         prefixIcon: Icon(icon, color: _accentViolet, size: 20),
//         suffixIcon: isPassword
//             ? IconButton(
//           icon: Icon(
//             obscure! ? Icons.visibility_off_outlined : Icons.visibility_outlined,
//             color: _textMuted, size: 20,
//           ),
//           onPressed: onToggleObscure,
//         ) : null,
//         filled: true,
//         fillColor: const Color(0xFFF4F6FC),
//         contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(color: Color(0xFFE4E8F2), width: 1),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(color: Color(0xFFE4E8F2), width: 1),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(color: _accentViolet, width: 1.6),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(color: _errorRed, width: 1.2),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(14),
//           borderSide: const BorderSide(color: _errorRed, width: 1.6),
//         ),
//         errorStyle: const TextStyle(color: _errorRed, fontSize: 11),
//         floatingLabelStyle: const TextStyle(
//             color: _accentViolet, fontWeight: FontWeight.w600, fontSize: 12),
//       ),
//     );
//   }
//
//   // ── Submit button ──────────────────────────────────────────────────────────
//   Widget _buildSubmitButton() {
//     return SizedBox(
//       width: double.infinity, height: 54,
//       child: DecoratedBox(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(16),
//           gradient: const LinearGradient(
//             colors: [_accentViolet, _accentAqua],
//             begin: Alignment.centerLeft, end: Alignment.centerRight,
//           ),
//           boxShadow: [
//             BoxShadow(color: _accentViolet.withOpacity(0.35),
//                 blurRadius: 22, offset: const Offset(0, 8)),
//           ],
//         ),
//         child: ElevatedButton(
//           onPressed: _isLoading ? null : _sendData,
//           style: ElevatedButton.styleFrom(
//             backgroundColor: Colors.transparent,
//             shadowColor: Colors.transparent,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           ),
//           child: _isLoading
//               ? const SizedBox(width: 22, height: 22,
//               child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
//               : const Text('Create Account',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
//                   color: Colors.white, letterSpacing: 0.4)),
//         ),
//       ),
//     );
//   }
//
//   // ── OR divider ─────────────────────────────────────────────────────────────
//   Widget _buildDivider() {
//     return Row(children: [
//       const Expanded(child: Divider(color: Color(0xFFDDE2EE), thickness: 1)),
//       Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 12),
//         child: Text('OR',
//             style: TextStyle(
//                 fontSize: 12, fontWeight: FontWeight.w600,
//                 color: _textMuted.withOpacity(0.8))),
//       ),
//       const Expanded(child: Divider(color: Color(0xFFDDE2EE), thickness: 1)),
//     ]);
//   }
//
//   // ── Social buttons ─────────────────────────────────────────────────────────
//   Widget _buildSocialButtons() {
//     return Row(children: [
//       Expanded(child: _socialBtn(
//         label: 'Google',
//         icon: Icons.g_mobiledata_rounded,
//         onTap: () => Fluttertoast.showToast(msg: "Google signup coming soon"),
//       )),
//       const SizedBox(width: 12),
//       Expanded(child: _socialBtn(
//         label: 'Apple',
//         icon: Icons.apple_rounded,
//         onTap: () => Fluttertoast.showToast(msg: "Apple signup coming soon"),
//       )),
//     ]);
//   }
//
//   Widget _socialBtn({required String label, required IconData icon, required VoidCallback onTap}) {
//     return OutlinedButton.icon(
//       onPressed: onTap,
//       icon: Icon(icon, size: 22, color: _textDark),
//       label: Text(label,
//           style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: _textDark)),
//       style: OutlinedButton.styleFrom(
//         padding: const EdgeInsets.symmetric(vertical: 13),
//         side: const BorderSide(color: Color(0xFFDDE2EE), width: 1.2),
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
//         backgroundColor: Colors.white.withOpacity(0.55),
//       ),
//     );
//   }
//
//   // ── Footer ─────────────────────────────────────────────────────────────────
//   Widget _buildFooter() {
//     return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
//       const Text('Already have an account?',
//           style: TextStyle(color: _textMuted, fontSize: 13)),
//       TextButton(
//         onPressed: () => Navigator.pushReplacement(context,
//             MaterialPageRoute(builder: (_) => const MyLoginPage(title: ''))),
//         style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 6)),
//         child: const Text('Login',
//             style: TextStyle(color: _accentViolet,
//                 fontWeight: FontWeight.w700, fontSize: 13)),
//       ),
//     ]);
//   }
// }// import 'dart:convert';
// // import 'dart:io';
// // import 'package:fluttertoast/fluttertoast.dart';
// // import 'package:http/http.dart' as http;
// // import 'package:flutter/material.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// //
// // import 'login.dart';
// //
// // void main() {
// //   runApp(const MyApp());
// // }
// //
// // class MyApp extends StatelessWidget {
// //   const MyApp({super.key});
// //
// //   // This widget is the root of your application.
// //   @override
// //   Widget build(BuildContext context) {
// //     return MaterialApp(
// //       title: 'Flutter Demo',
// //       theme: ThemeData(
// //         // This is the theme of your application.
// //         //
// //         // TRY THIS: Try running your application with "flutter run". You'll see
// //         // the application has a purple toolbar. Then, without quitting the app,
// //         // try changing the seedColor in the colorScheme below to Colors.green
// //         // and then invoke "hot reload" (save your changes or press the "hot
// //         // reload" button in a Flutter-supported IDE, or press "r" if you used
// //         // the command line to start the app).
// //         //
// //         // Notice that the counter didn't reset back to zero; the application
// //         // state is not lost during the reload. To reset the state, use hot
// //         // restart instead.
// //         //
// //         // This works for code too, not just values: Most code changes can be
// //         // tested with just a hot reload.
// //         colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
// //         useMaterial3: true,
// //       ),
// //       home: const SignupPage(title: 'Flutter Demo Home Page'),
// //     );
// //   }
// // }
// //
// // class SignupPage extends StatefulWidget {
// //   const SignupPage({super.key, required this.title});
// //
// //   // This widget is the home page of your application. It is stateful, meaning
// //   // that it has a State object (defined below) that contains fields that affect
// //   // how it looks.
// //
// //   // This class is the configuration for the state. It holds the values (in this
// //   // case the title) provided by the parent (in this case the App widget) and
// //   // used by the build method of the State. Fields in a Widget subclass are
// //   // always marked "final".
// //
// //   final String title;
// //
// //   @override
// //   State<SignupPage> createState() => _SignupPageState();
// // }
// //
// // class _SignupPageState extends State<SignupPage> {
// //
// //   TextEditingController namecontroller = new TextEditingController();
// //   TextEditingController emailcontroller = new TextEditingController();
// //   TextEditingController dobcontroller = new TextEditingController();
// //   TextEditingController phonecontroller = new TextEditingController();
// //   TextEditingController placecontroller = new TextEditingController();
// //   TextEditingController pincontroller = new TextEditingController();
// //   TextEditingController statecontroller = new TextEditingController();
// //   TextEditingController countrycontroller = new TextEditingController();
// //   TextEditingController citycontroller = new TextEditingController();
// //   TextEditingController bloodgroupcontroller = new TextEditingController();
// //   TextEditingController photocontroller = new TextEditingController();
// //   TextEditingController passwordcontroller = new TextEditingController();
// //   TextEditingController confirmpasswordcontroller = new TextEditingController();
// //
// //
// //
// //   String gender='';
// //
// //   File? _selectedImage;
// //   Future<void> _chooseImage() async {
// //     final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
// //     if (pickedFile != null) {
// //       setState(() {
// //         _selectedImage = File(pickedFile.path);
// //       });
// //     }
// //     else {
// //       Fluttertoast.showToast(msg: "No image selected");
// //     }
// //   }
// //
// //   Future<void> _sendData() async {
// //
// //     String uname = namecontroller.text;
// //     String uemail = emailcontroller.text;
// //     String udob = dobcontroller.text;
// //     String uphone = phonecontroller.text;
// //     String uplace = placecontroller.text;
// //     String upin = pincontroller.text;
// //     String ustate = statecontroller.text;
// //     String ucountry = countrycontroller.text;
// //     String ucity = citycontroller.text;
// //     String ubloodgroup = bloodgroupcontroller.text;
// //     String uphoto = photocontroller.text;
// //     String upassword = passwordcontroller.text;
// //     String uconfirmpassword = confirmpasswordcontroller.text;
// //
// //     SharedPreferences sh = await SharedPreferences.getInstance();
// //     String? url = sh.getString('url');
// //
// //     if (url == null) {
// //       Fluttertoast.showToast(msg: "Server URL not found.");
// //       return;
// //     }
// //
// //     final uri = Uri.parse('$url/usersignup/');
// //     var request = http.MultipartRequest('POST', uri);
// //     request.fields['name'] = uname;
// //     request.fields['email'] = uemail;
// //     request.fields['phone'] = uphone;
// //     request.fields['gender'] = gender;
// //     request.fields['dob'] = udob;
// //     request.fields['place'] = uplace;
// //     request.fields['pin'] = upin;
// //     request.fields['state'] = ustate;
// //     request.fields['country'] = ucountry;
// //     request.fields['city'] = ucity;
// //     request.fields['bloodgroup'] = ubloodgroup;
// //     request.fields['photo'] = uphoto;
// //     request.fields['password'] = upassword;
// //     request.fields['uconfirmpassword'] = uconfirmpassword;
// //
// //     if (_selectedImage != null) {
// //       request.files.add(await http.MultipartFile.fromPath('photo', _selectedImage!.path));
// //     }
// //
// //     try {
// //       var response = await request.send();
// //       var respStr = await response.stream.bytesToString();
// //       var data = jsonDecode(respStr);
// //
// //       if (response.statusCode == 200 && data['status'] == 'ok') {
// //         Fluttertoast.showToast(msg: "Submitted successfully.");
// //         Navigator.push(context, MaterialPageRoute(builder: (context)=>MyLoginPage(title: '',)));
// //       } else {
// //         Fluttertoast.showToast(msg: "Submission failed.");
// //       }
// //     } catch (e) {
// //       Fluttertoast.showToast(msg: "Error: $e");
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     // This method is rerun every time setState is called, for instance as done
// //     // by the _incrementCounter method above.
// //     //
// //     // The Flutter framework has been optimized to make rerunning build methods
// //     // fast, so that you can just rebuild anything that needs updating rather
// //     // than having to individually change instances of widgets.
// //     return Scaffold(
// //       appBar: AppBar(
// //         // TRY THIS: Try changing the color here to a specific color (to
// //         // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
// //         // change color while the other colors stay the same.
// //         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
// //         // Here we take the value from the SignupPage object that was created by
// //         // the App.build method, and use it to set our appbar title.
// //         title: Text(widget.title),
// //       ),
// //       body: Center(
// //         // Center is a layout widget. It takes a single child and positions it
// //         // in the middle of the parent.
// //         child: SingleChildScrollView(
// //           child: Column(
// //
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: <Widget>[
// //               _selectedImage != null
// //                   ? Image.file(_selectedImage!, height: 150)
// //                   : const Text("No Image Selected"),
// //               const SizedBox(height: 10),
// //               ElevatedButton(
// //                 onPressed: _chooseImage,
// //                 child: const Text("Choose Image"),
// //               ),
// //               TextFormField(controller: namecontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your name" ),),
// //               SizedBox(height: 15,),
// //               RadioListTile(value: "Male", groupValue: gender, onChanged: (value) { setState(() {gender="Male";}); },title: Text("Male"),),
// //               RadioListTile(value: "Female", groupValue: gender, onChanged: (value) { setState(() {gender="Female";}); },title: Text("Female"),),
// //               RadioListTile(value: "Other", groupValue: gender, onChanged: (value) { setState(() {gender="Other";}); },title: Text("Other"),),
// //
// //               SizedBox(height: 15,),
// //               TextFormField(controller: emailcontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your email" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(
// //                 onTap: () async {
// //                   DateTime? d= await showDatePicker(context: context, firstDate: DateTime(1920), lastDate: DateTime.now());
// //                   String fd = '${d!.year}-${d.month}-${d.day}';
// //                   setState(() {
// //                     dobcontroller.text=fd;
// //                   });
// //                 },
// //                 controller: dobcontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your dob" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(controller: phonecontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your phone number" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(controller: placecontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your place" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(controller: pincontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your pin code" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(controller: statecontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your state" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(controller: countrycontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your country" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(controller: citycontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your city" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(controller: bloodgroupcontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your bloodgroup" ),),
// //               // SizedBox(height: 15,),
// //               // TextFormField(controller: photocontroller,
// //               //   decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //               //       labelText:"Upload your photo" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(controller: passwordcontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Enter your password" ),),
// //               SizedBox(height: 15,),
// //               TextFormField(controller: confirmpasswordcontroller,
// //                 decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
// //                     labelText:"Confirm your password" ),),
// //               SizedBox(height: 15,),
// //               ElevatedButton(onPressed: (){
// //                 _sendData();
// //               }, child: Text('Submit'))
// //
// //             ],
// //           ),
// //         ),
// //       ),
// //       // This trailing comma makes auto-formatting nicer for build methods.
// //     );
// //   }
// // }

import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../login.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Validation rules
// ─────────────────────────────────────────────────────────────────────────────
class _Validator {
  static String? name(String? v) {
    if (v == null || v.trim().isEmpty) return 'Full name is required';
    if (v.trim().length < 3) return 'Name must be at least 3 characters';
    if (!RegExp(r"^[a-zA-Z\s'-]+$").hasMatch(v.trim()))
      return 'Name may only contain letters, spaces, hyphens, apostrophes';
    return null;
  }

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    if (!RegExp(r'^[\w.+-]+@[\w-]+\.[a-zA-Z]{2,}$').hasMatch(v.trim()))
      return 'Enter a valid email address';
    return null;
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Phone number is required';
    if (!RegExp(r'^\+?[0-9]{7,15}$').hasMatch(v.trim()))
      return 'Enter a valid phone number (7–15 digits)';
    return null;
  }

  static String? dob(String? v) {
    if (v == null || v.trim().isEmpty) return 'Date of birth is required';
    return null;
  }

  static String? pin(String? v) {
    if (v == null || v.trim().isEmpty) return 'PIN code is required';
    if (!RegExp(r'^\d{4,10}$').hasMatch(v.trim())) return 'PIN must be 4–10 digits';
    return null;
  }

  static String? required(String? v, String field) {
    if (v == null || v.trim().isEmpty) return '$field is required';
    return null;
  }

  static String? password(String? v) {
    if (v == null || v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    if (v.length > 32) return 'Password must be at most 32 characters';
    if (!RegExp(r'[A-Z]').hasMatch(v)) return 'Add at least 1 uppercase letter';
    if (!RegExp(r'[a-z]').hasMatch(v)) return 'Add at least 1 lowercase letter';
    if (!RegExp(r'[0-9]').hasMatch(v)) return 'Add at least 1 number';
    if (!RegExp(r'[!@#\$%^&*()_+\-=\[\]{};:"\\|,.<>\/?`~]').hasMatch(v))
      return 'Add at least 1 special character';
    return null;
  }

  static String? confirmPassword(String? v, String original) {
    if (v == null || v.isEmpty) return 'Please confirm your password';
    if (v != original) return 'Passwords do not match';
    return null;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Password strength helper
// ─────────────────────────────────────────────────────────────────────────────
enum _Strength { empty, weak, fair, good, strong }

_Strength _passwordStrength(String v) {
  if (v.isEmpty) return _Strength.empty;
  int score = 0;
  if (v.length >= 8) score++;
  if (RegExp(r'[A-Z]').hasMatch(v)) score++;
  if (RegExp(r'[a-z]').hasMatch(v)) score++;
  if (RegExp(r'[0-9]').hasMatch(v)) score++;
  if (RegExp(r'[!@#\$%^&*()_+\-=\[\]{};:"\\|,.<>\/?`~]').hasMatch(v)) score++;
  if (score <= 1) return _Strength.weak;
  if (score == 2) return _Strength.fair;
  if (score == 3) return _Strength.good;
  return _Strength.strong;
}

// ─────────────────────────────────────────────────────────────────────────────
// Main widget
// ─────────────────────────────────────────────────────────────────────────────
class usersignup extends StatefulWidget {
  const usersignup({super.key, required this.title});
  final String title;

  @override
  State<usersignup> createState() => _usersignupState();
}

class _usersignupState extends State<usersignup>
    with SingleTickerProviderStateMixin {
  // ── Controllers ─────────────────────────────────────────────────────────────
  final _formKey             = GlobalKey<FormState>();
  final _nameCtrl            = TextEditingController();
  final _emailCtrl           = TextEditingController();
  final _dobCtrl             = TextEditingController();
  final _phoneCtrl           = TextEditingController();
  final _pinCtrl             = TextEditingController();
  final _qualificationCtrl   = TextEditingController();
  final _postCtrl            = TextEditingController();
  final _passwordCtrl        = TextEditingController();
  final _confirmPassCtrl     = TextEditingController();
  final _placeCtrl           = TextEditingController();
  final _stateCtrl           = TextEditingController();
  final _countryCtrl           = TextEditingController();
  final _cityCtrl           = TextEditingController();
  final _bloodgroupCtrl           = TextEditingController();

  // ── State ────────────────────────────────────────────────────────────────────
  String    _gender          = '';
  File?     _selectedImage;
  bool      _obscurePass     = true;
  bool      _obscureConfirm  = true;
  bool      _isLoading       = false;
  _Strength _strength        = _Strength.empty;

  late AnimationController _animCtrl;
  late Animation<double>   _fadeAnim;
  late Animation<Offset>   _slideAnim;

  // ── Design tokens ────────────────────────────────────────────────────────────
  // Palette shifted to teal-green + sapphire to feel distinctly "medical/doctor"
  // while keeping the same glassmorphism language as SignupPage.
  static const _gradientA      = Color(0xFFDFF8F5); // pale mint
  static const _gradientB      = Color(0xFFE0EDFF); // pale sapphire
  static const _gradientC      = Color(0xFFEBE4FF); // pale violet
  static const _gradientD      = Color(0xFFF6F8FB); // cool gray
  static const _accentTeal     = Color(0xFF0EA8A0); // primary accent
  static const _accentBlue     = Color(0xFF3B7FFF); // secondary accent
  static const _textDark       = Color(0xFF0F2027);
  static const _textMuted      = Color(0xFF7A90A8);
  static const _cardWhite      = Color(0xFFFDFEFF);
  static const _errorRed       = Color(0xFFFF5C7A);
  static const _successGreen   = Color(0xFF2DC98A);
  static const _fieldFill      = Color(0xFFF2F6FC);
  static const _fieldBorder    = Color(0xFFE0E8F4);

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();
    _passwordCtrl.addListener(
            () => setState(() => _strength = _passwordStrength(_passwordCtrl.text)));
  }

  @override
  void dispose() {
    _animCtrl.dispose();
    for (final c in [
      _nameCtrl, _emailCtrl, _dobCtrl, _phoneCtrl, _pinCtrl,
      _qualificationCtrl, _postCtrl, _passwordCtrl, _confirmPassCtrl,_placeCtrl
    ]) c.dispose();
    super.dispose();
  }

  // ── Image picker ─────────────────────────────────────────────────────────────
  Future<void> _pickImage() async {
    final picked = await ImagePicker()
        .pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null)
      setState(() => _selectedImage = File(picked.path));
    else
      Fluttertoast.showToast(msg: 'No image selected');
  }

  // ── Submit ────────────────────────────────────────────────────────────────────
  Future<void> _sendData() async {
    if (!_formKey.currentState!.validate()) return;
    if (_gender.isEmpty) {
      Fluttertoast.showToast(msg: 'Please select a gender');
      return;
    }
    setState(() => _isLoading = true);

    try {
      final sh  = await SharedPreferences.getInstance();
      final url = sh.getString('url');
      if (url == null) {
        Fluttertoast.showToast(msg: 'Server URL not found.');
        return;
      }

      final uri     = Uri.parse('$url/usersignup/');
      final request = http.MultipartRequest('POST', uri)
        ..fields['name']             = _nameCtrl.text.trim()
        ..fields['email']            = _emailCtrl.text.trim()
        ..fields['phone']            = _phoneCtrl.text.trim()
        ..fields['gender']           = _gender
        ..fields['dob']              = _dobCtrl.text.trim()
        ..fields['qualification']    = _qualificationCtrl.text.trim()
        ..fields['pin']              = _pinCtrl.text.trim()
        ..fields['post']             = _postCtrl.text.trim()
        ..fields['password']         = _passwordCtrl.text
        ..fields['uconfirmpassword'] = _confirmPassCtrl.text
        ..fields['place'] = _placeCtrl.text.trim()
        ..fields['state'] = _stateCtrl.text.trim()
        ..fields['country'] = _countryCtrl.text.trim()
        ..fields['bloodgroup'] = _bloodgroupCtrl.text.trim()
        ..fields['city'] = _cityCtrl.text.trim();

      if (_selectedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath('photo', _selectedImage!.path),
        );
      }

      final response = await request.send();
      final respStr  = await response.stream.bytesToString();
      final data     = jsonDecode(respStr);

      if (response.statusCode == 200 && data['status'] == 'ok') {
        Fluttertoast.showToast(msg: 'Registration submitted! Await admin approval');
        Navigator.pushReplacement(context,
            MaterialPageRoute(builder: (_) => MyLoginPage(title: '')));
      } else {
        Fluttertoast.showToast(msg: data['message'] ?? 'Submission failed.');
      }
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // ── Gradient background ──────────────────────────────────────
          Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [0.0, 0.30, 0.65, 1.0],
                colors: [_gradientA, _gradientB, _gradientC, _gradientD],
              ),
            ),
          ),

          // ── Depth blobs ──────────────────────────────────────────────
          _blob(top: -80,  left: -80,  size: 250,
              color: const Color(0xFF9FF5EE).withOpacity(0.42)),
          _blob(top: size.height * 0.18, right: -100, size: 220,
              color: const Color(0xFFA5C8FF).withOpacity(0.36)),
          _blob(top: size.height * 0.54, left: -60, size: 200,
              color: const Color(0xFFB9EFEA).withOpacity(0.30)),
          _blob(bottom: -90, right: -60, size: 280,
              color: const Color(0xFFD0DCFF).withOpacity(0.45)),

          // ── Scrollable form ──────────────────────────────────────────
          SafeArea(
            child: FadeTransition(
              opacity: _fadeAnim,
              child: SlideTransition(
                position: _slideAnim,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      children: [
                        _buildHeader(),
                        const SizedBox(height: 28),
                        _buildGlassCard(),
                        const SizedBox(height: 24),
                        _buildFooter(),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Floating blur blob ────────────────────────────────────────────────────────
  Widget _blob({
    double? top, double? left, double? right, double? bottom,
    required double size, required Color color,
  }) {
    return Positioned(
      top: top, left: left, right: right, bottom: bottom,
      child: ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          width: size, height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────────
  Widget _buildHeader() {
    return Column(
      children: [
        Container(
          width: 72, height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const LinearGradient(
              colors: [_accentTeal, _accentBlue],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: _accentTeal.withOpacity(0.32),
                blurRadius: 28,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Icon(Icons.local_hospital_rounded,
              color: Colors.white, size: 34),
        ),
        const SizedBox(height: 14),
        const Text(
          'User Registration 🩺',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.w800,
            color: _textDark,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Submit your details for admin verification',
          style: TextStyle(
              fontSize: 13, color: _textMuted, letterSpacing: 0.1),
        ),
      ],
    );
  }

  // ── Glass card ────────────────────────────────────────────────────────────────
  Widget _buildGlassCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: _cardWhite.withOpacity(0.74),
            borderRadius: BorderRadius.circular(28),
            border:
            Border.all(color: Colors.white.withOpacity(0.70), width: 1.5),
            boxShadow: [
              BoxShadow(
                color: _accentTeal.withOpacity(0.07),
                blurRadius: 50,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(22, 28, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Profile picture ────────────────────────────────────────
              _buildAvatarPicker(),
              const SizedBox(height: 26),

              // ── Section: Personal ──────────────────────────────────────
              _sectionLabel('Personal Details', Icons.person_outline_rounded),
              const SizedBox(height: 14),

              _field(
                controller: _nameCtrl,
                label: 'Full Name',
                hint: 'Full name',
                icon: Icons.person_outline_rounded,
                validator: _Validator.name,
              ),
              const SizedBox(height: 14),

              _field(
                controller: _emailCtrl,
                label: 'Email Address',
                hint: 'user@gmail.com',
                icon: Icons.mail_outline_rounded,
                keyboard: TextInputType.emailAddress,
                validator: _Validator.email,
              ),
              const SizedBox(height: 14),

              _field(
                controller: _phoneCtrl,
                label: 'Phone Number',
                hint: '+91 9876543210',
                icon: Icons.phone_outlined,
                keyboard: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[+\d]'))
                ],
                validator: _Validator.phone,
              ),
              const SizedBox(height: 14),
          _field(
              controller: _placeCtrl,
              label: 'Place',
              hint: 'Place',
              icon: Icons.place,
              validator: (v) => _Validator.required(v, 'Place'),
            ),

              // DOB with date picker
              _field(
                controller: _dobCtrl,
                label: 'Date of Birth',
                hint: 'YYYY-MM-DD',
                icon: Icons.cake_outlined,
                readOnly: true,
                validator: _Validator.dob,
                onTap: () async {
                  final d = await showDatePicker(
                    context: context,
                    firstDate: DateTime(1920),
                    lastDate: DateTime.now(),
                    builder: (ctx, child) => Theme(
                      data: Theme.of(ctx).copyWith(
                        colorScheme: const ColorScheme.light(
                          primary: _accentTeal,
                          onPrimary: Colors.white,
                        ),
                      ),
                      child: child!,
                    ),
                  );
                  if (d != null) {
                    _dobCtrl.text =
                    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                    _formKey.currentState?.validate();
                  }
                },
              ),
              const SizedBox(height: 16),

              // Gender selector
              _buildGenderPicker(),
              const SizedBox(height: 24),

              // ── Section: Professional ──────────────────────────────────
              // _sectionLabel('Professional Info', Icons.medical_information_outlined),
              // const SizedBox(height: 14),
              //
              // _field(
              //   controller: _qualificationCtrl,
              //   label: 'Qualification',
              //   hint: 'MBBS, MD – Psychiatry',
              //   icon: Icons.school_outlined,
              //   validator: (v) => _Validator.required(v, 'Qualification'),
              // ),
              // const SizedBox(height: 14),
              //
              // _field(
              //   controller: _placeCtrl,
              //   label: 'Place',
              //   hint: 'Place',
              //   icon: Icons.place,+6
              //   validator: (v) => _Validator.required(v, 'Place'),
              // ),
              // const SizedBox(height: 14),
              //
              // _field(
              //   controller: _postCtrl,
              //   label: 'Current Post / Designation',
              //   hint: 'Senior Consultant',
              //   icon: Icons.work_outline_rounded,
              //   validator: (v) => _Validator.required(v, 'Post'),
              // ),
              // const SizedBox(height: 14),
              //
              // _field(
              //   controller: _pinCtrl,
              //   label: 'Clinic / Hospital PIN Code',
              //   hint: '673001',
              //   icon: Icons.location_on_outlined,
              //   keyboard: TextInputType.number,
              //   inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              //   validator: _Validator.pin,
              // ),
              // const SizedBox(height: 24),
              //
              // ── Section: Security ──────────────────────────────────────
              _sectionLabel('Security', Icons.shield_outlined),
              const SizedBox(height: 8),
              _passwordRulesCard(),
              const SizedBox(height: 14),

              _field(
                controller: _passwordCtrl,
                label: 'Password',
                hint: '••••••••',
                icon: Icons.lock_outline_rounded,
                isPassword: true,
                obscure: _obscurePass,
                onToggleObscure: () =>
                    setState(() => _obscurePass = !_obscurePass),
                validator: _Validator.password,
              ),
              const SizedBox(height: 8),
              _strengthBar(),
              const SizedBox(height: 14),

              _field(
                controller: _confirmPassCtrl,
                label: 'Confirm Password',
                hint: '••••••••',
                icon: Icons.lock_person_outlined,
                isPassword: true,
                obscure: _obscureConfirm,
                onToggleObscure: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                validator: (v) =>
                    _Validator.confirmPassword(v, _passwordCtrl.text),
              ),
              const SizedBox(height: 30),

              // ── Verification notice ────────────────────────────────────
              _verificationBanner(),
              const SizedBox(height: 22),

              // ── Submit ─────────────────────────────────────────────────
              _buildSubmitButton(),
            ],
          ),
        ),
      ),
    );
  }

  // ── Avatar picker ─────────────────────────────────────────────────────────────
  Widget _buildAvatarPicker() {
    return Center(
      child: GestureDetector(
        onTap: _pickImage,
        child: Stack(
          children: [
            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    _accentTeal.withOpacity(0.14),
                    _accentBlue.withOpacity(0.14),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                    color: _accentTeal.withOpacity(0.35), width: 2),
              ),
              child: ClipOval(
                child: _selectedImage != null
                    ? Image.file(_selectedImage!, fit: BoxFit.cover)
                    : const Icon(Icons.person_rounded,
                    size: 48, color: _textMuted),
              ),
            ),
            Positioned(
              bottom: 0, right: 0,
              child: Container(
                width: 28, height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                      colors: [_accentTeal, _accentBlue]),
                  boxShadow: [
                    BoxShadow(
                        color: _accentTeal.withOpacity(0.40),
                        blurRadius: 8),
                  ],
                ),
                child: const Icon(Icons.camera_alt_rounded,
                    size: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section label ─────────────────────────────────────────────────────────────
  Widget _sectionLabel(String label, IconData icon) {
    return Row(
      children: [
        Container(
          width: 4, height: 18,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [_accentTeal, _accentBlue],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Icon(icon, size: 16, color: _accentTeal),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: _textDark,
                letterSpacing: 0.3)),
      ],
    );
  }

  // ── Gender picker ─────────────────────────────────────────────────────────────
  Widget _buildGenderPicker() {
    const options = ['Male', 'Female', 'Other'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Gender',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: _textDark,
                letterSpacing: 0.2)),
        const SizedBox(height: 10),
        Row(
          children: options.map((g) {
            final selected = _gender == g;
            return Expanded(
              child: Padding(
                padding:
                EdgeInsets.only(right: g != options.last ? 10 : 0),
                child: GestureDetector(
                  onTap: () => setState(() => _gender = g),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: selected
                          ? _accentTeal
                          : const Color(0xFFF1F5F9),
                      boxShadow: selected
                          ? [
                        BoxShadow(
                            color: _accentTeal.withOpacity(0.32),
                            blurRadius: 12,
                            offset: const Offset(0, 4))
                      ]
                          : [],
                    ),
                    alignment: Alignment.center,
                    child: Text(g,
                        style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color:
                            selected ? Colors.white : _textMuted)),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // ── Password rules card ───────────────────────────────────────────────────────
  Widget _passwordRulesCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _accentTeal.withOpacity(0.06),
        borderRadius: BorderRadius.circular(12),
        border:
        Border.all(color: _accentTeal.withOpacity(0.16), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Password must include:',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: _textDark)),
          const SizedBox(height: 6),
          ...[
            '8–32 characters',
            'At least 1 uppercase letter (A–Z)',
            'At least 1 lowercase letter (a–z)',
            'At least 1 number (0–9)',
            r'At least 1 special character (!@#$%^&*...)',
          ].map((rule) => Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Row(children: [
              const Icon(Icons.check_circle_outline_rounded,
                  size: 12, color: _accentTeal),
              const SizedBox(width: 6),
              Text(rule,
                  style: const TextStyle(
                      fontSize: 11, color: _textMuted)),
            ]),
          )),
        ],
      ),
    );
  }

  // ── Strength bar ──────────────────────────────────────────────────────────────
  Widget _strengthBar() {
    if (_strength == _Strength.empty) return const SizedBox.shrink();
    final labels = {
      _Strength.weak:   ('Weak',   _errorRed,              1),
      _Strength.fair:   ('Fair',   Colors.orange,           2),
      _Strength.good:   ('Good',   Colors.amber.shade600,   3),
      _Strength.strong: ('Strong', _successGreen,           4),
    };
    final (label, color, bars) = labels[_strength]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(
            4,
                (i) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 3 ? 4 : 0),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  height: 4,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(4),
                    color: i < bars
                        ? color
                        : const Color(0xFFE4EAF4),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  // ── Verification notice banner ────────────────────────────────────────────────
  Widget _verificationBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: _accentBlue.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _accentBlue.withOpacity(0.18), width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.verified_user_outlined,
              color: _accentBlue, size: 20),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Your registration will be reviewed by an admin before your account is activated. You will be notified once approved.',
              style: TextStyle(
                  fontSize: 12,
                  color: _textMuted,
                  height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  // ── Generic text field ────────────────────────────────────────────────────────
  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isPassword = false,
    bool? obscure,
    VoidCallback? onToggleObscure,
    TextInputType keyboard = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword ? (obscure ?? true) : false,
      keyboardType: keyboard,
      inputFormatters: inputFormatters,
      readOnly: readOnly,
      onTap: onTap,
      validator: validator,
      style: const TextStyle(
          fontSize: 14,
          color: _textDark,
          fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        labelStyle: const TextStyle(
            fontSize: 13,
            color: _textMuted,
            fontWeight: FontWeight.w500),
        hintStyle: const TextStyle(
            fontSize: 13, color: Color(0xFFBCC8DA)),
        prefixIcon: Icon(icon, color: _accentTeal, size: 20),
        suffixIcon: isPassword
            ? IconButton(
          icon: Icon(
            obscure!
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: _textMuted,
            size: 20,
          ),
          onPressed: onToggleObscure,
        )
            : null,
        filled: true,
        fillColor: _fieldFill,
        contentPadding:
        const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
          const BorderSide(color: _fieldBorder, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
          const BorderSide(color: _fieldBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
          const BorderSide(color: _accentTeal, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
          const BorderSide(color: _errorRed, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide:
          const BorderSide(color: _errorRed, width: 1.6),
        ),
        errorStyle:
        const TextStyle(color: _errorRed, fontSize: 11),
        floatingLabelStyle: const TextStyle(
            color: _accentTeal,
            fontWeight: FontWeight.w600,
            fontSize: 12),
      ),
    );
  }

  // ── Submit button ─────────────────────────────────────────────────────────────
  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            colors: [_accentTeal, _accentBlue],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(
              color: _accentTeal.withOpacity(0.38),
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
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                color: Colors.white, strokeWidth: 2.5),
          )
              : const Text(
            'Submit for Verification',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: 0.4),
          ),
        ),
      ),
    );
  }

  // ── Footer ────────────────────────────────────────────────────────────────────
  Widget _buildFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Text('Already have an account?',
            style: TextStyle(color: _textMuted, fontSize: 13)),
        TextButton(
          onPressed: () => Navigator.pushReplacement(context,
              MaterialPageRoute(
                  builder: (_) => MyLoginPage(title: ''))),
          style: TextButton.styleFrom(
              padding:
              const EdgeInsets.symmetric(horizontal: 6)),
          child: const Text(
            'Login',
            style: TextStyle(
                color: _accentTeal,
                fontWeight: FontWeight.w700,
                fontSize: 13),
          ),
        ),
      ],
    );
  }
}