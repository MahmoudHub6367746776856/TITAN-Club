import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/titan_theme.dart';
import 'fuel_bar_bloc.dart';

class FuelBarScreen extends StatelessWidget {
  const FuelBarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FuelBloc(),
      child: const _FuelBarView(),
    );
  }
}

class _FuelBarView extends StatelessWidget {
  const _FuelBarView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: TitanClubTheme.canvas,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _TopBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _ActiveOrderBanner(),
                    const SizedBox(height: 20),
                    const _CategoryChips(),
                    const SizedBox(height: 18),
                    BlocBuilder<FuelBloc, FuelState>(
                      builder: (context, state) {
                        return Column(
                          children: [
                            for (final product in state.products)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 16),
                                child: _ProductCard(product: product),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: TitanClubTheme.cardStroke),
              color: TitanClubTheme.card,
            ),
            alignment: Alignment.center,
            child: Text(
              'T',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: TitanClubTheme.gold,
                    fontSize: 15,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              'TITAN CLUB',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: TitanClubTheme.gold,
                    letterSpacing: 4,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_outlined, size: 26),
            color: TitanClubTheme.gold,
          ),
        ],
      ),
    );
  }
}

class _ActiveOrderBanner extends StatelessWidget {
  const _ActiveOrderBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(26, 29, 36, 0.7),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: BlocBuilder<FuelBloc, FuelState>(
        builder: (context, state) {
          final product = state.lastProduct;
          final hasOrder = product != null && state.totalItems > 0;
          final qty = hasOrder ? state.quantityOf(product.id) : 0;

          return Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color:
                              hasOrder ? TitanClubTheme.goldDeep : TitanClubTheme.cardStroke,
                          boxShadow: hasOrder
                              ? const [
                                  BoxShadow(
                                    color: Color.fromRGBO(229, 193, 112, 0.6),
                                    blurRadius: 6,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'ACTIVE ORDER',
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(fontSize: 11, letterSpacing: 1.6),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: 220,
                    child: Text(
                      hasOrder
                          ? qty > 1
                              ? '${product.name} ×$qty'
                              : product.name
                          : 'No active order yet',
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(fontSize: 15),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasOrder
                        ? state.statusMessage ?? 'Preparing…'
                        : 'Tap + on any product to place one.',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const Spacer(),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: TitanClubTheme.cardStroke),
                  gradient: hasOrder
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [product.accentTop, product.accentBottom],
                        )
                      : null,
                  color: hasOrder ? null : TitanClubTheme.canvas,
                ),
                child: Icon(
                  hasOrder ? product.icon : Icons.receipt_long_outlined,
                  color: hasOrder ? TitanClubTheme.gold : TitanClubTheme.textFaint,
                  size: 24,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FuelBloc, FuelState>(
      builder: (context, state) {
        return SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: kFuelCategories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final category = kFuelCategories[index];
              final isActive = category == state.selectedCategory;
              return GestureDetector(
                onTap: () =>
                    context.read<FuelBloc>().selectCategory(category),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? TitanClubTheme.goldDeep : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: isActive
                          ? TitanClubTheme.goldDeep
                          : TitanClubTheme.cardStroke,
                    ),
                  ),
                  child: Text(
                    category.toUpperCase(),
                    style: TextStyle(
                      color: isActive
                          ? const Color(0xFF141005)
                          : TitanClubTheme.textSecondary,
                      fontSize: 12,
                      height: 1.2,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final FuelProduct product;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: TitanClubTheme.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: TitanClubTheme.cardStroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              SizedBox(
                width: double.infinity,
                height: product.badge != null ? 150 : 120,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _ProductArt(product: product),
                    // Subtle obsidian scrim keeps imagery moody & on-brand.
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, 0.5, 1],
                          colors: [
                            TitanClubTheme.canvas.withValues(alpha: 0.35),
                            Colors.transparent,
                            TitanClubTheme.canvas.withValues(alpha: 0.45),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (product.badge != null)
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(229, 193, 112, 0.10),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: TitanClubTheme.goldDeep.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      product.badge!,
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(fontSize: 10, letterSpacing: 1.4),
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  product.description,
                  maxLines: product.badge != null ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (product.tags.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in product.tags)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E2024),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Text(
                            tag.toUpperCase(),
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: TitanClubTheme.textSecondary),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    _AddButton(productId: product.id),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductArt extends StatelessWidget {
  const _ProductArt({required this.product});

  final FuelProduct product;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      product.imageUrl,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      // Loading placeholder while bytes stream in — never blank.
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const _ImageLoadingPlaceholder();
      },
      // Branded fallback if the CDN ever fails — never a gray block.
      errorBuilder: (context, error, stackTrace) =>
          _ProductFallbackArt(product: product),
    );
  }
}

class _ImageLoadingPlaceholder extends StatelessWidget {
  const _ImageLoadingPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: TitanClubTheme.card,
      child: const Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: TitanClubTheme.goldDeep,
          ),
        ),
      ),
    );
  }
}

/// Gradient + gold emblem artwork used whenever the remote image cannot load.
class _ProductFallbackArt extends StatelessWidget {
  const _ProductFallbackArt({required this.product});

  final FuelProduct product;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [product.accentTop, product.accentBottom],
        ),
        color: TitanClubTheme.canvas,
      ),
      child: Center(
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: TitanClubTheme.goldDeep.withValues(alpha: 0.45),
            ),
            color: TitanClubTheme.canvas.withValues(alpha: 0.55),
            boxShadow: const [
              BoxShadow(
                color: Color.fromRGBO(229, 193, 112, 0.08),
                blurRadius: 30,
                spreadRadius: 8,
              ),
            ],
          ),
          child: Icon(product.icon, size: 30, color: TitanClubTheme.gold),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FuelBloc, FuelState>(
      builder: (context, state) {
        final qty = state.quantityOf(productId);
        return GestureDetector(
          onLongPress: () => context.read<FuelBloc>().removeItem(productId),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color.fromRGBO(229, 193, 112, 0.10),
                      border: Border.all(color: TitanClubTheme.goldDeep),
                    ),
                    child: const Icon(Icons.add, color: TitanClubTheme.gold),
                  ),
                ),
                if (qty > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      constraints: const BoxConstraints(minWidth: 17),
                      alignment: Alignment.center,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: TitanClubTheme.goldDeep,
                      ),
                      child: Text(
                        '$qty',
                        style: const TextStyle(
                          color: Color(0xFF141005),
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
