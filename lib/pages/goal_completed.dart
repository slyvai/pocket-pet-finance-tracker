import 'package:flutter/material.dart';

import '../models/saving_goal_model.dart';
import '../utils/goal_ui.dart';
import 'app_ui.dart';
import 'home_page.dart';
import 'saving_goals_page.dart';

const Color _kGold = Color(0xFFD9B900);
const Color _kGoldDark = Color(0xFF6B5900);

class GoalCompletedPage extends StatelessWidget {
  final int userId;
  final SavingGoalModel goal;
  final String? rewardName;
  final String? rewardEmoji;

  const GoalCompletedPage({
    super.key,
    required this.userId,
    required this.goal,
    this.rewardName,
    this.rewardEmoji,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: kAppBg,
        bottomNavigationBar: MainBottomNav(userId: userId, currentIndex: 0),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
            child: Column(
              children: [
                _trophyCard(),
                const SizedBox(height: 24),
                const Text(
                  'Saving Goal Completed!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: kDark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Congratulations! Your saving goal "${goal.name}"\nhas been fully saved.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(fontSize: 12, color: kDark.withOpacity(0.75)),
                ),
                const SizedBox(height: 16),
                _goalCard(),
                const SizedBox(height: 12),
                _infoTip(),
                if (rewardName != null) ...[
                  const SizedBox(height: 12),
                  _rewardCard(),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kLight,
                      foregroundColor: kDark,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: kPrimary),
                      ),
                    ),
                    onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SavingGoalsPage(userId: userId),
                      ),
                      (route) => route.isFirst,
                    ),
                    child: const Text('View Saving Goals',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kDark,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      side: const BorderSide(color: kPrimary),
                    ),
                    onPressed: () => Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                          builder: (_) => HomePage(userId: userId)),
                      (route) => false,
                    ),
                    child: const Text('Back to home',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _trophyCard() {
    return Container(
      width: double.infinity,
      height: 190,
      decoration: BoxDecoration(
        color: kLight,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          const Positioned(
              left: 36, top: 30, child: _Sparkle(size: 22, delay: 300)),
          const Positioned(
              right: 44, top: 44, child: _Sparkle(size: 16, delay: 500)),
          const Positioned(
              left: 60, bottom: 34, child: _Sparkle(size: 14, delay: 700)),
          const Positioned(
              right: 36, bottom: 30, child: _Sparkle(size: 24, delay: 400)),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.elasticOut,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                color: kTipYellow,
                shape: BoxShape.circle,
                border: Border.all(color: _kGold, width: 3),
              ),
              child: const Icon(Icons.emoji_events_rounded,
                  size: 64, color: _kGoldDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: goalCardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              GoalIconBox(iconKey: goal.iconKey, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  goal.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kDark,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: kLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: kPrimary),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.check_circle_rounded,
                        size: 12, color: kPrimary),
                    SizedBox(width: 3),
                    Text('100%',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: kDark)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const GoalProgressBar(value: 1, height: 6),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text('Target reached',
                    style: TextStyle(fontSize: 10, color: kMuted)),
              ),
              Text(
                goalRp(goal.targetAmount),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: kDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoTip() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kTipYellow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          Icon(Icons.auto_awesome, color: kPrimary),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              'This goal has been removed from your list. '
              'Your saving history is still available in Activity.',
              style: TextStyle(fontSize: 11, color: kDark),
            ),
          ),
        ],
      ),
    );
  }

  Widget _rewardCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: kLight,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Text('Earned reward',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: kDark)),
          const SizedBox(height: 12),
          Row(
            children: [
              Text(rewardEmoji ?? '', style: const TextStyle(fontSize: 26)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(rewardName ?? '',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kDark)),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: kDark.withOpacity(0.18),
                  shape: BoxShape.circle,
                ),
                child: const Text('x1',
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: kDark)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Sparkle extends StatelessWidget {
  final double size;
  final int delay;
  const _Sparkle({required this.size, required this.delay});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 600 + delay),
      curve: Curves.easeOutBack,
      builder: (_, v, child) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.scale(scale: v, child: child),
      ),
      child: Icon(Icons.auto_awesome, size: size, color: _kGold),
    );
  }
}
