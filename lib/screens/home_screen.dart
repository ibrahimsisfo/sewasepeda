import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/bike_data.dart';
import '../data/promo_data.dart';
import '../models/bike.dart';
import '../models/promo.dart';
import '../state/app_state.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import '../widgets/bike_card.dart';
import '../widgets/promo_carousel.dart';
import '../widgets/section_header.dart';
import 'bike_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch(AppState state) {
    FocusScope.of(context).unfocus();
    state.setCategoryFilter(null);
    state.setQuery(_searchController.text.trim());
    state.setActiveTab(1);
  }

  void _openCategory(AppState state, BikeCategory category) {
    state.setQuery('');
    _searchController.clear();
    state.setCategoryFilter(category);
    state.setActiveTab(1);
  }

  void _openBike(Bike bike) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BikeDetailScreen(bike: bike)),
    );
  }

  Future<void> _copyCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kode promo $code berhasil disalin')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final popular = bikeCatalog.where((bike) => bike.popular).toList();
    final firstName = state.user.name.split(' ').first;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1040),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  'Halo, $firstName',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.waving_hand_rounded,
                                size: 20,
                                color: AppColors.amber,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Mau gowes ke mana hari ini?',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 3),
                          Text(
                            'Jakarta',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => _submitSearch(state),
                  onTapOutside: (_) => FocusScope.of(context).unfocus(),
                  decoration: InputDecoration(
                    hintText: 'Cari sepeda, kategori, atau tipe...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Material(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => _submitSearch(state),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                PromoCarousel(
                  onPromoTap: (_) {
                    state.setCategoryFilter(null);
                    state.setActiveTab(1);
                  },
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  title: 'Kategori Sepeda',
                  subtitle: 'Temukan tipe sepeda sesuai gayamu',
                  actionLabel: 'Lihat semua',
                  onAction: () {
                    state.setCategoryFilter(null);
                    state.setActiveTab(1);
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 92,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: BikeCategory.values.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, index) {
                      final category = BikeCategory.values[index];
                      final selected = state.categoryFilter == category;
                      return _CategoryTile(
                        category: category,
                        selected: selected,
                        onTap: () => _openCategory(state, category),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 22),
                SectionHeader(
                  title: 'Rekomendasi Populer',
                  subtitle: 'Sepeda yang paling sering dipesan',
                  actionLabel: 'Lihat semua',
                  onAction: () {
                    state.setCategoryFilter(null);
                    state.setActiveTab(1);
                  },
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 264,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: popular.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final bike = popular[index];
                      return BikeCompactCard(
                        bike: bike,
                        isFavorite: state.isFavorite(bike.id),
                        onFavorite: () => _toggleFavorite(state, bike),
                        onTap: () => _openBike(bike),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Promo & Diskon',
                  subtitle: 'Hemat lebih banyak untuk setiap perjalanan',
                  actionLabel: 'Semua promo',
                  onAction: () {
                    state.setActiveTab(1);
                  },
                ),
                const SizedBox(height: 12),
                _VoucherCard(
                  promo: promoList[0],
                  dark: true,
                  onCopy: () => _copyCode(promoList[0].code),
                ),
                const SizedBox(height: 10),
                _VoucherCard(
                  promo: promoList[2],
                  dark: false,
                  onCopy: () => _copyCode(promoList[2].code),
                ),
                const SizedBox(height: 24),
                const SectionHeader(
                  title: 'Cara Menyewa',
                  subtitle: 'Hanya tiga langkah mudah untuk mulai gowes',
                ),
                const SizedBox(height: 12),
                const _HowToRent(),
                const SizedBox(height: 26),
                Center(
                  child: Column(
                    children: [
                      const AppLogo(
                        size: 30,
                        textColor: AppColors.textSecondary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Bersepeda lebih mudah, kapan saja dan di mana saja.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textSecondary.withValues(alpha: 0.8),
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _toggleFavorite(AppState state, Bike bike) {
    final added = state.toggleFavorite(bike.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added
              ? '${bike.name} ditambahkan ke favorit'
              : '${bike.name} dihapus dari favorit',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final BikeCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 76,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryLight : AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: selected ? AppColors.primary : AppColors.surfaceAlt,
                shape: BoxShape.circle,
              ),
              child: Icon(
                category.icon,
                size: 20,
                color: selected ? Colors.white : AppColors.primaryDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              category.shortLabel,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                color: selected ? AppColors.primaryDark : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoucherCard extends StatelessWidget {
  const _VoucherCard({
    required this.promo,
    required this.dark,
    required this.onCopy,
  });

  final Promo promo;
  final bool dark;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final foreground = dark ? Colors.white : AppColors.textPrimary;
    final secondary = dark
        ? Colors.white.withValues(alpha: 0.75)
        : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: dark
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primaryDeep, AppColors.primaryDark],
              )
            : null,
        color: dark ? null : AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: dark ? null : Border.all(color: AppColors.border),
        boxShadow: dark ? AppColors.softShadow : null,
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: dark
                  ? Colors.white.withValues(alpha: 0.14)
                  : AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              Icons.local_activity_rounded,
              color: dark ? Colors.white : AppColors.primaryDark,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promo.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  promo.validUntil,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: secondary, fontSize: 10.5),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          InkWell(
            onTap: onCopy,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: dark
                    ? Colors.white.withValues(alpha: 0.16)
                    : AppColors.primaryLight,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: dark
                      ? Colors.white.withValues(alpha: 0.3)
                      : AppColors.primarySoft,
                ),
              ),
              child: Column(
                children: [
                  Text(
                    promo.code,
                    style: TextStyle(
                      color: dark ? Colors.white : AppColors.primaryDark,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'SALIN',
                    style: TextStyle(
                      color: dark
                          ? Colors.white.withValues(alpha: 0.7)
                          : AppColors.primaryDark.withValues(alpha: 0.7),
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HowToRent extends StatelessWidget {
  const _HowToRent();

  static const _steps = [
    (
      'Pilih Sepeda',
      'Jelajahi katalog dan temukan sepeda yang paling cocok untukmu.',
      Icons.pedal_bike_rounded,
    ),
    (
      'Tentukan Jadwal',
      'Isi data penyewa, pilih tanggal, durasi, dan lokasi pengambilan.',
      Icons.event_available_rounded,
    ),
    (
      'Bayar & Ambil',
      'Selesaikan pembayaran simulasi, lalu tunjukkan kode booking di lokasi.',
      Icons.qr_code_scanner_rounded,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          for (var i = 0; i < _steps.length; i++)
            _StepRow(
              number: i + 1,
              title: _steps[i].$1,
              description: _steps[i].$2,
              icon: _steps[i].$3,
              last: i == _steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.number,
    required this.title,
    required this.description,
    required this.icon,
    required this.last,
  });

  final int number;
  final String title;
  final String description;
  final IconData icon;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '$number',
                style: const TextStyle(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            if (!last)
              Container(
                width: 2,
                height: 38,
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: last ? 0 : 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: AppColors.primaryDark),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
