import 'package:material_ui/material_ui.dart';

import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SettingsSection(
                  title: 'Notifikasi',
                  icon: Icons.notifications_active_rounded,
                  children: [
                    _SwitchTile(
                      icon: Icons.receipt_long_rounded,
                      title: 'Notifikasi pesanan',
                      subtitle: 'Update status pesanan dan pembayaran',
                      value: state.notificationsEnabled,
                      onChanged: (value) {
                        state.updatePreferences(notificationsEnabled: value);
                      },
                    ),
                    const Divider(indent: 56, endIndent: 14),
                    _SwitchTile(
                      icon: Icons.local_offer_rounded,
                      title: 'Promo & penawaran',
                      subtitle: 'Info diskon dan promo terbaru',
                      value: state.promoNotifications,
                      enabled: state.notificationsEnabled,
                      onChanged: (value) {
                        state.updatePreferences(promoNotifications: value);
                      },
                    ),
                    const Divider(indent: 56, endIndent: 14),
                    _SwitchTile(
                      icon: Icons.volume_up_rounded,
                      title: 'Suara aplikasi',
                      subtitle: 'Efek suara saat konfirmasi pesanan',
                      value: state.soundEnabled,
                      onChanged: (value) {
                        state.updatePreferences(soundEnabled: value);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SettingsSection(
                  title: 'Preferensi',
                  icon: Icons.tune_rounded,
                  children: [
                    const _InfoTile(
                      icon: Icons.language_rounded,
                      title: 'Bahasa',
                      value: 'Indonesia',
                    ),
                    const Divider(indent: 56, endIndent: 14),
                    const _InfoTile(
                      icon: Icons.payments_rounded,
                      title: 'Mata uang',
                      value: 'IDR (Rupiah)',
                    ),
                    const Divider(indent: 56, endIndent: 14),
                    const _InfoTile(
                      icon: Icons.phone_android_rounded,
                      title: 'Versi aplikasi',
                      value: '1.0.0',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _SettingsSection(
                  title: 'Data & Privasi',
                  icon: Icons.privacy_tip_rounded,
                  children: [
                    _ActionTile(
                      icon: Icons.cleaning_services_rounded,
                      title: 'Bersihkan cache',
                      subtitle: 'Hapus data sementara aplikasi',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Cache berhasil dibersihkan'),
                          ),
                        );
                      },
                    ),
                    const Divider(indent: 56, endIndent: 14),
                    _ActionTile(
                      icon: Icons.policy_rounded,
                      title: 'Kebijakan privasi',
                      subtitle: 'Baca bagaimana data kamu digunakan',
                      onTap: () {
                        showDialog<void>(
                          context: context,
                          builder: (dialogContext) {
                            return AlertDialog(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                              title: const Text('Kebijakan Privasi'),
                              content: const Text(
                                'BikeRent versi demo menyimpan seluruh data pesanan dan profil hanya di memori perangkat selama aplikasi berjalan. Tidak ada data yang dikirim ke server.',
                                style: TextStyle(fontSize: 13, height: 1.5),
                              ),
                              actions: [
                                FilledButton(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  child: const Text('Mengerti'),
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                const Center(
                  child: Text(
                    'Pengaturan berlaku otomatis saat diubah.',
                    style: TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 13, 14, 6),
            child: Row(
              children: [
                Icon(icon, size: 15, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          ...children,
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 8, 10, 8),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: AppColors.primaryDark),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(value: value, onChanged: enabled ? onChanged : null),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: AppColors.textSecondary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: AppColors.textSecondary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
