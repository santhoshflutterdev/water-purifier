import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_data_provider.dart';
import '../../widgets/navbar/admin_navbar.dart';
import '../../widgets/sidebar/admin_sidebar.dart';

class AdminShell extends StatefulWidget {
  final String currentRoute;
  final String title;
  final Widget child;

  const AdminShell({
    super.key,
    required this.currentRoute,
    required this.title,
    required this.child,
  });

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool _extended = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminDataProvider>().startListening();
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    return Scaffold(
      key: _scaffoldKey,
      drawer: isDesktop
          ? null
          : Drawer(
              child: ListView(
                children: [
                  const DrawerHeader(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(Icons.water_drop_rounded,
                            size: 36, color: Color(0xFF0284C7)),
                        SizedBox(height: 8),
                        Text('AquaPure Admin',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                  ...adminNavItems.map((item) => ListTile(
                        leading: Icon(item.icon),
                        title: Text(item.label),
                        selected: widget.currentRoute.startsWith(item.route),
                        onTap: () {
                          Navigator.of(context).pop();
                          context.go(item.route);
                        },
                      )),
                ],
              ),
            ),
      body: Row(
        children: [
          if (isDesktop)
            AdminSidebar(
              currentRoute: widget.currentRoute,
              extended: _extended,
              onToggle: () => setState(() => _extended = !_extended),
            ),
          if (isDesktop) const VerticalDivider(width: 1),
          Expanded(
            child: Column(
              children: [
                AdminNavbar(
                  title: widget.title,
                  showMenuButton: !isDesktop,
                  onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
                ),
                const Divider(height: 1),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
