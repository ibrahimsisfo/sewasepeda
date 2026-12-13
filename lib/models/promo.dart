class Promo {
  const Promo({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.code,
    required this.imageAsset,
    required this.badge,
    required this.validUntil,
  });

  final String id;
  final String title;
  final String subtitle;
  final String code;
  final String imageAsset;
  final String badge;
  final String validUntil;
}
