import 'dart:async';
import 'package:flutter/material.dart';
import 'data_manager.dart';
import 'screens_dashboard.dart'; 

// --- LOGO WIDGET ---
class NDKCLogo extends StatelessWidget {
  final double size;
  final Color? colorOverride;
  const NDKCLogo({super.key, this.size = 80, this.colorOverride});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Icon(Icons.school, size: size, color: colorOverride ?? const Color(0xFF05A814)); 
      },
    );
  }
}

// 1. SPLASH SCREEN
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    DataManager().initData().then((_) {
      Timer(const Duration(seconds: 3), () {
        if (mounted) {
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ConsentScreen()));
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF05A814), 
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NDKCLogo(size: 120, colorOverride: Colors.white),
            SizedBox(height: 24),
            Text(
              "NOTRE DAME OF\nKIDAPAWAN COLLEGE",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 1.2),
            ),
            SizedBox(height: 80),
            CircularProgressIndicator(color: Color(0xFFE6D700)),
          ],
        ),
      ),
    );
  }
}

// 2. CONSENT SCREEN
class ConsentScreen extends StatelessWidget {
  const ConsentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32.0, vertical: 48.0),
          child: Column(
            children: [
              const Spacer(),
              const NDKCLogo(size: 100),
              const SizedBox(height: 32),
              const Text("Hello, Marist!", style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF05A814), letterSpacing: -0.5)),
              const SizedBox(height: 16),
              const Text("Welcome to your new digital marketplace.\nExperience fast, cashless ordering.", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, height: 1.5, color: Colors.black54)),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.orange.shade200)),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 24, color: Colors.orange),
                    const SizedBox(width: 12),
                    const Expanded(child: Text("Prototype Version: Transactions are simulated.", style: TextStyle(fontSize: 14, color: Colors.orange, height: 1.2), softWrap: true, maxLines: 2, overflow: TextOverflow.ellipsis)),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(width: double.infinity, height: 55, child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF05A814), foregroundColor: Colors.white, elevation: 4, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
                onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen())),
                child: const Text("GET STARTED", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
              )),
            ],
          ),
        ),
      ),
    );
  }
}

// 3. LOGIN SCREEN (UPDATED TEXT)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _nameController = TextEditingController();
  final _pinController = TextEditingController();
  String _selectedRole = "Student"; 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF05A814), // Green Background for top
      body: Column(
        children: [
          // TOP HEADER AREA
          SizedBox(
            height: MediaQuery.of(context).size.height * 0.35,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const NDKCLogo(size: 90, colorOverride: Colors.white),
                  const SizedBox(height: 16),
                  
                  // --- UPDATED TEXT HERE ---
                  const Text(
                    "Hello, Marist!", 
                    style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)
                  ),
                  Text(
                    "Sign in to your account", 
                    style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 16)
                  ),
                  // -------------------------
                  
                ],
              ),
            ),
          ),
          
          // BOTTOM WHITE CARD AREA
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("Who are you?", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildRoleCard("Student", Icons.school),
                        const SizedBox(width: 12),
                        _buildRoleCard("Teacher", Icons.supervisor_account),
                        const SizedBox(width: 12),
                        _buildRoleCard("Store", Icons.store),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _buildTextField(controller: _nameController, label: "Full Name", icon: Icons.person_outline),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      height: _selectedRole == "Student" ? 0 : 80,
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.only(top: 16),
                          child: _buildTextField(controller: _pinController, label: "Enter PIN (1234)", icon: Icons.lock_outline, isPassword: true, isNumber: true),
                        ),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity, 
                      height: 60, 
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF05A814), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), elevation: 5, shadowColor: const Color(0xFF05A814).withOpacity(0.4)),
                        onPressed: _handleLogin, 
                        child: const Text("SIGN IN", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      )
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

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, bool isPassword = false, bool isNumber = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF05A814)),
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF05A814), width: 2)),
      ),
    );
  }

  Widget _buildRoleCard(String role, IconData icon) {
    final isSelected = _selectedRole == role;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedRole = role;
            _pinController.clear();
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF05A814) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isSelected ? Colors.transparent : Colors.grey.shade200),
            boxShadow: isSelected ? [BoxShadow(color: const Color(0xFF05A814).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))] : [],
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? Colors.white : Colors.grey, size: 28),
              const SizedBox(height: 8),
              Text(role, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  void _handleLogin() {
    final name = _nameController.text.trim();
    if (name.isEmpty) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter your name"))); return; }
    if (_selectedRole != "Student" && _pinController.text != "1234") { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Wrong PIN! Try 1234"))); return; }
    DataManager().login(name);
    Widget dest;
    if (_selectedRole == "Student") dest = const StudentDashboard();
    else if (_selectedRole == "Teacher") dest = const TeacherDashboard();
    else dest = const StoreDashboard();
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => dest), (route) => false);
  }
}