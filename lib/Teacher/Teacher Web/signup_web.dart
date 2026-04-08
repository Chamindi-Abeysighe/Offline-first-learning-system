import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Teacher/Teacher%20Web/teacher_dashboard_web.dart';
import 'package:google_fonts/google_fonts.dart';


class RegisterWebPage extends StatefulWidget {
  final VoidCallback? showLoginPage;

  const RegisterWebPage({super.key,  this.showLoginPage});

  @override
  State<RegisterWebPage> createState() => _RegisterWebPageState();
}

class _RegisterWebPageState extends State<RegisterWebPage> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _schoolController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _schoolController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // --- Auth Logic (Kept your robust logic) ---
  Future<void> signUp() async {
    if (_passwordController.text.trim() != _confirmPasswordController.text.trim()) {
      showError("Passwords do not match!");
      return;
    }

    setState(() => _isLoading = true);

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await FirebaseFirestore.instance.collection("Teachers").add({
        'first name': _firstNameController.text.trim(),
        'last name': _lastNameController.text.trim(),
        'school': _schoolController.text.trim(),
        'email': _emailController.text.trim(),
        'role': 'teacher',
      });

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => TeacherPortalRootWeb(initialIndex: 0, teacherId: '',)),
      );
    } on FirebaseAuthException catch (e) {
      showError(e.message ?? 'Registration failed');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating));
  }

  // --- Web Optimized Text Field ---
  Widget _buildWebTextField(TextEditingController controller, String label, {bool obscure = false, IconData? icon}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.blueGrey)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          decoration: InputDecoration(
            prefixIcon: icon != null ? Icon(icon, size: 20) : null,
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: const BorderSide(color:Color(0xFF1A237E), width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    
    return Scaffold(
      // Web Background Gradient
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF0F2F5), Color(0xFFE2E8F0)],
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: 800, // Fixed width for web readability
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 30, offset: const Offset(0, 10))
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- LEFT SIDE: Visual/Info (Hidden on small screens) ---
                  if (MediaQuery.of(context).size.width > 900)
                    Expanded(
                      child: Container(
                        height: 700,
                        decoration: const BoxDecoration(
                          color: Color(0xFF1A237E),
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
                          
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(40.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.school, color: Colors.white, size: 60),
                              const SizedBox(height: 20),
                              Text(
                                 "Welcome to the\nTeacher Portal",
                                style: GoogleFonts.poppins(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                "Join the community of educators shaping the future generation.",
                                style: const TextStyle(color: Colors.white70, fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // --- RIGHT SIDE: The Form ---
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Register",
                            style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 25),
                          
                          // Grid-like layout for First and Last Name
                          Row(
                            children: [
                              Expanded(child: _buildWebTextField(_firstNameController, 'First Name')),
                              const SizedBox(width: 15),
                              Expanded(child: _buildWebTextField(_lastNameController,  'Last Name')),
                            ],
                          ),
                          const SizedBox(height: 20),
                          
                          _buildWebTextField(_schoolController,'School Name', icon: Icons.business),
                          const SizedBox(height: 20),
                          _buildWebTextField(_emailController, 'Email', icon: Icons.email_outlined),
                          const SizedBox(height: 20),
                          
                          Row(
                            children: [
                              Expanded(child: _buildWebTextField(_passwordController, 'Password', obscure: true, icon: Icons.lock_outline)),
                              const SizedBox(width: 15),
                              Expanded(child: _buildWebTextField(_confirmPasswordController, 'Confirm', obscure: true)),
                            ],
                          ),
                          
                          const SizedBox(height: 35),

                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: _isLoading ? null : signUp,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1A237E),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                elevation: 0,
                              ),
                              child: _isLoading 
                                ? const CircularProgressIndicator(color: Colors.white)
                                : Text("Create Account", style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          Center(
                            child: TextButton(
                              onPressed: widget.showLoginPage ?? () => Navigator.pop(context),
                              child: Text( "Already have an account? Log in"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}