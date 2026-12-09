import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../database/db_helper.dart';
import '../models/saving_goal_model.dart';
import '../utils/goal_ui.dart';
import 'goal_completed.dart';
import 'goal_form_page.dart';
import 'goal_saving_guard.dart';
import 'app_ui.dart';
import '../utils/rupiah_input_formatter.dart';

class GoalDetailPage extends StatefulWidget {
  final int userId;
  final int goalId;
  const GoalDetailPage({super.key, required this.userId, required this.goalId});

  @override
  State<GoalDetailPage> createState() => _GoalDetailPageState();
}

class _GoalDetailPageState extends State<GoalDetailPage> {
  SavingGoalModel? _goal;
  List<GoalActivity> _activities = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final db = DBHelper.instance;
    final goal = await db.getSavingGoal(widget.goalId);
    final acts = await db.getGoalActivities(widget.goalId);
    if (!mounted) return;
    // Goal was deleted -> go back
    if (goal == null) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _goal = goal;
      _activities = acts;
      _loading = false;
    });
  }

  Future<void> _addSavings() async {
    final goal = _goal;
    if (goal == null) return;
    final remaining =
        (goal.targetAmount - goal.currentAmount).clamp(0, double.infinity);

    final controller = TextEditingController();
    String? error;
    final amount = await showDialog<double>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          backgroundColor: kAppBg,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text(
            'Add Savings',
            style: TextStyle(
              color: kGoalDark,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [RupiahInputFormatter()],
            decoration: InputDecoration(
              prefixText: 'Rp ',
              hintText: '0',
              helperText: 'Remaining: ${goalRp(remaining.toDouble())}',
              errorText: error,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: kGoalGrey)),
            ),
            TextButton(
              onPressed: () {
                final v = parseRupiah(controller.text);
                if (v <= 0) return;
                if (v > remaining + 0.001) {
                  setD(() => error = 'Max ${goalRp(remaining.toDouble())}');
                  return;
                }
                Navigator.pop(ctx, v);
              },
              child: const Text(
                'Save',
                style: TextStyle(
                  color: kGoalPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (amount == null) return;

    final result = await DBHelper.instance.addSavingSafe(
      userId: widget.userId,
      goalId: goal.id!,
      amount: amount,
    );
    if (!mounted) return;

    if (!result.ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result.status == SavingStatus.exceeds
            ? 'Maximum ${goalRp(result.remaining)} to complete this goal'
            : 'This goal was already completed'),
      ));
      _load();
      return;
    }
    if (result.completed) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) =>
              GoalCompletedPage(userId: widget.userId, goal: result.goal!),
        ),
      );
      return;
    }

    _load();
  }

  Future<void> _editGoal() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoalFormPage(userId: widget.userId, goal: _goal),
      ),
    );
    if (mounted) _load();
  }

  String _groupLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    return DateFormat('d MMM yyyy').format(d).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      appBar: appTopBar(context, _goal?.name ?? 'Saving Goal'),
      bottomNavigationBar: MainBottomNav(userId: widget.userId, currentIndex: 0),
      body: _loading || _goal == null
          ? const Center(child: CircularProgressIndicator(color: kGoalPrimary))
          : ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          _summaryCard(_goal!),
          const SizedBox(height: 20),
          const Text(
            'Activity',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: kGoalDark,
            ),
          ),
          const SizedBox(height: 8),
          if (_activities.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No savings added yet.',
                  style: TextStyle(color: kGoalGrey, fontSize: 12),
                ),
              ),
            )
          else
            ..._activityList(),
        ],
      ),
    );
  }

  Widget _summaryCard(SavingGoalModel goal) {
    final pct = (goal.progress * 100).round();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: goalCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                    color: kGoalDark,
                  ),
                ),
              ),
              Text(
                '$pct%',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: kGoalPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          GoalProgressBar(value: goal.progress, height: 6),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _amountBlock('Target', goal.targetAmount)),
              Expanded(child: _amountBlock('Saved', goal.currentAmount)),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: ElevatedButton(
                    onPressed: _addSavings,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kGoalLight,
                      foregroundColor: kGoalDark,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Add Savings',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 40,
                  child: OutlinedButton(
                    onPressed: _editGoal,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: kGoalDark,
                      side: const BorderSide(color: kGoalSaving),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Edit Savings',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _amountBlock(String label, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: kGoalGrey)),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            goalRp(value),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: kGoalDark,
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _activityList() {
    final widgets = <Widget>[];
    String? lastLabel;

    for (final a in _activities) {
      final d = DateTime.tryParse(a.date) ?? DateTime.now();
      final label = _groupLabel(d);

      if (label != lastLabel) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 8),
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: kGoalGrey,
              letterSpacing: 0.5,
            ),
          ),
        ));
        lastLabel = label;
      }

      widgets.add(Padding(
        padding: const EdgeInsets.only(bottom: 9),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: const [
              BoxShadow(
                color: Color(0x18000000),
                blurRadius: 5,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: BoxDecoration(
                  color: kGoalLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add_rounded,
                    color: kGoalSaving, size: 21),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add Saving',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: kGoalDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('d MMM yyyy, HH:mm').format(d),
                      style: const TextStyle(fontSize: 10, color: kGoalGrey),
                    ),
                  ],
                ),
              ),
              Text(
                '+${goalRp(a.amount)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: kGoalSaving,
                ),
              ),
            ],
          ),
        ),
      ));
    }
    return widgets;
  }
}