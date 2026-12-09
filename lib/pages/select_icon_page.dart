import 'package:flutter/material.dart';

import '../utils/goal_ui.dart';
import 'app_ui.dart';

/// Pops with the chosen icon key (String).
class SelectIconPage extends StatelessWidget {
  final int userId;
  final String selectedKey;
  const SelectIconPage({
    super.key,
    required this.userId,
    required this.selectedKey,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAppBg,
      appBar: appTopBar(context, 'Select an Icon'),
      bottomNavigationBar: MainBottomNav(userId: userId, currentIndex: 0),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          for (final entry in goalIconCategories.entries) ...[
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 10),
              child: Text(
                entry.key,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: kGoalDark,
                ),
              ),
            ),
            GridView.count(
              crossAxisCount: 3,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.15,
              children: entry.value.map((o) => _tile(context, o)).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, GoalIconOption o) {
    final selected = o.key == selectedKey;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => Navigator.pop(context, o.key),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? kGoalLight : Colors.white,
          border: Border.all(color: kGoalPrimary),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(o.icon, size: 28, color: kGoalPrimary),
            const SizedBox(height: 4),
            Text(
              o.label,
              style: const TextStyle(fontSize: 9, color: kGoalDark),
            ),
          ],
        ),
      ),
    );
  }
}
