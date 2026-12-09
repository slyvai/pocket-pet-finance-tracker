import 'package:flutter/material.dart';
import '../theme.dart';

class AppBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onAdd;

  const AppBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 82,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFFD3FFC5),
            ),
            child: Row(
              children: [
                _navItem(Icons.home_rounded, 'Home', 0),
                _navItem(Icons.pets_rounded, 'Pet', 1),
                const Expanded(child: SizedBox()),
                _navItem(Icons.access_time_rounded, 'History', 2),
                _navItem(Icons.person_rounded, 'User', 3),
              ],
            ),
          ),
          Positioned(
            child: GestureDetector(
              onTap: onAdd,
              child: Container(
                width: 65,
                height: 65,
                decoration: const BoxDecoration(
                  color: Color(0xFF64C347),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.add, color: Colors.white, size: 32),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final bool selected = currentIndex == index;
    final color = selected ? Color(0xFF318B16) : Color(0xFF64C347);
    return Expanded(
      child: InkWell(
        onTap: () => onTap(index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 25),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
