import 'package:flutter/material.dart';

import '../widgets/bottom_nav.dart';
import 'add_expense_page.dart';
import 'add_saving_page.dart';
import 'history_page.dart';
import 'home_page.dart';
import 'pet_page.dart';
import 'profile_page.dart';


const Color kAppBg = Color(0xFFF9FFF8);
const Color kPrimary = Color(0xFF2C8412);
const Color kDark = Color(0xFF184A09);
const Color kLight = Color(0xFFD3FFC5);
const Color kMuted = Color(0xFF4D863C);
const Color kDivider = Color(0xFFDDEBD7);
const Color kTipYellow = Color(0xFFFCE388);

PreferredSizeWidget appTopBar(
    BuildContext context,
    String title, {
      bool? showBack,
      List<Widget>? actions,
    }) {
  final back = showBack ?? Navigator.of(context).canPop();
  return AppBar(
    backgroundColor: kAppBg,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: true,
    automaticallyImplyLeading: false,
    leading: back
        ? IconButton(
      icon: const Icon(Icons.arrow_back, color: kDark),
      onPressed: () => Navigator.maybePop(context),
    )
        : null,
    title: Text(
      title,
      style: const TextStyle(
        color: kDark,
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),
    ),
    actions: actions,
  );
}


class MainBottomNav extends StatelessWidget {
  final int userId;
  final int currentIndex;
  final bool isRoot;
  final bool replaceOnAdd;

  const MainBottomNav({
    super.key,
    required this.userId,
    required this.currentIndex,
    this.isRoot = false,
    this.replaceOnAdd = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppBottomNav(
      currentIndex: currentIndex,
      onTap: (i) {
        if (isRoot && i == currentIndex) return;
        _goToTab(context, userId, i);
      },
      onAdd: () => showAddSheet(context, userId, replaceCurrent: replaceOnAdd),
    );
  }
}

void _goToTab(BuildContext context, int userId, int index) {
  final Widget page;
  if (index == 0) {
    page = HomePage(userId: userId);
  } else if (index == 1) {
    page = PetPage(userId: userId);
  } else if (index == 2) {
    page = HistoryPage(userId: userId);
  } else {
    page = ProfilePage(userId: userId);
  }

  Navigator.pushAndRemoveUntil(
    context,
    PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    ),
        (route) => false,
  );
}

Future<void> showAddSheet(
    BuildContext context,
    int userId, {
      bool replaceCurrent = false,
    }) {
  void open(BuildContext sheetCtx, Widget page) {
    Navigator.pop(sheetCtx);
    final route = MaterialPageRoute(builder: (_) => page);
    if (replaceCurrent) {
      Navigator.pushReplacement(context, route);
    } else {
      Navigator.push(context, route);
    }
  }

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: kAppBg,
    isScrollControlled: true,
    builder: (sheetCtx) => AddOptionsSheet(
      onAddSaving: () => open(sheetCtx, AddSavingPage(userId: userId)),
      onAddExpense: () => open(sheetCtx, AddExpensePage(userId: userId)),
    ),
  );
}

class AddOptionsSheet extends StatelessWidget {
  final VoidCallback onAddSaving;
  final VoidCallback onAddExpense;

  const AddOptionsSheet({
    super.key,
    required this.onAddSaving,
    required this.onAddExpense,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Color(0xFFEFFFEA),
        borderRadius: BorderRadius.circular(22),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: kDivider,
                borderRadius: BorderRadius.circular(50),
              ),
            ),
            const SizedBox(height: 16),
            _option(
              icon: Icons.savings_rounded,
              title: 'Add Saving',
              subtitle: 'Track your progress towards your goals',
              onTap: onAddSaving,
            ),
            const SizedBox(height: 12),
            _option(
              icon: Icons.receipt_long_rounded,
              title: 'Add Expenses',
              subtitle: 'Record your daily spending',
              onTap: onAddExpense,
            ),
          ],
        ),
      ),
    );
  }

  Widget _option({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: kLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: kPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    SizedBox(
                      width: 108,
                      child: Text(
                        subtitle,
                        style: const TextStyle(fontSize: 10, color: kMuted),
                      ),
                    ),

                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: kMuted),
            ],
          ),
        ),
      ),
    );
  }
}