import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import '../config/app_theme.dart';
import 'home/home_page.dart';
import 'agents/agents_page.dart';
import 'pay/pay_page.dart';
import 'banks/banks_page.dart';
import 'settings/settings_page.dart';
import 'profile/profile_page.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;
  bool _showProfilePage = false;

  Widget _getPage(int index) {
    switch (index) {
      case 0:
        return const HomePageContent();
      case 1:
        return const AgentsPage(key: ValueKey('agents_page'));
      case 2:
        return const PayPage();
      case 3:
        return const BanksPage();
      case 4:
        return const SettingsPage();
      default:
        return const HomePageContent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isLargeScreen = screenWidth > 600; // Show iPhone case on screens wider than 600px

    final scaffold = Scaffold(
            appBar: AppBar(
              leading: _showProfilePage
                ? IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () {
                      setState(() {
                        _showProfilePage = false;
                      });
                    },
                  )
                : null,
              title: Row(
                children: [
                  if (!_showProfilePage) ...[
                    Image.asset(
                      'assets/logos/riff_favicon.png',
                      height: 28,
                      width: 28,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Text(_showProfilePage ? 'Profile' : 'Riff'),
                ],
              ),
              actions: [
                if (!_showProfilePage)
                  IconButton(
                    icon: const Icon(Icons.person, size: 24),
                    onPressed: () {
                      setState(() {
                        _showProfilePage = true;
                      });
                    },
                  ),
                const SizedBox(width: 8),
              ],
            ),
            body: _showProfilePage
              ? const ProfilePageContent()
              : _getPage(_currentIndex),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
              ),
              child: BottomNavigationBar(
                currentIndex: _currentIndex,
                onTap: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                type: BottomNavigationBarType.fixed,
                backgroundColor: AppTheme.primaryWhite,
                selectedItemColor: AppTheme.primaryBlack,
                unselectedItemColor: AppTheme.textGray,
                selectedFontSize: 12,
                unselectedFontSize: 12,
                showSelectedLabels: true,
                showUnselectedLabels: true,
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home),
                    activeIcon: Icon(Icons.home),
                    label: 'Home',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.psychology),
                    activeIcon: Icon(Icons.psychology),
                    label: 'Agent',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.payments),
                    activeIcon: Icon(Icons.payments),
                    label: 'Pay',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.account_balance),
                    activeIcon: Icon(Icons.account_balance),
                    label: 'Banks',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.settings),
                    activeIcon: Icon(Icons.settings),
                    label: 'Settings',
                  ),
                ],
              ),
            ),
    );

    // On large screens, wrap in iPhone case. On mobile, show directly.
    if (isLargeScreen) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 428,  // iPhone 14 Pro Max width
            maxHeight: 926, // iPhone 14 Pro Max height
          ),
          decoration: BoxDecoration(
            border: Border.all(
              color: Colors.black,
              width: 12,
            ),
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(38),
            child: scaffold,
          ),
        ),
      );
    }

    // On small screens (mobile), return scaffold directly
    return scaffold;
  }
}
