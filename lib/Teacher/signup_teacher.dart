import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/Teacher/teacher_Dashboard.dart';
import 'package:google_fonts/google_fonts.dart';


class RegisterPage extends StatefulWidget {
  final VoidCallback? showLoginPage;
  const RegisterPage({super.key, this.showLoginPage, VoidCallback? onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _schoolController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  final Color primaryNavy = const Color(0xFF1A237E);
  bool isLoading = false; // Added for better UX during Firebase calls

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

  Future<void> signUp() async {
    if (!passwordConfirmed()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passwords do not match')),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      await addUserDetails(
        userCredential.user!.uid,
        _firstNameController.text.trim(),
        _lastNameController.text.trim(),
        _schoolController.text.trim(),
        _emailController.text.trim(),
      );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const TeacherPortalRoot(initialIndex: 0, teacherId: '',)),
      );
    } on FirebaseAuthException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message ?? 'Registration failed')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('An unexpected error occurred')),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> addUserDetails(String uid, String firstName, String lastName, String school, String email) async {
    await FirebaseFirestore.instance.collection("Teachers").doc(uid).set({
      'first name': firstName,
      'last name': lastName,
      'school': school,
      'email': email,
      'role': 'teacher',
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  bool passwordConfirmed() {
    return _passwordController.text.trim() == _confirmPasswordController.text.trim();
  }

  @override
  Widget build(BuildContext context) {
    final bool isWeb = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      body: Row(
        children: [
      
          if (isWeb)
            Expanded(
              flex: 1,
              child: Container(
                color: primaryNavy,
                padding: const EdgeInsets.all(60),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.school_rounded, size: 80, color: Colors.white),
                    const SizedBox(height: 40),
                    Text(
                      "Elevate Your\nTeaching Experience",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      "Join thousands of educators managing their courses, tracking student progress, and sharing resources seamlessly.",
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 18,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          Expanded(
            flex: 1,
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 550),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isWeb) ...[
                        Center(child: Icon(Icons.person_add_rounded, size: 60, color: primaryNavy)),
                        const SizedBox(height: 20),
                      ],
                      Text(
                        "Create Account",
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: primaryNavy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Please fill in the details to set up your teacher profile.",
                        style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 35),

                      Row(
                        children: [
                          Expanded(child: _buildTextField(_firstNameController, 'First Name', Icons.person_outline)),
                          const SizedBox(width: 15),
                          Expanded(child: _buildTextField(_lastNameController, 'Last Name', Icons.person_outline)),
                        ],
                      ),
                      const SizedBox(height: 15),
                      _buildTextField(_schoolController, 'School Name', Icons.account_balance_outlined),
                      const SizedBox(height: 15),
                      _buildTextField(_emailController, 'Email Address', Icons.alternate_email_rounded),
                      const SizedBox(height: 15),
                      _buildTextField(_passwordController, 'Password', Icons.lock_outline_rounded, obscureText: true),
                      const SizedBox(height: 15),
                      _buildTextField(_confirmPasswordController, 'Confirm Password', Icons.lock_reset_rounded, obscureText: true),
                      
                      const SizedBox(height: 35),

                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : signUp,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryNavy,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 0,
                          ),
                          child: isLoading
                              ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                              : const Text(
                                  "CREATE ACCOUNT",
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.1),
                                ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // LOGIN REDIRECT
                      Center(
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text("Already have a teacher account?", style: TextStyle(color: Colors.grey.shade600)),
                            TextButton(
                              onPressed: widget.showLoginPage ?? () => Navigator.of(context).pop(),
                              child: Text(
                                "Sign In Instead",
                                style: TextStyle(color: primaryNavy, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscureText = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF475569))),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            style: const TextStyle(fontSize: 15),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: primaryNavy.withOpacity(0.6), size: 18),
              hintText: "Enter $label",
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ],
    );
  }
}