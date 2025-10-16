// TabsScreen.dart
import 'package:flutter/material.dart';
import 'lab_task/lab_task_tab.dart';
import 'user.dart';
import './report.dart';
import 'settings.dart';
import 'dashboard.dart';

class TabsScreen extends StatefulWidget {
  final int roleId; // 1: Sampler, 2: Analyst, 3: Superintendent, 4: Admin, 5: User, 6: Manager

  const TabsScreen({super.key, required this.roleId});

  @override
  _TabsScreenState createState() => _TabsScreenState();
}

class _TabsScreenState extends State<TabsScreen> with TickerProviderStateMixin {
  int _currentIndex = 2;

  late final List<Widget> _allTabs;

  @override
  void initState() {
    super.initState();
    _allTabs = [
      const ReportScreen(), // langsung pakai ReportScreen
      LabTaskTab(roleId: widget.roleId),
      const DashboardTab(), 
      const UsersTabPlaceholder(), // placeholder untuk navigasi ke UserScreen
      const SettingsScreen(),
    ];
  }

  // Role-based tabs
  // Role-based tabs
List<Widget> get _tabsForRole {
  switch (widget.roleId) {
    case 1: // Sampler
      return [_allTabs[0], _allTabs[1], _allTabs[2], _allTabs[4]];
    case 2: // Analyst
      return [_allTabs[0], _allTabs[1], _allTabs[2], _allTabs[4]];
    case 3: // Superintendent
    return [_allTabs[0], _allTabs[1], _allTabs[2], _allTabs[4]]; 
    case 6: // Manager
      return [_allTabs[0], _allTabs[1], _allTabs[2], _allTabs[4]]; 
      // Reports, LabTask, Dashboard, Settings
    case 4: // Admin
      return _allTabs; // semua tab
    case 5: // User
    default:
      return [_allTabs[2], _allTabs[0], _allTabs[4]]; 
      // Dashboard, Reports, Settings
  }
}

List<BottomNavigationBarItem> get _navItems {
  switch (widget.roleId) {
    case 1:
    case 2:
    case 3:
    case 6:
      return [
        const BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Reports'),
        const BottomNavigationBarItem(icon: Icon(Icons.science), label: 'Lab Task'),
        const BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
        const BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ];
    case 4: // Admin
      return [
        const BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Reports'),
        const BottomNavigationBarItem(icon: Icon(Icons.science), label: 'Lab Task'),
        const BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
        const BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Users'),
        const BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ];
    case 5:
    default:
      return [
        const BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
        const BottomNavigationBarItem(icon: Icon(Icons.task), label: 'Reports'),
        const BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Settings'),
      ];
  }
}


  final Color activeColor = const Color(0xFF2E7D32);
  final Color inactiveColor = Colors.grey;

  @override
  Widget build(BuildContext context) {
    // Ambil tab yang sesuai role
    Widget currentTab = _tabsForRole[_currentIndex];

    // Admin klik Users, tampilkan UserScreen
    if (widget.roleId == 4 && _currentIndex == 3) {
      currentTab = const UserScreen();
    }

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: currentTab,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: activeColor,
        unselectedItemColor: inactiveColor,
        items: _navItems.map((item) {
          int index = _navItems.indexOf(item);
          return BottomNavigationBarItem(
            icon: AnimatedScale(
              scale: _currentIndex == index ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: item.icon,
            ),
            label: item.label,
          );
        }).toList(),
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
      ),
    );
  }
}

// -------------------- Tabs lain --------------------

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});
  @override
  Widget build(BuildContext context) {
    // Panggil DashboardScreen asli
    return DashboardScreen();
  }
}

// Placeholder untuk Users tab (diganti langsung dengan UserScreen kalau admin)
class UsersTabPlaceholder extends StatelessWidget {
  const UsersTabPlaceholder({super.key});
  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});
  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Settings Tab'));
  }
}