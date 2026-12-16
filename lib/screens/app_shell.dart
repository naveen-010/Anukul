import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../navigation.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'demo_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({this.initialIndex = 0, super.key});

  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex == 1 ? 0 : widget.initialIndex;
  }

  void _select(int index) {
    HapticFeedback.selectionClick();
    if (index == 1) {
      Navigator.push(context, appRoute(const VideoSourceScreen()));
      return;
    }
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final screens = <Widget>[
      HomeScreen(onProgress: () => _select(2)),
      const SizedBox.shrink(),
      const ProgressScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      extendBody: true,
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: _AppNavigationBar(
        index: _index,
        onSelect: _select,
      ),
    );
  }
}

class _AppNavigationBar extends StatelessWidget {
  const _AppNavigationBar({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    const items = <({String label, IconData icon, IconData activeIcon})>[
      (
        label: 'Home',
        icon: Icons.home_outlined,
        activeIcon: Icons.home_rounded
      ),
      (
        label: 'Analyze',
        icon: Icons.center_focus_weak_outlined,
        activeIcon: Icons.center_focus_strong_rounded,
      ),
      (
        label: 'Progress',
        icon: Icons.show_chart_rounded,
        activeIcon: Icons.stacked_line_chart_rounded,
      ),
      (
        label: 'Profile',
        icon: Icons.person_outline_rounded,
        activeIcon: Icons.person_rounded,
      ),
    ];

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        height: 72,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.paper.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: Colors.white.withValues(alpha: 0.7)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A123B31),
              blurRadius: 30,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: List.generate(items.length, (i) {
            final item = items[i];
            final selected = index == i && i != 1;
            return Expanded(
              child: Semantics(
                selected: selected,
                label: '${item.label} tab',
                button: true,
                child: InkWell(
                  onTap: () => onSelect(i),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.sageSoft : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          selected ? item.activeIcon : item.icon,
                          color:
                              selected ? AppColors.forest : AppColors.inkMuted,
                          size: 23,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: context.text.bodySmall?.copyWith(
                            color: selected
                                ? AppColors.forest
                                : AppColors.inkMuted,
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
