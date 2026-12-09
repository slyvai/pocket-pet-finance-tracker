
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

import '../database/db_helper.dart';
import '../models/saving_goal_model.dart';
import '../models/transaction_model.dart';
import '../utils/goal_ui.dart';
import 'history_page.dart';
import 'goal_detail_page.dart';
import 'goal_form_page.dart';
import 'month_summary_page.dart';
import 'saving_goals_page.dart';
import 'app_ui.dart';


const Color _pageBackground = Color(0xFFF9FFF8);
const Color _primaryGreen = Color(0xFF318B16);
const Color _darkGreen = Color(0xFF318B16);
const Color _lightGreen = Color(0xFFD3FFC5);
const Color _savingGreen = Color(0xFF65B94B);
const Color _expenseRed = Color(0xFFFF6262);
const Color _textGrey = Color(0xFF49783B);
const Color _dividerGreen = Color(0xFFAFDBA1);

final NumberFormat _rupiahFormat = NumberFormat.decimalPattern('id_ID');

String formatRp(num value) => 'Rp ${_rupiahFormat.format(value)}';

class HomePage extends StatefulWidget {
  final int userId;

  const HomePage({
    super.key,
    required this.userId,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  double _totalSaving = 0;
  double _totalExpense = 0;

  List<SavingGoalModel> _goals = [];
  List<TransactionModel> _recent = [];

  bool _loading = true;
  String _userName = 'User';

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    if (!mounted) return;

    setState(() => _loading = true);

    try {
      final db = DBHelper.instance;

      final now = DateTime.now();

      final saving = await db.getTotalByTypeForMonth(
        widget.userId,
        TxType.saving,
        now,
      );

      final expense = await db.getTotalByTypeForMonth(
        widget.userId,
        TxType.expense,
        now,
      );

      final goals = await db.getSavingGoals(widget.userId);

      final recent = await db.getTransactions(
        widget.userId,
        limit: 5,
      );

      final user = await db.getUserById(widget.userId);

      if (!mounted) return;

      setState(() {
        _userName = (user?['firstName'] as String?) ?? 'User';
        _totalSaving = saving;
        _totalExpense = expense;
        _goals = goals;
        _recent = recent;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to load financial data.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _pageBackground,
      body: SafeArea(
        child: _loading
            ? const Center(
          child: CircularProgressIndicator(
            color: _primaryGreen,
          ),
        )
            : RefreshIndicator(
          color: _primaryGreen,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(
              20,
              16,
              20,
              24,
            ),
            children: [
              _header(),
              const SizedBox(height: 10),
              _summaryCard(),
              const SizedBox(height: 10),

              _savingGoalsCard(),

              const SizedBox(height: 18),

              _recentActivityCard(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: MainBottomNav(
        userId: widget.userId,
        currentIndex: 0,
        isRoot: true,
      ),
    );
  }


  Widget _header() {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Welcome, $_userName!',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              color: _primaryGreen,
            ),
          ),
        ),
        const SizedBox(width: 12),
        const CircleAvatar(
          radius: 19,
          backgroundColor: Color(0xFF6BCF4A),
          child: Icon(
            Icons.person,
            color: Colors.white,
            size: 24,
          ),
        ),
      ],
    );
  }

  void _openMonthSummary() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MonthSummaryPage(userId: widget.userId),
      ),
    ).then((_) {
      if (mounted) _refresh();
    });
  }

  Widget _summaryCard() {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _openMonthSummary,
      child: Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "This Month's Summary",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _primaryGreen,
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: _textGrey),
            ],
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _summaryStat(
                  'Saving up',
                  _totalSaving,
                  _savingGreen,
                ),
              ),
              Container(
                width: 1,
                height: 58,
                color: _dividerGreen,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryStat(
                  'Total Expenses',
                  _totalExpense,
                  _expenseRed,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

        ],
      ),
    ),
    );
  }

  Widget _summaryStat(
      String label,
      double value,
      Color color,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            color: _savingGreen,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 5),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            formatRp(value),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: -0.5,
            ),
          ),
        ),
      ],
    );
  }

  Widget _savingGoalsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Saving Goals',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: _darkGreen,
                ),
              ),
              GestureDetector(
                onTap: _openGoalsDestination,
                child: const Row(
                  children: [
                    Text(
                      'View all',
                      style: TextStyle(
                        color: _textGrey,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right,
                      size: 15,
                      color: _textGrey,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_goals.isEmpty)
            _emptyGoals()
          else
            ..._goals.take(3).map(_goalRow),
        ],
      ),
    );
  }

  Widget _emptyGoals() {
    return Column(
      children: [
        const Text(
          'Start make your first goal!',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: _textGrey,
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: ElevatedButton.icon(
            onPressed: _createFirstGoal,
            icon: const Icon(Icons.add, size: 20),
            label: const Text(
              'Create first goal!',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: _lightGreen,
              foregroundColor: const Color(0xFF184A09),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: const BorderSide(color: _primaryGreen),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _createFirstGoal() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoalFormPage(userId: widget.userId),
      ),
    ).then((_) {
      if (mounted) _refresh();
    });
  }

  void _openGoalsDestination() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SavingGoalsPage(userId: widget.userId),
      ),
    ).then((_) {
      if (mounted) _refresh();
    });
  }

  void _openGoalDetail(SavingGoalModel goal) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GoalDetailPage(
          userId: widget.userId,
          goalId: goal.id!,
        ),
      ),
    ).then((_) {
      if (mounted) _refresh();
    });
  }

  Widget _goalRow(SavingGoalModel goal) {
    final double progress =
    goal.progress.toDouble().clamp(0.0, 1.0);

    final int percentage = (progress * 100).round();

    return InkWell(
      onTap: () => _openGoalDetail(goal),
      borderRadius: BorderRadius.circular(10),
      child: Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          GoalIconBox(iconKey: goal.iconKey, size: 39),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  goal.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _darkGreen,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 5,
                    backgroundColor: const Color(0xFFE5F0E0),
                    color: const Color(0xFF70D94F),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatRp(goal.currentAmount)} / '
                      '${formatRp(goal.targetAmount)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: _primaryGreen,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '$percentage%',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: _primaryGreen,
            ),
          ),
        ],
      ),
    ),
    );
  }


  Widget _recentActivityCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Activity',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _darkGreen,
              ),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HistoryPage(
                      userId: widget.userId,
                    ),
                  ),
                ).then((_) {
                  if (mounted) _refresh();
                });
              },
              child: const Text(
                'View More',
                style: TextStyle(
                  color: _textGrey,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_recent.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'No recent activity yet.',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight(600),
                  color: _textGrey,
                ),
              ),
            ),
          )
        else
          ..._recent.asMap().entries.map((entry) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: entry.key == _recent.length - 1 ? 0 : 9,
              ),
              child: _activityRow(entry.value),
            );
          }),
      ],
    );
  }


  Widget _activityRow(TransactionModel transaction) {
    final bool isExpense = transaction.type == TxType.expense;
    final String category = transaction.category.toLowerCase();

    String? iconPath;

    if (isExpense) {
      if (category.contains('food') ||
          category.contains('drink')) {
        iconPath = 'assets/icons/food-outlined.svg';
      } else if (category.contains('car') ||
          category.contains('transport')){
        iconPath = 'assets/icons/car-outlined.svg';
      } else if (category.contains('shop')) {
        iconPath = 'assets/icons/shopping-outlined.svg';
      }
    }

    final Color iconColor =
    isExpense ? _primaryGreen : _savingGreen;

    final String title = isExpense
        ? 'Spending on ${transaction.category}'
        : 'Add Saving';

    final String amount =
        '${isExpense ? '-' : '+'}${formatRp(transaction.amount)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 15,
      ),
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
              color: _lightGreen,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: iconPath != null
                  ? SvgPicture.asset(
                iconPath,
                width: 26,
                height: 26,
                colorFilter: ColorFilter.mode(
                  iconColor,
                  BlendMode.srcIn,
                ),
              )
                  : Icon(
                isExpense
                    ? Icons.receipt_long_rounded
                    : Icons.add_rounded,
                color: iconColor,
                size: 21,
              ),
            ),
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
                    fontSize: 14,
                    height: 1.3,
                    fontWeight: FontWeight.w500,
                    color: _darkGreen,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formatDate(transaction.date),
                  style: const TextStyle(
                    fontSize: 10,
                    color: _textGrey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            amount,
            maxLines: 1,
            textAlign: TextAlign.right,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: isExpense ? _expenseRed : _savingGreen,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    final d = DateTime.tryParse(raw);
    return d == null ? raw : DateFormat('d MMM yyyy').format(d);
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
