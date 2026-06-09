import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class MainShell extends StatelessWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isEnterprise = auth.user?.isEnterprise ?? false;

    final items = <BottomNavigationBarItem>[
      const BottomNavigationBarItem(
        icon: Icon(Icons.science_outlined),
        activeIcon: Icon(Icons.science),
        label: 'Scan',
      ),
      if (isEnterprise)
        const BottomNavigationBarItem(
          icon: Icon(Icons.chat_bubble_outline),
          activeIcon: Icon(Icons.chat_bubble),
          label: 'Chat',
        ),
      const BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        activeIcon: Icon(Icons.person),
        label: 'Profile',
      ),
      BottomNavigationBarItem(
        icon: Icon(
          isEnterprise
              ? Icons.workspace_premium
              : Icons.workspace_premium_outlined,
        ),
        activeIcon: const Icon(Icons.workspace_premium),
        label: isEnterprise ? 'Pro' : 'Upgrade',
      ),
    ];

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 14,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _calculateIndex(context, isEnterprise),
          selectedItemColor: Colors.deepPurple,
          unselectedItemColor: Colors.grey,
          backgroundColor: Colors.white,
          type: BottomNavigationBarType.fixed,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
          onTap: (index) {
            if (isEnterprise) {
              switch (index) {
                case 0:
                  context.go('/scan');
                  break;
                case 1:
                  context.go('/chat');
                  break;
                case 2:
                  context.go('/profile');
                  break;
                case 3:
                  context.go('/upgrade');
                  break;
              }
            } else {
              switch (index) {
                case 0:
                  context.go('/scan');
                  break;
                case 1:
                  context.go('/profile');
                  break;
                case 2:
                  context.go('/upgrade');
                  break;
              }
            }
          },
          items: items,
        ),
      ),
    );
  }

  int _calculateIndex(BuildContext context, bool isEnterprise) {
    final location = GoRouterState.of(context).uri.toString();

    if (location.startsWith('/scan')) return 0;

    if (isEnterprise) {
      if (location.startsWith('/chat')) return 1;
      if (location.startsWith('/profile')) return 2;
      if (location.startsWith('/upgrade')) return 3;
    } else {
      if (location.startsWith('/profile')) return 1;
      if (location.startsWith('/upgrade')) return 2;
    }

    return 0;
  }
}