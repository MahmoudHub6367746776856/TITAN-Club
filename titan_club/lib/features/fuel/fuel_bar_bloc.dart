import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

const String kCategoryPreWorkout = 'Pre-Workout';
const String kCategoryProtein = 'Protein Shakes';
const String kCategoryRecovery = 'Recovery';

const List<String> kFuelCategories = [
  kCategoryPreWorkout,
  kCategoryProtein,
  kCategoryRecovery,
];

class FuelProduct {
  const FuelProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.icon,
    required this.accentTop,
    required this.accentBottom,
    required this.imageUrl,
    this.tags = const [],
    this.badge,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final IconData icon;
  final Color accentTop;
  final Color accentBottom;

  /// Direct CDN image (Unsplash). Rendered via [Image.network] with a
  /// loading placeholder and an errorBuilder fallback so it can never
  /// show a blank gray block.
  final String imageUrl;
  final List<String> tags;
  final String? badge;
}

const List<FuelProduct> kFuelCatalog = [
  FuelProduct(
    id: 'obsidian-pre-ignite',
    name: 'Obsidian Pre-Ignite',
    description:
        'High-stimulant, clean energy matrix designed for intense hypertrophy sessions. Features patented nitric oxide boosters.',
    price: 12.00,
    category: kCategoryPreWorkout,
    icon: Icons.bolt,
    accentTop: Color(0xFF23272F),
    accentBottom: Color(0xFF101216),
    imageUrl:
        'https://images.unsplash.com/photo-1693996045899-7cf0ac0229c7?auto=format&fit=crop&w=900&q=80',
    tags: ['200mg Caffeine', 'Citrulline'],
    badge: 'SIGNATURE',
  ),
  FuelProduct(
    id: 'titanium-isolate-shake',
    name: 'Titanium Isolate Shake',
    description: 'Ultra-filtered whey isolate with a silk chocolate finish.',
    price: 14.00,
    category: kCategoryProtein,
    icon: Icons.local_drink,
    accentTop: Color(0xFF2A2620),
    accentBottom: Color(0xFF121016),
    imageUrl:
        'https://images.unsplash.com/photo-1693996045346-d0a9b9470909?auto=format&fit=crop&w=900&q=80',
    tags: ['30g Protein'],
  ),
  FuelProduct(
    id: 'acai-cellular-repair',
    name: 'Açai Cellular Repair',
    description: 'Antioxidant-rich recovery blend.',
    price: 14.00,
    category: kCategoryRecovery,
    icon: Icons.spa_outlined,
    accentTop: Color(0xFF251B2E),
    accentBottom: Color(0xFF100D14),
    imageUrl:
        'https://images.unsplash.com/photo-1643470758221-45463a3d210a?auto=format&fit=crop&w=900&q=80',
  ),
  FuelProduct(
    id: 'liquid-gold-eaa',
    name: 'Liquid Gold EAA',
    description: 'Essential amino acids for endurance.',
    price: 15.00,
    category: kCategoryRecovery,
    icon: Icons.water_drop_outlined,
    accentTop: Color(0xFF2B2416),
    accentBottom: Color(0xFF141008),
    imageUrl:
        'https://images.unsplash.com/photo-1541509069517-9deb36e7c4e1?auto=format&fit=crop&w=900&q=80',
    tags: ['Intra-Workout'],
  ),
];

class FuelState extends Equatable {
  const FuelState({
    this.quantities = const {},
    this.selectedCategory = kCategoryPreWorkout,
    this.lastItemId,
    this.statusMessage,
  });

  final Map<String, int> quantities;
  final String selectedCategory;
  final String? lastItemId;
  final String? statusMessage;

  List<FuelProduct> get products => kFuelCatalog
      .where((p) => p.category == selectedCategory)
      .toList(growable: false);

  int quantityOf(String id) => quantities[id] ?? 0;

  int get totalItems =>
      quantities.values.fold(0, (sum, qty) => sum + qty);

  double get total => kFuelCatalog.fold(
        0,
        (sum, p) => sum + p.price * quantityOf(p.id),
      );

  FuelProduct? get lastProduct => lastItemId == null
      ? null
      : kFuelCatalog.firstWhere(
          (p) => p.id == lastItemId,
          orElse: () => kFuelCatalog.first,
        );

  FuelState copyWith({
    Map<String, int>? quantities,
    String? selectedCategory,
    String? lastItemId,
    String? statusMessage,
    bool clearLastItem = false,
  }) {
    return FuelState(
      quantities: quantities ?? this.quantities,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      lastItemId: clearLastItem ? null : (lastItemId ?? this.lastItemId),
      statusMessage: statusMessage ?? this.statusMessage,
    );
  }

  factory FuelState.fromJson(Map<String, dynamic> json) {
    final rawQty = json['qty'];
    return FuelState(
      quantities: rawQty is Map
          ? rawQty.map((k, v) => MapEntry(k.toString(), (v as num).toInt()))
          : const {},
      selectedCategory:
          json['category'] as String? ?? kCategoryPreWorkout,
      lastItemId: json['lastItem'] as String?,
      statusMessage: json['status'] as String?,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'qty': quantities,
        'category': selectedCategory,
        'lastItem': lastItemId,
        'status': statusMessage,
      };

  @override
  List<Object?> get props => [
        quantities,
        selectedCategory,
        lastItemId,
        statusMessage,
      ];
}

/// Cart & order state persisted via HydratedCubit so an in-flight order
/// survives full app restarts.
class FuelBloc extends HydratedCubit<FuelState> {
  FuelBloc() : super(const FuelState());

  @override
  String get id => 'fuel_order';

  void selectCategory(String category) {
    if (!kFuelCategories.contains(category)) return;
    emit(state.copyWith(selectedCategory: category));
  }

  void addItem(String productId) {
    final product = kFuelCatalog.where((p) => p.id == productId).firstOrNull;
    if (product == null) return;

    final nextQty =
        (state.quantityOf(productId) + 1).clamp(0, 20);
    final quantities = {...state.quantities}..[productId] = nextQty;

    emit(
      state.copyWith(
        quantities: quantities,
        lastItemId: productId,
        statusMessage: 'Ready post-workout in 10 mins',
      ),
    );
  }

  void removeItem(String productId) {
    if (state.quantityOf(productId) <= 0) return;
    final nextQty = state.quantityOf(productId) - 1;
    final quantities = {...state.quantities}..[productId] = nextQty;

    emit(state.copyWith(quantities: quantities));
  }

  void clearOrder() {
    emit(
      state.copyWith(
        quantities: const {},
        clearLastItem: true,
        statusMessage: null,
      ),
    );
  }

  @override
  FuelState fromJson(Map<String, dynamic> json) => FuelState.fromJson(json);

  @override
  Map<String, dynamic> toJson(FuelState state) => state.toJson();
}
