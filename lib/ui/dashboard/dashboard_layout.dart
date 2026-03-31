import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../providers/auth_provider.dart';

class DashboardLayout extends StatelessWidget {
  final Widget child;
  const DashboardLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    // Basic responsive check
    final isDesktop = MediaQuery.of(context).size.width >= 800;

    return Scaffold(
      appBar: isDesktop ? null : AppBar(
        title: const Text('La Remedio'),
      ),
      drawer: isDesktop ? null : const _SidebarMenu(),
      body: Row(
        children: [
          if (isDesktop) const SizedBox(
            width: 250,
            child: _SidebarMenu(),
          ),
          if (isDesktop) const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _SidebarMenu extends StatelessWidget {
  const _SidebarMenu();

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return Drawer(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      elevation: 0,
      shape: const RoundedRectangleBorder(),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset('assets/images/appIcon.jpeg', width: 40, height: 40),
                ),
                const SizedBox(width: 12),
                Text(
                  'La Remedio',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          _NavItem(
            icon: Icons.business,
            label: 'Profile',
            isSelected: location.startsWith('/dashboard/profile'),
            onTap: () => context.go('/dashboard/profile'),
          ),
          _NavItem(
            icon: Icons.store,
            label: 'Outlets',
            isSelected: location.startsWith('/dashboard/outlets'),
            onTap: () => context.go('/dashboard/outlets'),
          ),
          _NavItem(
            icon: Icons.image,
            label: 'Images',
            isSelected: location.startsWith('/dashboard/images'),
            onTap: () => context.go('/dashboard/images'),
          ),
          _NavItem(
            icon: Icons.list_alt,
            label: 'Services',
            isSelected: location.startsWith('/dashboard/services'),
            onTap: () => context.go('/dashboard/services'),
          ),
          _NavItem(
            icon: Icons.calendar_month,
            label: 'Schedules',
            isSelected: location.startsWith('/dashboard/schedule'),
            onTap: () => context.go('/dashboard/schedule'),
          ),
          const Spacer(),
          const Divider(),
          _NavItem(
            icon: Icons.logout,
            label: 'Logout',
            isSelected: false,
            onTap: () {
              context.read<AuthProvider>().logout();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isSelected ? theme.colorScheme.primary : theme.colorScheme.secondary;
    
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        label,
        style: theme.textTheme.bodyLarge?.copyWith(
          color: color,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
      selected: isSelected,
      selectedTileColor: theme.colorScheme.primary.withAlpha(20), // using withAlpha instead of withOpacity
      onTap: () {
        if (Scaffold.of(context).isDrawerOpen) {
          Navigator.pop(context); // Close drawer on mobile
        }
        onTap();
      },
    );
  }
}
