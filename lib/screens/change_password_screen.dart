import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();

  bool isLoading = false;

  Future<void> changePassword() async {
    final current = currentController.text.trim();
    final newPass = newController.text.trim();
    final confirm = confirmController.text.trim();

    if (current.isEmpty || newPass.isEmpty || confirm.isEmpty) {
      showMessage("Please fill all fields");
      return;
    }

    if (newPass != confirm) {
      showMessage("New passwords do not match");
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      showMessage("No logged in user");
      return;
    }

    setState(() => isLoading = true);

    try {
      // Re-authenticate user
      final cred = EmailAuthProvider.credential(
        email: user.email!,
        password: current,
      );
      await user.reauthenticateWithCredential(cred);

      // Update password
      await user.updatePassword(newPass);
      showMessage("Password updated successfully");
      Navigator.pop(context); // go back after success
    } on FirebaseAuthException catch (e) {
      showMessage(e.message ?? "Failed to update password");
    } catch (e) {
      showMessage(e.toString());
    } finally {
      setState(() => isLoading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    currentController.dispose();
    newController.dispose();
    confirmController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Change Password")),
      body: Center(
        child: Container(
          width: 350,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.6),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentController,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: "Current Password",
                  filled: true,
                  fillColor: Colors.white24,
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: newController,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: "New Password",
                  filled: true,
                  fillColor: Colors.white24,
                ),
              ),
              const SizedBox(height: 15),
              TextField(
                controller: confirmController,
                obscureText: true,
                decoration: const InputDecoration(
                  hintText: "Confirm New Password",
                  filled: true,
                  fillColor: Colors.white24,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isLoading ? null : changePassword,
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Change Password"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}