import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/db_helper.dart';
import '../models/transaction_model.dart';
import '../theme.dart';
import 'app_ui.dart';
import 'home_page.dart' show formatRp;

class MonthSummaryPage extends StatefulWidget {
  final int userId;
  final DateTime? initialMonth;

  const MonthSummaryPage({
    super.key,
    required this.userId,
    this.initialMonth,
  });

  @override
  State<MonthSummaryPage> createState() => _MonthSummaryPageState();
}

class _MonthSummaryPageState extends State<MonthSummaryPage> {
  late DateTime _month;
  List<TransactionModel> _savings = [];
  List<TransactionModel> _expenses = [];
  double _totalSaving = 0;
  double _totalExpense = 0;
  bool _loading = true;

  static const _categoryIcons = <String, IconData>{
    'Food': Icons.restaurant,
    'Transport': Icons.directions_car_filled,
    'Shopping': Icons.shopping_bag,
    'Other': Icons.more_horiz,
  };

  static const _categoryTitles = <String, String>{
    'Food': 'Food & Drinks',
  };

  static const _expenseBg = Color(0xFFFFEAEA);

  @override
  void initState() {
    super.initState();
    final base = widget.initialMonth ?? DateTime.now();
    _month = DateTime(base.year, base.month);
    _load();
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _month.year == now.year && _month.month == now.month;
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await DBHelper.instance
        .getTransactionsByMonth(widget.userId, _month);
    if (!mounted) return;

    final savings = items.where((t) => t.type == TxType.saving).toList();
    final expenses = items.where((t) => t.type == TxType.expense).toList();

    setState(() {
      _savings = savings;
      _expenses = expenses;
      _totalSaving = savings.fold(0.0, (sum, t) => sum + t.amount);
      _totalExpense = expenses.fold(0.0, (sum, t) => sum + t.amount);
      _loading = false;
    });
  }

  void _changeMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
    _load();
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      appBar: AppBar(
        backgroundColor: kAppBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: kDark),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: _monthSelector(),
      ),
      bottomNavigationBar: MainBottomNav(
        userId: widget.userId,
        currentIndex: 0,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: kPrimary))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                _summaryCard(),
                const SizedBox(height: 18),
                _sectionTitle('Savings'),
                if (_savings.isEmpty)
                  _emptyText('No savings this month.')
                else
                  ..._savings.map(_transactionCard),
                const SizedBox(height: 10),
                _sectionTitle('Expenses'),
                if (_expenses.isEmpty)
                  _emptyText('No expenses this month.')
                else
                  ..._expenses.map(_transactionCard),
              ],
            ),
    );
  }


  Widget _monthSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      decoration: BoxDecoration(
        color: kLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kPrimary),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => _changeMonth(-1),
            child: const Padding(
              padding: EdgeInsets.all(4),
              child: Icon(Icons.chevron_left, size: 18, color: kDark),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              DateFormat('MMMM yyyy').format(_month),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: kDark,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: _isCurrentMonth ? null : () => _changeMonth(1),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Icon(
                Icons.chevron_right,
                size: 18,
                color: _isCurrentMonth ? kMuted.withOpacity(0.35) : kDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Month's Summary",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: kPrimary,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _summaryBox(
                  label: 'Saved',
                  value: _totalSaving,
                  bg: kLight,
                  color: AppColors.savingGreen,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryBox(
                  label: 'Expenses',
                  value: _totalExpense,
                  bg: _expenseBg,
                  color: AppColors.expenseRed,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryBox({
    required String label,
    required double value,
    required Color bg,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: kDark,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatRp(value),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          color: kDark,
        ),
      ),
    );
  }

  Widget _emptyText(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(fontSize: 12, color: kMuted),
        ),
      ),
    );
  }

  Widget _transactionCard(TransactionModel t) {
    final isExpense = t.type == TxType.expense;
    final parsed = DateTime.tryParse(t.date);
    final dateText =
        parsed == null ? t.date : DateFormat('d MMM yyyy').format(parsed);

    final icon = isExpense
        ? (_categoryIcons[t.category] ?? Icons.shopping_bag)
        : Icons.add;

    final title = isExpense
        ? 'Spending on ${_categoryTitles[t.category] ?? t.category}'
        : 'Add Saving To ${t.category}';
    final color = isExpense ? AppColors.expenseRed : AppColors.savingGreen;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                color: kLight,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: kPrimary, size: 21),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: kDark,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dateText,
                    style: const TextStyle(fontSize: 10, color: kMuted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '${isExpense ? '-' : '+'}${formatRp(t.amount)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
      boxShadow: const [
        BoxShadow(
          color: Color(0x18000000),
          blurRadius: 5,
          offset: Offset(0, 3),
        ),
      ],
    );
  }
}
