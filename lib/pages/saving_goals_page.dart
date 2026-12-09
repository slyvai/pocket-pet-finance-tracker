import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/saving_goal_model.dart';
import '../utils/goal_ui.dart';
import  'goal_detail_page.dart';
import 'goal_form_page.dart';
import 'app_ui.dart';

class SavingGoalsPage extends StatefulWidget {
  final int userId;
  const SavingGoalsPage({super.key, required this.userId});

  @override
  State<SavingGoalsPage> createState() => _SavingGoalsPageState();
}

class _SavingGoalsPageState extends State<SavingGoalsPage> {
  List<SavingGoalModel> _goals = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final goals = await DBHelper.instance.getSavingGoals(widget.userId);
    if (!mounted) return;
    setState(() {
      _goals = goals;
      _loading = false;
    });
  }

  Future<void> _openDetail(SavingGoalModel goal) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoalDetailPage(userId: widget.userId, goalId: goal.id!),
      ),
    );
    if (mounted) _load();
  }

  Future<void> _createGoal() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GoalFormPage(userId: widget.userId)),
    );
    if (mounted) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      appBar: appTopBar(context, 'Saving Goals'),
      bottomNavigationBar: MainBottomNav(userId: widget.userId, currentIndex: 0),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kGoalPrimary))
          : ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          if (_goals.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text(
                  'No saving goals yet.',
                  style: TextStyle(color: kGoalGrey, fontSize: 14),
                ),
              ),
            )
          else
            ..._goals.map(_goalCard),
          const SizedBox(height: 6),
          SizedBox(
            height: 48,
            child: OutlinedButton.icon(
              onPressed: _createGoal,
              icon: const Icon(Icons.add, color: kGoalDark),
              label: const Text(
                'Create New Goals',
                style: TextStyle(
                  fontSize: 16,
                  color: kGoalDark,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: kGoalLight,
                side: const BorderSide(color: kGoalSaving),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _goalCard(SavingGoalModel goal) {
    final pct = (goal.progress * 100).round();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () => _openDetail(goal),
          child: Ink(
            padding: const EdgeInsets.all(14),
            decoration: goalCardDecoration(),
            child: Row(
              children: [
                GoalIconBox(iconKey: goal.iconKey, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              goal.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: kGoalDark,
                              ),
                            ),
                          ),
                          Text(
                            '$pct%',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: kGoalPrimary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      GoalProgressBar(value: goal.progress),
                      const SizedBox(height: 5),
                      Text(
                        '${goalRp(goal.currentAmount)} / ${goalRp(goal.targetAmount)}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: kGoalGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right, size: 18, color: kGoalGrey),
              ],
            ),
          ),
        ),
      ),
    );
  }
}