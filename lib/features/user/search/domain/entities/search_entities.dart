import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum SearchTab { search, deals, rewards, offers }

class SearchCategory extends Equatable {
  final String id;
  final String name;
  final String emoji;
  final String? imageUrl;

  const SearchCategory({
    required this.id,
    required this.name,
    required this.emoji,
    this.imageUrl,
  });

  @override
  List<Object?> get props => [id];
}

class SearchResult extends Equatable {
  final String id;
  final String name;
  final String subtitle;      // cuisine type / category tags
  final String? imageUrl;
  final double? rating;
  final int? reviewCount;
  final String? deliveryTime; // "20-30 min"
  final String? deliveryFee;  // "Free" / "$1.99"
  final double? distanceKm;
  final bool isSponsored;
  final String? badgeLabel;   // "Deal", "New", "Popular"
  final Color? badgeColor;

  const SearchResult({
    required this.id,
    required this.name,
    required this.subtitle,
    this.imageUrl,
    this.rating,
    this.reviewCount,
    this.deliveryTime,
    this.deliveryFee,
    this.distanceKm,
    this.isSponsored = false,
    this.badgeLabel,
    this.badgeColor,
  });

  @override
  List<Object?> get props => [id];
}

// Lightweight filter chip model
class SearchFilter extends Equatable {
  final String id;
  final String label;
  final bool isSelected;

  const SearchFilter({
    required this.id,
    required this.label,
    this.isSelected = false,
  });

  SearchFilter copyWith({bool? isSelected}) =>
      SearchFilter(id: id, label: label, isSelected: isSelected ?? this.isSelected);

  @override
  List<Object> get props => [id, isSelected];
}
