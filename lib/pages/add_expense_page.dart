import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/db_helper.dart';
import '../models/transaction_model.dart';
import 'success_page.dart';
import 'app_ui.dart';
import '../utils/rupiah_input_formatter.dart';
import '../utils/food_catalog.dart';

class AddExpensePage extends StatefulWidget {
  final int userId;

  const AddExpensePage({super.key, required this.userId});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _amountCtrl = TextEditingController();
  final _categories = const <String, IconData>{
    'Food': Icons.restaurant,
    'Transport': Icons.directions_car_filled,
    'Shopping': Icons.shopping_bag,
    'Other': Icons.more_horiz,
  };
  String _selectedCategory = 'Food';
  bool _saving = false;

  @override
  void dispose() {
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseRupiah(_amountCtrl.text);
    if (amount <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Enter a valid amount')));
      return;
    }
    setState(() => _saving = true);
    final db = DBHelper.instance;
    await db.insertTransaction(
      widget.userId,
      TransactionModel(
        type: TxType.expense,
        amount: amount,
        category: _selectedCategory,
        // Tanggal otomatis = saat transaksi dicatat
        date: DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now()),
      ),
    );

    // Random food reward for every recorded expense.
    final food = randomFood();
    await db.grantFood(widget.userId, food.label, food.emoji);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SuccessPage(
          userId: widget.userId,
          imageAsset: 'assets/images/success2.png',
          title: 'Expense added!',
          message: 'Your expense has been recorded.\nEnjoy a treat for your pet!',
          rewardName: food.label,
          rewardEmoji: food.emoji,
          rewardIconAsset: food.asset,
          imageBg: const Color(0xFFFFE98A),
          rewardBg: const Color(0xFFFFE58A),
          accent: const Color(0xFF6B5900),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      appBar: appTopBar(context, 'Add Expenses'),
      bottomNavigationBar: MainBottomNav(
        userId: widget.userId,
        currentIndex: 0,
        replaceOnAdd: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _label('Amount'),
            const SizedBox(height: 6),
            _amountField(),
            const SizedBox(height: 16),
            _label('Category'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _categories.entries
                  .map((e) => _categoryChip(e.key, e.value))
                  .toList(),
            ),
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

  Widget _categoryChip(String name, IconData icon) {
    final selected = name == _selectedCategory;
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => setState(() => _selectedCategory = name),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? kLight : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: kPrimary),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: kDark),
            const SizedBox(width: 6),
            Text(name,
                style: const TextStyle(
                    color: kDark,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
          ],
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
        child: const Text('Save Expenses',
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