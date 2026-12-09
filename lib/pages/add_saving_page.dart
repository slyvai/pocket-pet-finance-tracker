import 'package:flutter/material.dart';

import '../database/db_helper.dart';
import '../models/saving_goal_model.dart';
import '../utils/goal_ui.dart';
import 'success_page.dart';
import 'goal_completed.dart';
import 'goal_saving_guard.dart';
import 'app_ui.dart';
import '../utils/rupiah_input_formatter.dart';
import '../utils/food_catalog.dart';

class AddSavingPage extends StatefulWidget {
  final int userId;

  const AddSavingPage({super.key, required this.userId});

  @override
  State<AddSavingPage> createState() => _AddSavingPageState();
}

class _AddSavingPageState extends State<AddSavingPage> {
  final _amountCtrl = TextEditingController();
  List<SavingGoalModel> _goals = [];
  SavingGoalModel? _selectedGoal; // null = placeholder shown
  bool _saving = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadGoals() async {
    final goals = await DBHelper.instance.getSavingGoals(widget.userId);
    if (!mounted) return;
    setState(() {
      _goals = goals;
      _selectedGoal = null;
      _loading = false;
    });
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _save() async {
    final amount = parseRupiah(_amountCtrl.text);
    if (amount <= 0) {
      _toast('Enter a valid amount');
      return;
    }
    if (_selectedGoal == null) {
      _toast(_goals.isEmpty ? 'Create a saving goal first' : 'Select a saving goal');
      return;
    }

    setState(() => _saving = true);
    final db = DBHelper.instance;

    final result = await db.addSavingSafe(
      userId: widget.userId,
      goalId: _selectedGoal!.id!,
      amount: amount,
    );
    if (!mounted) return;

    if (!result.ok) {
      setState(() => _saving = false);
      if (result.status == SavingStatus.exceeds) {
        _toast('Maximum ${goalRp(result.remaining)} to complete this goal');
      } else if (result.status == SavingStatus.alreadyFull) {
        _toast('This goal was already completed');
        _loadGoals();
      } else {
        _toast('Goal not found');
        _loadGoals();
      }
      return;
    }

    // Random food reward for every recorded saving.
    final food = randomFood();
    await db.grantFood(widget.userId, food.label, food.emoji);
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => result.completed
            ? GoalCompletedPage(
                userId: widget.userId,
                goal: result.goal!,
                rewardName: food.label,
                rewardEmoji: food.emoji,
              )
            : SuccessPage(
                userId: widget.userId,
                imageAsset: 'assets/images/success1.png',
                title: 'Savings added!',
                message:
                    'Your savings have been recorded.\nEnjoy a treat for your pet!',
                rewardName: food.label,
                rewardEmoji: food.emoji,
                rewardIconAsset: food.asset,
                imageBg: const Color(0xFFE9F8E5),
                rewardBg: kLight,
                accent: kDark,
              ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      appBar: appTopBar(context, 'Add Saving'),
      bottomNavigationBar: MainBottomNav(
        userId: widget.userId,
        currentIndex: 0,
        replaceOnAdd: true,
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _label('Amount'),
            const SizedBox(height: 6),
            _amountField(),
            const SizedBox(height: 16),
            _label('Saving Goal'),
            const SizedBox(height: 6),
            _goalDropdown(),
            if (_selectedGoal != null) ...[
              const SizedBox(height: 6),
              Text(
                'Remaining to reach target: '
                '${goalRp((_selectedGoal!.targetAmount - _selectedGoal!.currentAmount).clamp(0, double.infinity).toDouble())}',
                style: const TextStyle(fontSize: 11, color: kMuted),
              ),
            ],
            const SizedBox(height: 16),
            _saveButton(),
            const SizedBox(height: 24),
            _quickTip(),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
        fontWeight: FontWeight.w600, color: kPrimary, fontSize: 16),
  );

  Widget _amountField() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kPrimary),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: Row(
          children: [
            Container(
              width: 44,
              color: kLight,
              alignment: Alignment.center,
              child: const Text('Rp',
                  style: TextStyle(
                      color: kPrimary, fontWeight: FontWeight.w600)),
            ),
            Expanded(
              child: TextField(
                controller: _amountCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [RupiahInputFormatter()],
                decoration: const InputDecoration(
                  hintText: 'Enter your amount',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                  contentPadding: EdgeInsets.symmetric(horizontal: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _goalDropdown() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kPrimary),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<SavingGoalModel>(
          value: _selectedGoal,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: kDark),
          hint: const Text('Select your saving goal',
              style: TextStyle(color: Colors.grey, fontSize: 15)),
          style: const TextStyle(color: kDark, fontSize: 15),
          items: _goals
              .map((g) => DropdownMenuItem(value: g, child: Text(g.name)))
              .toList(),
          onChanged: (g) => setState(() => _selectedGoal = g),
        ),
      ),
    );
  }

  Widget _saveButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: _saving ? null : _save,
        style: ElevatedButton.styleFrom(
          backgroundColor: kLight,
          foregroundColor: kDark,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: kPrimary),
          ),
        ),
        child: const Text('Save Saving',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget _quickTip() {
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Quick Tip',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: kPrimary,
                        fontSize: 13)),
                SizedBox(height: 2),
                Text(
                  'Track your savings and expenses to earn yummy food for your pet!',
                  style: TextStyle(fontSize: 11, color: kDark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
