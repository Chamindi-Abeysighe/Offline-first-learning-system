import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Teacher/Teacher%20Web/signup_web.dart';
import 'package:flutter_application_1/Teacher/Teacher%20Web/teacher_dashboard_web.dart';
import 'package:google_fonts/google_fonts.dart';

class TeacherLoginWebPage extends StatefulWidget {
  final VoidCallback? showRegisterPage;
  const TeacherLoginWebPage({super.key, this.showRegisterPage});

  @override
  State<TeacherLoginWebPage> createState() => _TeacherLoginWebPageState();
}

class _TeacherLoginWebPageState extends State<TeacherLoginWebPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final Color primaryNavy = const Color(0xFF1A237E);
  final Color accentIndigo = const Color(0xFF3F51B5);
  bool isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> signIn() async {
    // Basic Validation
    if (_emailController.text.trim().isEmpty || _passwordController.text.trim().isEmpty) {
      showMessage("Please enter both email and password");
      return;
    }

    setState(() => isLoading = true);

    try {
      // Firebase Authentication
      UserCredential userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Get the UID to pass to the Dashboard
      String uid = userCredential.user!.uid;

      if (!mounted) return;

      // --- NAVIGATION TO DASHBOARD ---
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => TeacherPortalRootWeb(
            initialIndex: 0, 
            teacherId: uid, 
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? "Login failed. Please check your credentials.");
    } catch (e) {
      showMessage("Something went wrong. Please try again later.");
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      behavior: SnackBarBehavior.floating,
      width: 400,
      backgroundColor: primaryNavy,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final bool isWeb = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Row(
        children: [
          // Left Side Branding (Web Only)
          if (isWeb)
            Expanded(
              flex: 1,
              child: Container(
                color: primaryNavy,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.auto_stories_rounded, size: 100, color: Colors.white),
                    const SizedBox(height: 20),
                    Text(
                      "EDU COME",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Management Portal for Educators",
                      style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

          // Right Side Login Form
          Expanded(
            flex: 1,
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 450),
                padding: const EdgeInsets.all(40),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Sign In",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 32, fontWeight: FontWeight.w900, color: primaryNavy),
                    ),
                    const SizedBox(height: 30),

                    _buildTextField(
                      controller: _emailController,
                      hint: "Email Address",
                      icon: Icons.alternate_email_rounded,
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      controller: _passwordController,
                      hint: "Password",
                      icon: Icons.lock_outline_rounded,
                      isPassword: true,
                    ),
                    
                    const SizedBox(height: 30),

                    // --- LOGIN BUTTON ---
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : signIn,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryNavy,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("SIGN IN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),

                    const SizedBox(height: 20),
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Need an account?"),
                          TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const RegisterWebPage()),
                            ),
                            child: Text("Register Now", style: TextStyle(color: accentIndigo, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(hint, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            controller: controller,
            obscureText: isPassword,
            decoration: InputDecoration(
              icon: Icon(icon, color: primaryNavy, size: 20),
              hintText: "Enter $hint",
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }
}