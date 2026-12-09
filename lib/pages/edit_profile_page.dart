import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import 'app_ui.dart';

class EditProfilePage extends StatefulWidget {
  final int userId;
  final String firstName;
  final String lastName;
  final String email;

  const EditProfilePage({
    super.key,
    required this.userId,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstCtrl;
  late final TextEditingController _lastCtrl;
  late final TextEditingController _emailCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _firstCtrl = TextEditingController(text: widget.firstName);
    _lastCtrl = TextEditingController(text: widget.lastName);
    _emailCtrl = TextEditingController(text: widget.email);
  }

  @override
  void dispose() {
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final result = await DBHelper.instance.updateUser(
      id: widget.userId,
      firstName: _firstCtrl.text,
      lastName: _lastCtrl.text,
      email: _emailCtrl.text,
    );
    if (!mounted) return;

    if (result == -1) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Email is already registered')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated')),
    );
    Navigator.pop(context, true); // true = reload the profile
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      appBar: appTopBar(context, 'Edit Profile'),
      bottomNavigationBar: MainBottomNav(userId: widget.userId, currentIndex: 3),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              const Center(
                child: CircleAvatar(
                  radius: 27,
                  backgroundColor: Color(0xFF6BCF4A),
                  child: Icon(Icons.person, color: Colors.white, size: 34),
                ),
              ),
              const SizedBox(height: 14),
              _label('First name'),
              _field(
                controller: _firstCtrl,
                hint: 'First name',
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter first name' : null,
              ),
              const SizedBox(height: 14),
              _label('Last name'),
              _field(
                controller: _lastCtrl,
                hint: 'Last name',
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Enter last name' : null,
              ),
              const SizedBox(height: 14),
              _label('Email'),
              _field(
                controller: _emailCtrl,
                hint: 'Enter your email',
                keyboardType: TextInputType.emailAddress,
                suffix: const Icon(Icons.mail_outline,
                    size: 20, color: kPrimary),
                validator: (v) {
                  final value = v?.trim() ?? '';
                  if (value.isEmpty || !value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kLight,
                    foregroundColor: kDark,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                      side: const BorderSide(color: kPrimary),
                    ),
                  ),
                  child: const Text('Save Profile',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: OutlinedButton(
                  onPressed: _saving ? null : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: kDark,
                    side: const BorderSide(color: kPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  child: const Text('Cancel',
                      style: TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
          fontSize: 14, fontWeight: FontWeight.w500, color: kPrimary),
    ),
  );

  Widget _field({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    Widget? suffix,
  }) {
    OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(4),
      borderSide: BorderSide(color: c),
    );

    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 14, color: kDark),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: kMuted),
        suffixIcon: suffix,
        filled: true,
        fillColor: Colors.white,
        isDense: true,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        border: border(kPrimary),
        enabledBorder: border(kPrimary),
        focusedBorder: border(kDark),
        errorBorder: border(Colors.red),
        focusedErrorBorder: border(Colors.red),
      ),
    );
  }
}