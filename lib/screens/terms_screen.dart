import 'package:flutter/material.dart';

class TermsAndConditionsScreen extends StatelessWidget {
  const TermsAndConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1F22),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text("Terms & Conditions"),
        leading: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Welcome to VibeLy", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _buildSection("1. Acceptance of Terms", "By accessing or using this application, you agree to be bound by these terms."),
            _buildSection("2. User Conduct", "You agree not to post any illegal, harmful, or abusive content."),
            _buildSection("3. Privacy Policy", "Your privacy is important. We collect minimal data for functionality."),
            _buildSection("4. Intellectual Property", "All content is the exclusive property of SocialApp."),
            const SizedBox(height: 40),
            Center(child: Text("Last Updated: March 2024", style: TextStyle(color: Colors.grey[600], fontSize: 12))),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF5865F2), fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(color: Colors.white70, fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }
}