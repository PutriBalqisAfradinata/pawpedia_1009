import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/breed.dart';
import '../providers/breed_provider.dart';
import '../providers/favorite_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/breed_network_image.dart';
import '../widgets/state_views.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openBreedDetail(BuildContext context, Breed breed) {
    Navigator.pushNamed(context, '/detail', arguments: breed);
  }

  @override
  Widget build(BuildContext context) {
    final breedProvider = context.watch<BreedProvider>();
    final favoriteProvider = context.watch<FavoriteProvider>();
    final isGridView = context.watch<SettingsProvider>().isGridView;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/logo.png',
                width: 30,
                height: 30,
                semanticLabel: 'Logo PawPedia',
              ),
            ),
            const SizedBox(width: 10),
            const Text('PawPedia 1009'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang data',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: breedProvider.status == BreedLoadStatus.loading
                ? null
                : () {
                    context.read<BreedProvider>().loadInitialData();
                  },
          ),
          IconButton(
            tooltip: isGridView ? 'Tampilan Daftar' : 'Tampilan Grid',
            icon: Icon(
              isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
            ),
            onPressed: () {
              context.read<SettingsProvider>().toggleGridView();
            },
          ),
        ],
      ),
      body: _buildBody(
        context,
        breedProvider: breedProvider,
        favoriteProvider: favoriteProvider,
        isGridView: isGridView,
      ),
    );
  }

  Widget _buildBody(
    BuildContext context, {
    required BreedProvider breedProvider,
    required FavoriteProvider favoriteProvider,
    required bool isGridView,
  }) {
    switch (breedProvider.status) {
      case BreedLoadStatus.initial:
      case BreedLoadStatus.loading:
        return const LoadingStateView();
      case BreedLoadStatus.error:
        return ErrorStateView(
          message:
              breedProvider.errorMessage ??
              'Terjadi kendala saat mengambil data ras anjing.',
          onRetry: () {
            context.read<BreedProvider>().loadInitialData();
          },
        );
      case BreedLoadStatus.empty:
        return EmptyStateView(
          icon: Icons.pets_outlined,
          title: 'Belum Ada Data Ras',
          subtitle: 'Server belum mengembalikan daftar ras anjing.',
          actionLabel: 'Muat Ulang',
          onAction: () {
            context.read<BreedProvider>().loadInitialData();
          },
        );
      case BreedLoadStatus.loaded:
        final breeds = breedProvider.filteredBreeds;
        return Column(
          children: [
            _buildHeaderControls(context, breedProvider),
            Expanded(
              child: breeds.isEmpty
                  ? EmptyStateView(
                      title: 'Ras Anjing Tidak Ditemukan',
                      subtitle:
                          'Coba kata kunci lain atau ubah filter kelompok ras.',
                      actionLabel: 'Reset Filter',
                      onAction: () {
                        _searchController.clear();
                        context.read<BreedProvider>().clearFilters();
                      },
                    )
                  : isGridView
                  ? GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.76,
                          ),
                      itemCount: breeds.length,
                      itemBuilder: (context, index) {
                        final breed = breeds[index];
                        final isFav = favoriteProvider.isFavorite(breed.id);
                        return _BreedGridCard(
                          breed: breed,
                          isFavorite: isFav,
                          onTap: () => _openBreedDetail(context, breed),
                          onToggleFavorite: () {
                            context.read<FavoriteProvider>().toggleFavorite(
                              breed,
                            );
                          },
                        );
                      },
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      itemCount: breeds.length,
                      itemBuilder: (context, index) {
                        final breed = breeds[index];
                        final isFav = favoriteProvider.isFavorite(breed.id);
                        return _BreedListCard(
                          breed: breed,
                          isFavorite: isFav,
                          onTap: () => _openBreedDetail(context, breed),
                          onToggleFavorite: () {
                            context.read<FavoriteProvider>().toggleFavorite(
                              breed,
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        );
    }
  }

  Widget _buildHeaderControls(
    BuildContext context,
    BreedProvider breedProvider,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fact = breedProvider.dailyFact;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (fact != null)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withAlpha(130),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      fact.body,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fakta lainnya',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.refresh_rounded,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    onPressed: () {
                      context.read<BreedProvider>().refreshFact();
                    },
                  ),
                ],
              ),
            ),
          TextField(
            controller: _searchController,
            onChanged: (value) {
              context.read<BreedProvider>().setSearchQuery(value);
            },
            decoration: InputDecoration(
              hintText: 'Cari ras anjing atau negara asal...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: breedProvider.searchQuery.isNotEmpty
                  ? IconButton(
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        context.read<BreedProvider>().setSearchQuery('');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Hypoallergenic'),
                  selected: breedProvider.hypoallergenicOnly,
                  onSelected: (selected) {
                    context.read<BreedProvider>().setHypoallergenicOnly(
                      selected,
                    );
                  },
                ),
                if (breedProvider.groups.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: const Text('Semua Kelompok'),
                    selected: breedProvider.selectedGroupId == null,
                    onSelected: (_) {
                      context.read<BreedProvider>().setSelectedGroupId(null);
                    },
                  ),
                  for (final group in breedProvider.groups) ...[
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(group.name),
                      selected: breedProvider.selectedGroupId == group.id,
                      onSelected: (selected) {
                        context.read<BreedProvider>().setSelectedGroupId(
                          selected ? group.id : null,
                        );
                      },
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BreedListCard extends StatelessWidget {
  const _BreedListCard({
    required this.breed,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Breed breed;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              BreedNetworkImage(
                imageUrl: breed.primaryImageUrl,
                width: 72,
                height: 72,
                borderRadius: BorderRadius.circular(12),
                placeholderIconSize: 30,
                semanticLabel: 'Foto ${breed.name}',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      breed.name,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${breed.groupName ?? 'Ras Anjing'} • ${breed.originCountry}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        if (breed.hypoallergenic)
                          Chip(
                            label: const Text('Hypoallergenic'),
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                            labelStyle: theme.textTheme.labelSmall,
                          ),
                        Chip(
                          label: Text(breed.lifeSpanLabel),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          labelStyle: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: isFavorite
                    ? 'Hapus dari favorit'
                    : 'Simpan ke favorit',
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                onPressed: onToggleFavorite,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BreedGridCard extends StatelessWidget {
  const _BreedGridCard({
    required this.breed,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  final Breed breed;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  BreedNetworkImage(
                    imageUrl: breed.primaryImageUrl,
                    placeholderIconSize: 44,
                    semanticLabel: 'Foto ${breed.name}',
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: colorScheme.surface.withAlpha(220),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        iconSize: 20,
                        tooltip: isFavorite
                            ? 'Hapus dari favorit'
                            : 'Simpan ke favorit',
                        icon: Icon(
                          isFavorite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          color: isFavorite
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                        ),
                        onPressed: onToggleFavorite,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    breed.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    breed.originCountry,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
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
