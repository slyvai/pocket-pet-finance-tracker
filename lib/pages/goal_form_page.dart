import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/db_helper.dart';
import '../models/saving_goal_model.dart';
import '../utils/goal_ui.dart';
import 'select_icon_page.dart';
import 'app_ui.dart';
import '../utils/rupiah_input_formatter.dart';

class GoalFormPage extends StatefulWidget {
  final int userId;
  final SavingGoalModel? goal;
  const GoalFormPage({super.key, required this.userId, this.goal});

  @override
  State<GoalFormPage> createState() => _GoalFormPageState();
}

class _GoalFormPageState extends State<GoalFormPage> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _amountCtrl;
  late String _iconKey;
  bool _saving = false;

  bool get _isEdit => widget.goal != null;

  @override
  void initState() {
    super.initState();
    final g = widget.goal;
    _nameCtrl = TextEditingController(text: g?.name ?? '');
    _amountCtrl = TextEditingController(
      text: g == null ? '' : RupiahInputFormatter.format(g.targetAmount.round()),
    );
    _iconKey = g?.iconKey ?? 'education';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickIcon() async {
    final picked = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => SelectIconPage(
          userId: widget.userId,
          selectedKey: _iconKey,
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _iconKey = picked);
  }

  Future<void> _submit() async {
    final name = _nameCtrl.text.trim();
    final target = parseRupiah(_amountCtrl.text);

    if (name.isEmpty) return _toast('Please enter a goal name.');
    if (target <= 0) return _toast('Target amount must be greater than 0.');

    setState(() => _saving = true);
    final db = DBHelper.instance;

    if (_isEdit) {
      await db.updateSavingGoal(widget.goal!.copyWith(
        name: name,
        targetAmount: target,
        iconKey: _iconKey,
      ));
    } else {
      await db.insertSavingGoal(
        widget.userId,
        SavingGoalModel(name: name, targetAmount: target, iconKey: _iconKey),
      );
    }

    if (mounted) Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kAppBg,
        title: const Text('Delete goal?'),
        content: const Text(
          'This goal and all of its saving activity will be permanently removed, '
              'including from History.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: kGoalGrey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await DBHelper.instance.deleteSavingGoal(widget.goal!.id!, deleteHistory: true);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      appBar: appTopBar(context, _isEdit ? 'Edit Your Goal' : 'Add Your Goal',
        actions: [
          if (_isEdit)
            IconButton(
              onPressed: _delete,
              icon: const Icon(Icons.delete_outline_rounded, color: kDark),
              tooltip: 'Delete goal',
            ),
        ]),
      bottomNavigationBar: MainBottomNav(userId: widget.userId, currentIndex: 0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [

          Center(
            child: GestureDetector(
              onTap: _pickIcon,
              child: Column(
                children: [
                  Container(
                    width: 76,
                    height: 76,
                    decoration: BoxDecoration(
                      color: kGoalLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(goalIconFor(_iconKey),
                        size: 44, color: kGoalPrimary),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Change Icon',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: kGoalDark,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            _isEdit ? 'Edit Goal Name' : 'Goal Name',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: kGoalPrimary,
            ),
          ),
          const SizedBox(height: 6),
          _box(
            TextField(
              controller: _nameCtrl,
              textCapitalization: TextCapitalization.sentences,
              decoration: _dec('e.g New Laptop'),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _isEdit ? 'Edit Amount Target' : 'Amount Target',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: kGoalPrimary,
            ),
          ),
          const SizedBox(height: 6),
          _box(
            Row(
              children: [
                Container(
                  width: 40,
                  alignment: Alignment.center,
                  color: kGoalLight,
                  child: const Text(
                    'Rp',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: kGoalPrimary,
                    ),
                  ),
                ),
                Expanded(
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    inputFormatters: [RupiahInputFormatter()],
                    decoration: _dec('Rp. 0'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 44,
            child: ElevatedButton(
              onPressed: _saving ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: kGoalLight,
                foregroundColor: kGoalDark,
                elevation: 0,
                side: const BorderSide(color: kGoalSaving),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: Text(
                _isEdit ? 'Save Edit Goal' : 'Add Goal',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _box(Widget child) {
    return Container(
      height: 40,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: kGoalSaving),
        borderRadius: BorderRadius.circular(4),
      ),
      child: child,
    );
  }

  InputDecoration _dec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: kGoalGrey),
      border: InputBorder.none,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
    );
  }
}
