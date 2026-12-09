import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/db_helper.dart';
import '../models/transaction_model.dart';
import '../theme.dart';
import 'home_page.dart' show formatRp;
import 'app_ui.dart';

const Color _kIconColor = Color(0xFF318B16);
const Color _kTitleColor = Color(0xFF184A09);
const Color _kDescColor = Color(0xFF80B571);

class HistoryPage extends StatefulWidget {
  final int userId;

  const HistoryPage({super.key, required this.userId});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  List<TransactionModel> _items = [];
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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final items = await DBHelper.instance.getTransactions(widget.userId);
    // Newest first
    items.sort((a, b) => b.date.compareTo(a.date));
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  String _sectionLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    return DateFormat('dd MMM yyyy').format(d).toUpperCase();
  }

  List<Object> _buildRows() {
    final rows = <Object>[];
    String? lastLabel;
    for (final t in _items) {
      final parsed = DateTime.tryParse(t.date);
      final label = parsed == null ? t.date : _sectionLabel(parsed);
      if (label != lastLabel) {
        rows.add(label);
        lastLabel = label;
      }
      rows.add(t);
    }
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      appBar: appTopBar(context, 'Activity'),
      bottomNavigationBar: MainBottomNav(
        userId: widget.userId,
        currentIndex: 2,
        isRoot: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _items.isEmpty
          ? const Center(
          child: Text('No transactions yet.',
              style: TextStyle(color: AppColors.textGrey)))
          : _buildList(),
    );
  }

  Widget _buildList() {
    final rows = _buildRows();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      itemCount: rows.length,
      itemBuilder: (context, index) {
        final row = rows[index];
        if (row is String) return _sectionHeader(row, first: index == 0);
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _transactionCard(row as TransactionModel),
        );
      },
    );
  }

  Widget _sectionHeader(String label, {required bool first}) {
    return Padding(
      padding: EdgeInsets.only(top: first ? 4 : 14, bottom: 10),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 1,
          color: AppColors.textGrey,
        ),
      ),
    );
  }

  Widget _transactionCard(TransactionModel t) {
    final isExpense = t.type == TxType.expense;
    final parsed = DateTime.tryParse(t.date);
    final dateText =
    parsed == null ? t.date : DateFormat('dd MMM yyyy').format(parsed);

    final icon = isExpense
        ? (_categoryIcons[t.category] ?? Icons.shopping_bag)
        : Icons.add;
    final title = isExpense
        ? 'Spending on ${_categoryTitles[t.category] ?? t.category}'
        : 'Add Saving';
    final subtitle = isExpense ? dateText : '${t.category} • $dateText';
    final amountColor = isExpense ? AppColors.expenseRed : AppColors.savingGreen;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: kLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: _kIconColor, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: _kTitleColor),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                      fontSize: 10, color: _kDescColor),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${isExpense ? '-' : '+'}${formatRp(t.amount)}',
            style: TextStyle(
              color: amountColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}