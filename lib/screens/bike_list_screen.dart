import 'package:material_ui/material_ui.dart';

import '../models/bike.dart';
import '../services/formatters.dart';
import '../state/app_state.dart';
import '../state/app_state_scope.dart';
import '../theme/app_theme.dart';
import '../widgets/bike_card.dart';
import '../widgets/empty_state.dart';
import 'bike_detail_screen.dart';

class BikeListScreen extends StatefulWidget {
  const BikeListScreen({super.key});

  @override
  State<BikeListScreen> createState() => _BikeListScreenState();
}

class _BikeListScreenState extends State<BikeListScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  AppState? _appState;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = AppStateScope.of(context);
    if (!identical(_appState, state)) {
      _appState?.removeListener(_syncFromState);
      _appState = state;
      _appState!.addListener(_syncFromState);
      _syncFromState();
    }
  }

  void _syncFromState() {
    final state = _appState;
    if (state == null) return;
    if (_searchController.text != state.query && !_searchFocus.hasFocus) {
      _searchController.value = TextEditingValue(
        text: state.query,
        selection: TextSelection.collapsed(offset: state.query.length),
      );
    }
  }

  @override
  void dispose() {
    _appState?.removeListener(_syncFromState);
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _openBike(Bike bike) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => BikeDetailScreen(bike: bike)),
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

  Future<void> _showPriceFilter(AppState state) async {
    var values = RangeValues(state.minPrice, state.maxPrice);
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Filter Harga',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close_rounded),
                        ),
                      ],
                    ),
                    const Text(
                      'Rentang harga sewa per jam',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '${formatRupiah(values.start.round())} - ${formatRupiah(values.end.round())}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    RangeSlider(
                      values: values,
                      min: 0,
                      max: AppState.maxFilterPrice,
                      divisions: 12,
                      labels: RangeLabels(
                        formatRupiah(values.start.round()),
                        formatRupiah(values.end.round()),
                      ),
                      onChanged: (next) {
                        setSheetState(() => values = next);
                      },
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _QuickPrice(
                          label: 'Hemat (<20rb)',
                          onTap: () {
                            setSheetState(
                              () => values = const RangeValues(0, 20000),
                            );
                          },
                        ),
                        _QuickPrice(
                          label: 'Menengah',
                          onTap: () {
                            setSheetState(
                              () => values = const RangeValues(20000, 35000),
                            );
                          },
                        ),
                        _QuickPrice(
                          label: 'Premium',
                          onTap: () {
                            setSheetState(
                              () => values = const RangeValues(35000, 60000),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setSheetState(
                                () => values = const RangeValues(
                                  0,
                                  AppState.maxFilterPrice,
                                ),
                              );
                            },
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: FilledButton(
                            onPressed: () {
                              state.setPriceRange(values.start, values.end);
                              Navigator.pop(sheetContext);
                            },
                            child: const Text('Terapkan'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final bikes = state.filteredBikes;
    final priceFiltered =
        state.minPrice > 0 || state.maxPrice < AppState.maxFilterPrice;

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
                TextField(
                  controller: _searchController,
                  focusNode: _searchFocus,
                  textInputAction: TextInputAction.search,
                  onChanged: (value) {
                    state.setQuery(value);
                    setState(() {});
                  },
                  onSubmitted: (value) {
                    state.setQuery(value.trim());
                    _searchFocus.unfocus();
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari nama atau kategori sepeda...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              state.setQuery('');
                              setState(() {});
                            },
                            icon: const Icon(Icons.close_rounded),
                            tooltip: 'Hapus pencarian',
                          ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: BikeCategory.values.length + 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      if (index == 0) {
                        final selected = state.categoryFilter == null;
                        return _CategoryChoice(
                          label: 'Semua',
                          icon: Icons.grid_view_rounded,
                          selected: selected,
                          onTap: () => state.setCategoryFilter(null),
                        );
                      }
                      final category = BikeCategory.values[index - 1];
                      final selected = state.categoryFilter == category;
                      return _CategoryChoice(
                        label: category.label,
                        icon: category.icon,
                        selected: selected,
                        onTap: () => state.setCategoryFilter(category),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${bikes.length} sepeda ditemukan',
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _ActionButton(
                      icon: Icons.tune_rounded,
                      label: 'Filter',
                      active: priceFiltered,
                      onTap: () => _showPriceFilter(state),
                    ),
                    const SizedBox(width: 8),
                    PopupMenuButton<BikeSort>(
                      initialValue: state.sort,
                      onSelected: state.setSort,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      itemBuilder: (context) {
                        return BikeSort.values.map((sort) {
                          final selected = state.sort == sort;
                          return PopupMenuItem<BikeSort>(
                            value: sort,
                            child: Row(
                              children: [
                                Icon(
                                  selected
                                      ? Icons.radio_button_checked_rounded
                                      : Icons.radio_button_off_rounded,
                                  size: 18,
                                  color: selected
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  sort.label,
                                  style: TextStyle(
                                    fontWeight: selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList();
                      },
                      child: const _ActionButtonBody(
                        icon: Icons.swap_vert_rounded,
                        label: 'Urutkan',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (bikes.isEmpty)
                  EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'Sepeda tidak ditemukan',
                    message: 'Coba ubah kata kunci, kategori, atau filter harga untuk melihat sepeda lainnya.',
                    actionLabel: 'Reset Filter',
                    onAction: () {
                      state.resetFilters();
                      _searchController.clear();
                      setState(() {});
                    },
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
                        itemCount: bikes.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 14,
                          mainAxisExtent: 366,
                        ),
                        itemBuilder: (context, index) {
                          final bike = bikes[index];
                          return BikeCatalogCard(
                            bike: bike,
                            isFavorite: state.isFavorite(bike.id),
                            onFavorite: () => _toggleFavorite(state, bike),
                            onTap: () => _openBike(bike),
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

class _CategoryChoice extends StatelessWidget {
  const _CategoryChoice({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(30),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _ActionButtonBody(icon: icon, label: label, active: active),
          if (active)
            Positioned(
              top: 2,
              right: 2,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.danger,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionButtonBody extends StatelessWidget {
  const _ActionButtonBody({
    required this.icon,
    required this.label,
    this.active = false,
  });

  final IconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 11),
      decoration: BoxDecoration(
        color: active ? AppColors.primaryLight : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: active ? AppColors.primary : AppColors.border,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: active ? AppColors.primaryDark : AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: active ? AppColors.primaryDark : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickPrice extends StatelessWidget {
  const _QuickPrice({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(30),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
