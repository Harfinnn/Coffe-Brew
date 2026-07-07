import 'dart:ui';
import 'package:flutter/material.dart';

import 'brew_calculator_page.dart';
import 'brew_history_page.dart';
import 'dashboard_page.dart';
import 'recipes_page.dart';
import 'statistics_page.dart';

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int currentIndex = 0;

  final pages = const [
    DashboardPage(),
    RecipesPage(),
    BrewCalculatorPage(),
    BrewHistoryPage(),
    StatisticsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D0D),
      extendBody: true,
      body: pages[currentIndex],
      bottomNavigationBar: _FloatingNavBar(
        currentIndex: currentIndex,
        onTap: (i) => setState(() => currentIndex = i),
      ),
    );
  }
}

class _FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _FloatingNavBar({required this.currentIndex, required this.onTap});

  static const _items = [
    (icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
    (icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book_rounded),
    (icon: Icons.calculate_outlined, activeIcon: Icons.calculate_rounded),
    (icon: Icons.history_outlined, activeIcon: Icons.history_rounded),
    (icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart_rounded),
  ];

  static const _brown = Color(0xFFC69B6D);
  static const _inactive = Color(0xFFA0A0A0);

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Padding(
      padding: EdgeInsets.only(left: 18, right: 18, bottom: bottomPadding + 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A).withValues(alpha: .82),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: Colors.white.withValues(alpha: .08),
                width: .8,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .35),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_items.length, (i) {
                final item = _items[i];
                final isActive = currentIndex == i;

                return GestureDetector(
                  onTap: () => onTap(i),
                  behavior: HitTestBehavior.opaque,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    width: 50,
                    height: 40,
                    transform: isActive
                        ? (Matrix4.identity()..translate(0.0, -2.0))
                        : Matrix4.identity(),
                    decoration: BoxDecoration(
                      color: isActive ? _brown : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: isActive
                          ? [
                              BoxShadow(
                                color: _brown.withValues(alpha: .28),
                                blurRadius: 14,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: AnimatedScale(
                      duration: const Duration(milliseconds: 220),
                      scale: isActive ? 1.08 : 1.0,
                      child: Icon(
                        isActive ? item.activeIcon : item.icon,
                        size: isActive ? 24 : 22,
                        color: isActive ? const Color(0xFF1A0F00) : _inactive,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
