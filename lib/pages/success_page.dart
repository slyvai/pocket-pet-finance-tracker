import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'history_page.dart';
import 'home_page.dart';
import 'app_ui.dart';

/// Shown right after a saving or expense entry is recorded.
/// Displays the food reward the user just earned for their pet.
class SuccessPage extends StatelessWidget {
  final int userId;
  final String imageAsset; // e.g. assets/images/success1.png
  final String title;
  final String message;
  final String rewardName;
  final String rewardEmoji;
  final String? rewardIconAsset; // SVG icon of the food (falls back to emoji)
  final Color imageBg; // background of the top image card
  final Color rewardBg; // background of the "Earned reward" card & home button
  final Color accent; // title, text and border color

  const SuccessPage({
    super.key,
    required this.userId,
    required this.imageAsset,
    required this.title,
    required this.message,
    required this.rewardName,
    required this.rewardEmoji,
    this.rewardIconAsset,
    required this.imageBg,
    required this.rewardBg,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      bottomNavigationBar: MainBottomNav(userId: userId, currentIndex: 0),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
          child: Column(
            children: [
              // Top image card
              Container(
                width: double.infinity,
                height: 190,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: imageBg,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Image.asset(imageAsset, fit: BoxFit.contain),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.bold, color: accent),
              ),
              const SizedBox(height: 10),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: accent.withOpacity(0.75)),
              ),
              const SizedBox(height: 16),
              _rewardCard(),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: rewardBg,
                    foregroundColor: accent,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: accent),
                    ),
                  ),
                  onPressed: () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => HomePage(userId: userId)),
                        (route) => false,
                  ),
                  child: const Text('Back to home',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: accent,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    side: BorderSide(color: accent),
                  ),
                  onPressed: () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (_) => HistoryPage(userId: userId)),
                  ),
                  child: const Text('Check History',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _rewardCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: rewardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text('Earned reward',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: accent)),
          const SizedBox(height: 12),
          Row(
            children: [
              if (rewardIconAsset != null)
                SvgPicture.asset(
                  rewardIconAsset!,
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                  colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
                )
              else
                Text(rewardEmoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(rewardName,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: accent)),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: accent.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: Text('x1',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: accent)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}