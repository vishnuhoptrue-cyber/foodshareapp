// import 'package:flutter/material.dart';
// import 'package:foodforshareapp/pages/forgotpassword_page.dart';
// import 'package:foodforshareapp/pages/registeration_page.dart';

// import 'home_page.dart';
// import 'welcome_page.dart' show AppColors;

// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});

//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }

// class _LoginPageState extends State<LoginPage> {
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();
//   bool _obscure = true;

//   static const _textDark = Color(0xFF1B2B22);
//   static const _textGrey = Color(0xFF6B7A72);
//   static const _border = Color(0xFFDDE5E0);

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }

//   void _signIn() {
//     if (!_formKey.currentState!.validate()) return;
//     // TODO: call your auth logic here, then navigate to the home screen.
//     Navigator.of(context).pushAndRemoveUntil(
//       MaterialPageRoute(builder: (_) => const HomePage()),
//           (route) => false,
//     );
//   }

//   InputDecoration _decoration(String hint, {Widget? suffix}) {
//     OutlineInputBorder border(Color c) => OutlineInputBorder(
//       borderRadius: BorderRadius.circular(16),
//       borderSide: BorderSide(color: c),
//     );
//     return InputDecoration(
//       hintText: hint,
//       hintStyle: const TextStyle(color: Color(0xFF9AA6A0), fontSize: 15),
//       filled: true,
//       fillColor: Colors.white,
//       suffixIcon: suffix,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
//       enabledBorder: border(_border),
//       focusedBorder: border(AppColors.green),
//       errorBorder: border(Colors.redAccent),
//       focusedErrorBorder: border(Colors.redAccent),
//     );
//   }

//   Widget _label(String text) => Padding(
//     padding: const EdgeInsets.only(bottom: 8),
//     child: Text(
//       text,
//       style: const TextStyle(
//         fontSize: 15,
//         fontWeight: FontWeight.w600,
//         color: _textDark,
//       ),
//     ),
//   );

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Welcome back',
//                   style: TextStyle(
//                     fontSize: 30,
//                     fontWeight: FontWeight.w800,
//                     color: _textDark,
//                   ),
//                 ),
//                 const SizedBox(height: 6),
//                 const Text(
//                   'Sign in to find or share surplus food.',
//                   style: TextStyle(fontSize: 15, color: _textGrey),
//                 ),
//                 const SizedBox(height: 16),

//                 // Community chip
//                 Container(
//                   padding:
//                   const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFE3F3E9),
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: const Text(
//                     'FOODSHARE COMMUNITY',
//                     style: TextStyle(
//                       fontSize: 12.5,
//                       fontWeight: FontWeight.w600,
//                       color: Color(0xFF0F6B3A),
//                       letterSpacing: 0.3,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 24),

//                 // Email
//                 _label('Email address'),
//                 TextFormField(
//                   controller: _emailController,
//                   keyboardType: TextInputType.emailAddress,
//                   textInputAction: TextInputAction.next,
//                   autofillHints: const [AutofillHints.email],
//                   decoration: _decoration('you@example.com'),
//                   validator: (v) {
//                     final value = v?.trim() ?? '';
//                     if (value.isEmpty) return 'Please enter your email';
//                     if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
//                         .hasMatch(value)) {
//                       return 'Enter a valid email address';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 20),

//                 // Password
//                 _label('Password'),
//                 TextFormField(
//                   controller: _passwordController,
//                   obscureText: _obscure,
//                   textInputAction: TextInputAction.done,
//                   autofillHints: const [AutofillHints.password],
//                   onFieldSubmitted: (_) => _signIn(),
//                   decoration: _decoration(
//                     'Enter your password',
//                     suffix: IconButton(
//                       icon: Icon(
//                         _obscure
//                             ? Icons.visibility_off_outlined
//                             : Icons.visibility_outlined,
//                         color: _textGrey,
//                         size: 20,
//                       ),
//                       onPressed: () => setState(() => _obscure = !_obscure),
//                     ),
//                   ),
//                   validator: (v) => (v == null || v.isEmpty)
//                       ? 'Please enter your password'
//                       : null,
//                 ),
//                 const SizedBox(height: 14),

//                 // Forgot password
//                 GestureDetector(
//                   onTap: () {
//                     Navigator.of(context).push(
//                       MaterialPageRoute(
//                         builder: (_) => const ForgotPasswordPage(),
//                       ),
//                     );
//                   },
//                   child: const Text(
//                     'Forgot password?',
//                     style: TextStyle(
//                       fontSize: 13,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.green,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 18),

//                 // Sign in button
//                 FilledButton(
//                   onPressed: _signIn,
//                   style: FilledButton.styleFrom(
//                     backgroundColor: AppColors.green,
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 28, vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     textStyle: const TextStyle(
//                         fontSize: 16, fontWeight: FontWeight.w700),
//                   ),
//                   child: const Text('Sign in'),
//                 ),
//                 const SizedBox(height: 20),

//                 // Create account
//                 Center(
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       const Text(
//                         'New to FoodShare? ',
//                         style: TextStyle(fontSize: 14.5, color: _textGrey),
//                       ),
//                       GestureDetector(
//                         onTap: () {
//                           Navigator.of(context).push(
//                             MaterialPageRoute(
//                               builder: (_) => const RegisterPage(),
//                             ),
//                           );
//                         },
//                         child: const Text(
//                           'Create account',
//                           style: TextStyle(
//                             fontSize: 14.5,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.green,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 16),

//                 const Text(
//                   'By continuing, you agree to our Terms and Privacy Policy.',
//                   style: TextStyle(fontSize: 11.5, color: _textGrey),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:foodforshareapp/pages/forgotpassword_page.dart';
import 'package:foodforshareapp/pages/registeration_page.dart';

import 'admin_home_page.dart';
import 'home_page.dart';
import 'welcome_page.dart' show AppColors;

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscure = true;

  static const _textDark = Color(0xFF1B2B22);
  static const _textGrey = Color(0xFF6B7A72);
  static const _border = Color(0xFFDDE5E0);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _signIn() {
    // Admin module: checked first, because "admin" is not a valid email.
    if (_emailController.text.trim() == 'admin' &&
        _passwordController.text == 'admin@123') {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AdminHomePage()),
        (route) => false,
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;
    // TODO: call your auth logic here, then navigate to the home screen.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePage()),
          (route) => false,
    );
  }

  InputDecoration _decoration(String hint, {Widget? suffix}) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9AA6A0), fontSize: 15),
      filled: true,
      fillColor: Colors.white,
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      enabledBorder: border(_border),
      focusedBorder: border(AppColors.green),
      errorBorder: border(Colors.redAccent),
      focusedErrorBorder: border(Colors.redAccent),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: _textDark,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: _textDark,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sign in to find or share surplus food.',
                  style: TextStyle(fontSize: 15, color: _textGrey),
                ),
                const SizedBox(height: 16),

                // Community chip
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F3E9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'FOODSHARE COMMUNITY',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF0F6B3A),
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Email
                _label('Email address'),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: _decoration('you@example.com'),
                  validator: (v) {
                    final value = v?.trim() ?? '';
                    if (value.isEmpty) return 'Please enter your email';
                    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                        .hasMatch(value)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Password
                _label('Password'),
                TextFormField(
                  controller: _passwordController,
                  obscureText: _obscure,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onFieldSubmitted: (_) => _signIn(),
                  decoration: _decoration(
                    'Enter your password',
                    suffix: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: _textGrey,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  validator: (v) => (v == null || v.isEmpty)
                      ? 'Please enter your password'
                      : null,
                ),
                const SizedBox(height: 14),

                // Forgot password
                GestureDetector(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ForgotPasswordPage(),
                      ),
                    );
                  },
                  child: const Text(
                    'Forgot password?',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // Sign in button
                FilledButton(
                  onPressed: _signIn,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 28, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  child: const Text('Sign in'),
                ),
                const SizedBox(height: 20),

                // Create account
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'New to FoodShare? ',
                        style: TextStyle(fontSize: 14.5, color: _textGrey),
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const RegisterPage(),
                            ),
                          );
                        },
                        child: const Text(
                          'Create account',
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.green,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                const Text(
                  'By continuing, you agree to our Terms and Privacy Policy.',
                  style: TextStyle(fontSize: 11.5, color: _textGrey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}