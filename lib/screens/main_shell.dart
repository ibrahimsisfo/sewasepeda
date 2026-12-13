import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import 'about_screen.dart';
import 'bike_list_screen.dart';
import 'favorites_screen.dart';
import 'help_screen.dart';
import 'home_screen.dart';
import 'notifications_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const _titles = [
    'Beranda',
    'Daftar Sepeda',
    'Favorit',
    'Pesanan Saya',
    'Profil',
  ];

  Future<void> _confirmLogout(BuildContext context, AppState state) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text('Keluar dari BikeRent?'),
          content: const Text(
            'Kamu dapat masuk kembali kapan saja dengan akun yang sama.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
                minimumSize: const Size(0, 44),
              ),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      state.logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      drawer: _AppDrawer(
        state: state,
        onSelectTab: (index) {
          Navigator.of(context).pop();
          state.setActiveTab(index);
        },
        onOpenPage: (builder) {
          Navigator.of(context).pop();
          Navigator.of(context).push(MaterialPageRoute<void>(builder: builder));
        },
        onLogout: () {
          Navigator.of(context).pop();
          _confirmLogout(context, state);
        },
      ),
      appBar: AppBar(
        toolbarHeight: 66,
        title: state.activeTab == 0
            ? const AppLogo(size: 34)
            : Text(_titles[state.activeTab]),
        actions: [
          _NotificationAction(
            unreadCount: state.unreadNotifications,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const NotificationsScreen(),
                ),
              );
            },
          ),
          const SizedBox(width: 4),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: () => state.setActiveTab(4),
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primary, AppColors.primaryDark],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                  boxShadow: AppColors.cardShadow,
                ),
                alignment: Alignment.center,
                child: Text(
                  state.user.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: state.activeTab,
        children: const [
          HomeScreen(),
          BikeListScreen(),
          FavoritesScreen(),
          OrdersScreen(),
          ProfileScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: state.activeTab,
        onDestinationSelected: state.setActiveTab,
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          const NavigationDestination(
            icon: Icon(Icons.pedal_bike_outlined),
            selectedIcon: Icon(Icons.pedal_bike_rounded),
            label: 'Sepeda',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: state.favoritesCount > 0,
              label: Text('${state.favoritesCount}'),
              child: const Icon(Icons.favorite_border_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: state.favoritesCount > 0,
              label: Text('${state.favoritesCount}'),
              child: const Icon(Icons.favorite_rounded),
            ),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: state.waitingBookings.isNotEmpty,
              label: Text('${state.waitingBookings.length}'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: state.waitingBookings.isNotEmpty,
              label: Text('${state.waitingBookings.length}'),
              child: const Icon(Icons.receipt_long_rounded),
            ),
            label: 'Pesanan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _NotificationAction extends StatelessWidget {
  const _NotificationAction({required this.unreadCount, required this.onTap});

  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        IconButton(
          onPressed: onTap,
          icon: const Icon(Icons.notifications_none_rounded, size: 25),
          tooltip: 'Notifikasi',
        ),
        if (unreadCount > 0)
          Positioned(
            top: 9,
            right: 9,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.background, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}

class _AppDrawer extends StatelessWidget {
  const _AppDrawer({
    required this.state,
    required this.onSelectTab,
    required this.onOpenPage,
    required this.onLogout,
  });

  final AppState state;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<WidgetBuilder> onOpenPage;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 306,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.primaryDark, AppColors.primary],
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const AppLogo(
                      size: 30,
                      textColor: Colors.white,
                      subtitle: 'Ride. Repeat.',
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.4),
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            state.user.initials,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                state.user.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                state.user.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.75),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                children: [
                  const _DrawerLabel('MENU UTAMA'),
                  _DrawerItem(
                    icon: Icons.home_rounded,
                    label: 'Beranda',
                    selected: state.activeTab == 0,
                    onTap: () => onSelectTab(0),
                  ),
                  _DrawerItem(
                    icon: Icons.pedal_bike_rounded,
                    label: 'Daftar Sepeda',
                    selected: state.activeTab == 1,
                    onTap: () => onSelectTab(1),
                  ),
                  _DrawerItem(
                    icon: Icons.favorite_rounded,
                    label: 'Favorit',
                    selected: state.activeTab == 2,
                    badge: state.favoritesCount,
                    onTap: () => onSelectTab(2),
                  ),
                  _DrawerItem(
                    icon: Icons.receipt_long_rounded,
                    label: 'Pesanan Saya',
                    selected: state.activeTab == 3,
                    badge: state.waitingBookings.length,
                    onTap: () => onSelectTab(3),
                  ),
                  _DrawerItem(
                    icon: Icons.person_rounded,
                    label: 'Profil',
                    selected: state.activeTab == 4,
                    onTap: () => onSelectTab(4),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    child: Divider(),
                  ),
                  const _DrawerLabel('LAINNYA'),
                  _DrawerItem(
                    icon: Icons.settings_rounded,
                    label: 'Pengaturan',
                    onTap: () => onOpenPage((_) => const SettingsScreen()),
                  ),
                  _DrawerItem(
                    icon: Icons.help_rounded,
                    label: 'Bantuan',
                    onTap: () => onOpenPage((_) => const HelpScreen()),
                  ),
                  _DrawerItem(
                    icon: Icons.info_rounded,
                    label: 'Tentang Aplikasi',
                    onTap: () => onOpenPage((_) => const AboutScreen()),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(
                children: [
                  _DrawerItem(
                    icon: Icons.logout_rounded,
                    label: 'Keluar',
                    danger: true,
                    onTap: onLogout,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'BikeRent v1.0.0',
                    style: TextStyle(
                      color: AppColors.textSecondary.withValues(alpha: 0.7),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerLabel extends StatelessWidget {
  const _DrawerLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.badge = 0,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final int badge;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final color = danger
        ? AppColors.danger
        : (selected ? AppColors.primaryDark : AppColors.textPrimary);
    return ListTile(
      onTap: onTap,
      dense: true,
      visualDensity: const VisualDensity(vertical: 1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      tileColor: selected ? AppColors.primaryLight : Colors.transparent,
      leading: Icon(
        icon,
        size: 20,
        color: danger
            ? AppColors.danger
            : (selected ? AppColors.primaryDark : AppColors.textSecondary),
      ),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          color: color,
        ),
      ),
      trailing: badge > 0
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: danger ? AppColors.danger : AppColors.primary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '$badge',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : null,
    );
  }
}
