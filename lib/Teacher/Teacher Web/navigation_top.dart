import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';

class ResponsiveLayout extends StatefulWidget {
  final String lang;
  // This is where we pass the actual page content (e.g., TeacherHomeWeb)
  final Widget Function(int index) bodyBuilder;

  const ResponsiveLayout({
    super.key, 
    required this.lang, 
    required this.bodyBuilder
  });

  @override
  State<ResponsiveLayout> createState() => _ResponsiveLayoutState();
}

class _ResponsiveLayoutState extends State<ResponsiveLayout> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    bool isSI = widget.lang == "Sinhala";
    // We treat it as "Web Mode" if it's the web platform OR a wide tablet/desktop screen
    bool isWeb = kIsWeb || MediaQuery.of(context).size.width > 900;

    return Scaffold(
      // --- WEB NAVIGATION (TOP) ---
      appBar: isWeb
          ? PreferredSize(
              preferredSize: const Size.fromHeight(70),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    title: Row(
                      children: [
                        const Icon(Icons.school, color: Colors.indigo, size: 30),
                        const SizedBox(width: 10),
                        Text(
                          isSI ? "ගුරු පුවරුව" : "Teacher Portal",
                          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                        ),
                        const Spacer(),
                        _webNavItem(0, isSI ? "මුල් පිටුව" : "Home"),
                        _webNavItem(1, isSI ? "උඩුගත කරන්න" : "Upload"),
                        _webNavItem(2, isSI ? "ගිණුම" : "Profile"),
                      ],
                    ),
                  ),
                ),
              ),
            )
          : AppBar(
              title: Text(isSI ? "ගුරු පුවරුව" : "Teacher Portal"),
              backgroundColor: Colors.indigo,
              foregroundColor: Colors.white,
            ),

      // --- DYNAMIC BODY ---
      // This injects the page content based on which tab is selected
      body: widget.bodyBuilder(_currentIndex),

      // --- ANDROID NAVIGATION (BOTTOM) ---
      bottomNavigationBar: !isWeb
          ? BottomNavigationBar(
              currentIndex: _currentIndex,
              selectedItemColor: Colors.indigo,
              onTap: (index) => setState(() => _currentIndex = index),
              items: [
                BottomNavigationBarItem(icon: const Icon(Icons.home), label: isSI ? "මුල් පිටුව" : "Home"),
                BottomNavigationBarItem(icon: const Icon(Icons.add_box), label: isSI ? "එක් කරන්න" : "Add"),
                BottomNavigationBarItem(icon: const Icon(Icons.person), label: isSI ? "ගිණුම" : "Profile"),
              ],
            )
          : null,
    );
  }

  Widget _webNavItem(int index, String label) {
    bool isSelected = _currentIndex == index;
    return TextButton(
      onPressed: () => setState(() => _currentIndex = index),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.indigo : Colors.grey.shade700,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}