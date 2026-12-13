import 'package:material_ui/material_ui.dart';

enum BikeCategory {
  mountain('Sepeda Gunung', 'MTB', Icons.terrain_rounded),
  folding('Sepeda Lipat', 'Lipat', Icons.folder_special_rounded),
  road('Sepeda Balap', 'Balap', Icons.speed_rounded),
  electric('Sepeda Listrik', 'Listrik', Icons.bolt_rounded),
  leisure('Sepeda Santai', 'Santai', Icons.park_rounded),
  bmx('Sepeda BMX', 'BMX', Icons.sports_martial_arts_rounded);

  const BikeCategory(this.label, this.shortLabel, this.icon);

  final String label;
  final String shortLabel;
  final IconData icon;
}

class BikeReview {
  const BikeReview({
    required this.reviewer,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });

  final String reviewer;
  final double rating;
  final String comment;
  final String dateLabel;
}

class Bike {
  const Bike({
    required this.id,
    required this.name,
    required this.tagline,
    required this.category,
    required this.imageAsset,
    required this.pricePerHour,
    required this.pricePerDay,
    required this.rating,
    required this.reviewCount,
    required this.available,
    required this.description,
    required this.specs,
    required this.sizes,
    required this.facilities,
    required this.reviews,
    this.popular = false,
  });

  final String id;
  final String name;
  final String tagline;
  final BikeCategory category;
  final String imageAsset;
  final int pricePerHour;
  final int pricePerDay;
  final double rating;
  final int reviewCount;
  final bool available;
  final String description;
  final Map<String, String> specs;
  final List<String> sizes;
  final List<String> facilities;
  final List<BikeReview> reviews;
  final bool popular;
}
