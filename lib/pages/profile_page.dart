import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/db_helper.dart';
import '../theme.dart';
import 'app_ui.dart';
import 'edit_profile_page.dart';
import 'sign_in.dart';

class ProfilePage extends StatefulWidget {
  final int userId;

  const ProfilePage({super.key, required this.userId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _firstName = '';
  String _lastName = '';
  String _email = '';
  String? _memberSince; // null = hidden

  String get _fullName => '$_firstName $_lastName'.trim();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await DBHelper.instance.getUserById(widget.userId);
    if (!mounted || user == null) return;

    // "Member since" only shows if your users table has a created date column.
    final rawDate = (user['createdAt'] ?? user['created_at']) as String?;
    final parsed = rawDate == null ? null : DateTime.tryParse(rawDate);

    setState(() {
      _firstName = (user['firstName'] as String?) ?? '';
      _lastName = (user['lastName'] as String?) ?? '';
      _email = (user['email'] as String?) ?? '';
      _memberSince =
      parsed == null ? null : DateFormat('MMM yyyy').format(parsed);
    });
  }

  Future<void> _editProfile() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilePage(
          userId: widget.userId,
          firstName: _firstName,
          lastName: _lastName,
          email: _email,
        ),
      ),
    );
    if (changed == true) _load();
  }

  void _signOut() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const SignInPage()),
          (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      bottomNavigationBar: MainBottomNav(
        userId: widget.userId,
        currentIndex: 3,
        isRoot: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 90, 20, 24),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 32,
                backgroundColor: Color(0xFF6BCF4A),
                child: Icon(Icons.person, color: Colors.white, size: 40),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _fullName.isEmpty ? 'User' : _fullName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 20,
                color: Color(0xFF318B16),
              ),
            ),
            if (_memberSince != null) ...[
              const SizedBox(height: 2),
              Text(
                'Member since $_memberSince',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 9, color: kDark),
              ),
            ],
            const SizedBox(height: 18),
            _detailsCard(),
            const SizedBox(height: 18),
            Center(
              child: SizedBox(
                width: 235,
                height: 50,
                child: OutlinedButton.icon(
                  onPressed: _signOut,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: kLight,
                    side: const BorderSide(color: kPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  icon: const Icon(Icons.logout_rounded,
                      size: 18, color: AppColors.expenseRed),
                  label: const Text(
                    'Log Out',
                    style: TextStyle(
                      color: AppColors.expenseRed,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Personal details',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: kDark,
            ),
          ),
          const SizedBox(height: 12),
          const Text('Name', style: TextStyle(fontSize: 9, color: kMuted)),
          const SizedBox(height: 2),
          Text(_fullName,
              style: const TextStyle(fontSize: 13, color: kDark)),
          const SizedBox(height: 12),
          const Text('Email', style: TextStyle(fontSize: 9, color: kMuted)),
          const SizedBox(height: 2),
          Text(_email, style: const TextStyle(fontSize: 13, color: kDark)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton(
              onPressed: _editProfile,
              style: ElevatedButton.styleFrom(
                backgroundColor: kLight,
                foregroundColor: kDark,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: kPrimary),
                ),
              ),
              child: const Text(
                'Edit Profile',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}