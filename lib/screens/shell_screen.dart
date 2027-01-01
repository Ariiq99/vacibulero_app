import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';

class ShellScreen extends StatelessWidget {
  final StatefulNavigationShell shell;
  const ShellScreen({super.key, required this.shell});

  Widget _item(BuildContext context, IconData icon, String label, int index) {
    final active = shell.currentIndex == index;
    final color = active ? context.c.pri : context.c.mute;
    return Expanded(
      child: InkWell(
        onTap: () => shell.goBranch(index, initialLocation: index == shell.currentIndex),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color),
              Text(label, style: TextStyle(color: color, fontSize: 10.5, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: shell,
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/add'),
        backgroundColor: context.c.acc,
        foregroundColor: Color(0xFF3A2415),
        shape: CircleBorder(),
        child: Icon(Icons.add, size: 30),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        color: context.c.card,
        shape: CircularNotchedRectangle(),
        notchMargin: 6,
        padding: EdgeInsets.zero,
        child: Row(
          children: [
            _item(context, Icons.home_outlined, 'Home', 0),
            _item(context, Icons.menu_book_outlined, 'Treasury', 1),
            SizedBox(width: 64),
            _item(context, Icons.explore_outlined, 'Explore', 2),
            _item(context, Icons.person_outline, 'Profile', 3),
          ],
        ),
      ),
    );
  }
}
