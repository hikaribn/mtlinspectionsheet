import 'package:flutter/material.dart';

class AppNavBar extends StatelessWidget {
  const AppNavBar({
    super.key,
    required this.currentIndex,
    required this.onHomeTap,
    required this.onOverviewTap,
    required this.onDetailTap,
    required this.onListTap,
  });

  final int currentIndex;
  final VoidCallback onHomeTap;
  final VoidCallback onOverviewTap;
  final VoidCallback onDetailTap;
  final VoidCallback onListTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Color(0x140B4DA2),
            blurRadius: 18,
            offset: Offset(0, -6),
          ),
        ],
      ),
      child: Row(
        children: [
          _NavButton(
            icon: Icons.home_rounded,
            label: 'ホーム',
            selected: currentIndex == 0,
            onTap: onHomeTap,
          ),
          _NavButton(
            icon: Icons.assignment_rounded,
            label: '概要',
            selected: currentIndex == 1,
            onTap: onOverviewTap,
          ),
          _NavButton(
            icon: Icons.edit_note_rounded,
            label: '明細',
            selected: currentIndex == 2,
            onTap: onDetailTap,
          ),
          _NavButton(
            icon: Icons.list_alt_rounded,
            label: '一覧',
            selected: currentIndex == 3,
            onTap: onListTap,
          ),
        ],
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? const Color(0xFF1264C8)
        : const Color(0xFF64748B);

    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: selected ? null : onTap,
          child: Container(
            height: 46,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFE7F2FF) : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 19, color: foreground),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground,
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
