import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/material.dart';

class SmartBottomNav extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;

  const SmartBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = Color(0xFF27634A);

    return Container(
      height: 64,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey[200]!, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Symbols.home,
            label: 'Home',
            selected: selectedIndex == 0,
            onTap: () => onTabSelected(0),
            color: activeColor,
          ),
          _NavItem(
            icon: Symbols.forum,
            label: 'Forum',
            selected: selectedIndex == 1,
            onTap: () => onTabSelected(1),
            color: activeColor,
          ),
          const SizedBox(width: 56),
          _NavItem(
            icon: Symbols.event_note,
            label: 'Log',
            selected: selectedIndex == 2,
            onTap: () => onTabSelected(2),
            color: activeColor,
          ),
          _NavItem(
            icon: Symbols.person,
            label: 'Profile',
            selected: selectedIndex == 3,
            onTap: () => onTabSelected(3),
            color: activeColor,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color color;
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 56,
        height: 64,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 24, // For 20px optical size, set to 20 if you want
              weight: 100, // Thin (100)
              fill: 0, // Outlined, not filled
              grade: 200, // Medium grade
              opticalSize: 20, // 20px optical size
              color: selected ? color : Colors.grey,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: selected ? color : Colors.grey,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                fontSize: 12.5,
                fontFamily: 'Roboto',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
