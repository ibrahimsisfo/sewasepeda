import 'package:material_ui/material_ui.dart';

import '../models/bike.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/bike_card.dart';
import '../widgets/empty_state.dart';
import 'bike_detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  void _openBike(BuildContext context, Bike bike) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BikeDetailScreen(bike: bike)),
    );
  }

  void _removeFavorite(BuildContext context, Bike bike) {
    final state = AppStateScope.read(context);
    state.toggleFavorite(bike.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${bike.name} dihapus dari favorit'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final favorites = state.favoriteBikes;

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primarySoft),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.danger,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              favorites.isEmpty
                                  ? 'Belum ada sepeda favorit'
                                  : '${favorites.length} sepeda favorit',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Simpan sepeda impianmu dan sewa kapan saja.',
                              style: TextStyle(
                                fontSize: 10.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (favorites.isEmpty)
                  EmptyState(
                    icon: Icons.favorite_border_rounded,
                    title: 'Favoritmu masih kosong',
                    message: 'Ketuk ikon hati pada kartu sepeda untuk menyimpannya ke daftar favorit.',
                    actionLabel: 'Jelajahi Sepeda',
                    onAction: () => state.setActiveTab(1),
                  )
                else
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 1000
                          ? 3
                          : (constraints.maxWidth >= 640 ? 2 : 1);
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: favorites.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 366,
                        ),
                        itemBuilder: (context, index) {
                          final bike = favorites[index];
                          return BikeCatalogCard(
                            bike: bike,
                            isFavorite: true,
                            onFavorite: () => _removeFavorite(context, bike),
                            onTap: () => _openBike(context, bike),
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
