import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/auth_viewmodel.dart';
import '../viewmodels/menu_viewmodel.dart';
import 'home_screen.dart';
import 'setup_screen.dart';
import 'about_us_screen.dart';
import 'build_project_screen.dart';
import 'presentation_screen.dart';
import 'settings_screen.dart';

class MainScreen extends StatefulWidget {
  @override
  _MainScreenState createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  bool _sidebarCollapsed = false;

  final List<List<String>> _subItems = [
    ['Dashboard', 'Profile'], // Home
    ['General', 'Advanced'], // Setup
    ['Team', 'Contact'], // About Us
    ['New Project', 'Existing'], // Build Project
    ['Slides', 'Templates'], // Presentation
    ['Account', 'Preferences'], // Settings
  ];

  @override
  Widget build(BuildContext context) {
    final menu = Provider.of<MenuViewModel>(context);
    final auth = Provider.of<AuthViewModel>(context, listen: false);
    Widget body = _getBody(menu.selectedIndex);

    return Scaffold(
      appBar: AppBar(
        title: Text('App'),
        leading: MediaQuery.of(context).size.width <= 600
            ? Builder(
                builder: (context) => IconButton(
                  icon: Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              )
            : null,
        actions: MediaQuery.of(context).size.width > 600
            ? [
                IconButton(
                  icon: Icon(_sidebarCollapsed ? Icons.menu : Icons.menu_open),
                  onPressed: () {
                    setState(() {
                      _sidebarCollapsed = !_sidebarCollapsed;
                    });
                  },
                ),
              ]
            : null,
      ),
      drawer: MediaQuery.of(context).size.width <= 600
          ? _buildDrawer(context, menu, auth)
          : null,
      body: MediaQuery.of(context).size.width > 600
          ? Row(
              children: [
                _buildSidebar(context, menu, auth, _sidebarCollapsed),
                Expanded(child: body),
              ],
            )
          : body,
    );
  }

  Widget _buildSidebar(
    BuildContext context,
    MenuViewModel menu,
    AuthViewModel auth,
    bool isCollapsed,
  ) {
    return Container(
      width: isCollapsed ? 60 : 200,
      color: Theme.of(context).colorScheme.surface,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                _menuItem(context, 0, 'Home', Icons.home, menu, isCollapsed),
                _menuItem(
                  context,
                  1,
                  'Setup',
                  Icons.settings,
                  menu,
                  isCollapsed,
                ),
                _menuItem(
                  context,
                  2,
                  'About Us',
                  Icons.info,
                  menu,
                  isCollapsed,
                ),
                _menuItem(
                  context,
                  3,
                  'Build Project',
                  Icons.build,
                  menu,
                  isCollapsed,
                ),
                _menuItem(
                  context,
                  4,
                  'Presentation',
                  Icons.slideshow,
                  menu,
                  isCollapsed,
                ),
                _menuItem(
                  context,
                  5,
                  'Settings',
                  Icons.settings_applications,
                  menu,
                  isCollapsed,
                ),
              ],
            ),
          ),
          Divider(),
          _logoutItem(context, auth, isCollapsed),
        ],
      ),
    );
  }

  Widget _buildDrawer(
    BuildContext context,
    MenuViewModel menu,
    AuthViewModel auth,
  ) {
    return Drawer(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                _menuItem(context, 0, 'Home', Icons.home, menu, false),
                _menuItem(context, 1, 'Setup', Icons.settings, menu, false),
                _menuItem(context, 2, 'About Us', Icons.info, menu, false),
                _menuItem(
                  context,
                  3,
                  'Build Project',
                  Icons.build,
                  menu,
                  false,
                ),
                _menuItem(
                  context,
                  4,
                  'Presentation',
                  Icons.slideshow,
                  menu,
                  false,
                ),
                _menuItem(
                  context,
                  5,
                  'Settings',
                  Icons.settings_applications,
                  menu,
                  false,
                ),
              ],
            ),
          ),
          Divider(),
          _logoutItem(context, auth, false),
        ],
      ),
    );
  }

  Widget _logoutItem(
    BuildContext context,
    AuthViewModel auth,
    bool isCollapsed,
  ) {
    Widget item = ListTile(
      leading: Icon(Icons.logout),
      title: isCollapsed ? null : Text('Logout'),
      onTap: () => auth.logout(),
    );
    return isCollapsed ? Tooltip(message: 'Logout', child: item) : item;
  }

  Widget _menuItem(
    BuildContext context,
    int index,
    String title,
    IconData icon,
    MenuViewModel menu,
    bool isCollapsed,
  ) {
    if (isCollapsed) {
      Widget item = ListTile(
        leading: Icon(icon),
        title: null,
        selected: menu.selectedIndex == index,
        onTap: () {
          menu.selectIndex(index);
          if (MediaQuery.of(context).size.width <= 600) {
            Navigator.of(context).pop(); // close drawer
          }
        },
      );
      return Tooltip(message: title, child: item);
    } else {
      return ExpansionTile(
        leading: Icon(icon),
        title: Text(title),
        initiallyExpanded: menu.selectedIndex == index,
        onExpansionChanged: (expanded) {
          if (expanded) {
            menu.selectIndex(index);
          }
        },
        children: _subItems[index].asMap().entries.map((entry) {
          int subIndex = entry.key;
          String subItem = entry.value;
          return ListTile(
            title: Text(subItem),
            onTap: () {
              menu.selectSubIndex(subIndex);
              if (MediaQuery.of(context).size.width <= 600) {
                Navigator.of(context).pop(); // close drawer
              }
            },
          );
        }).toList(),
      );
    }
  }

  Widget _getBody(int index) {
    final menu = Provider.of<MenuViewModel>(context, listen: false);
    if (menu.selectedSubIndex != -1) {
      String mainTitle = [
        'Home',
        'Setup',
        'About Us',
        'Build Project',
        'Presentation',
        'Settings',
      ][index];
      String subTitle = _subItems[index][menu.selectedSubIndex];
      return Center(
        child: Text(
          '$mainTitle > $subTitle Screen',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      );
    }
    switch (index) {
      case 0:
        return HomeScreen();
      case 1:
        return SetupScreen();
      case 2:
        return AboutUsScreen();
      case 3:
        return BuildProjectScreen();
      case 4:
        return PresentationScreen();
      case 5:
        return SettingsScreen();
      default:
        return HomeScreen();
    }
  }
}
