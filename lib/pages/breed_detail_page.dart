import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/breed.dart';
import '../providers/favorite_provider.dart';
import '../widgets/animated_favorite_button.dart';
import '../widgets/breed_network_image.dart';

class BreedDetailPage extends StatefulWidget {
  const BreedDetailPage({super.key, required this.breed});

  final Breed breed;

  @override
  State<BreedDetailPage> createState() => _BreedDetailPageState();
}

class _BreedDetailPageState extends State<BreedDetailPage> {
  int _currentImageIndex = 0;

  Future<void> _showNoteDialog(BuildContext context, String currentNote) async {
    final controller = TextEditingController(text: currentNote);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Catatan Pribadi'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Tulis catatan singkat tentang ras ini...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    controller.dispose();

    if (result != null && context.mounted) {
      await context.read<FavoriteProvider>().updateNote(
        widget.breed.id,
        result,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Catatan pribadi tersimpan')),
          );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final breed = widget.breed;
    final favoriteProvider = context.watch<FavoriteProvider>();
    final isFavorite = favoriteProvider.isFavorite(breed.id);
    final note = favoriteProvider.getNote(breed.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(breed.name),
        actions: [
          AnimatedFavoriteButton(
            isFavorite: isFavorite,
            onPressed: () async {
              final added = await context
                  .read<FavoriteProvider>()
                  .toggleFavorite(breed);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(
                      added
                          ? '${breed.name} disimpan ke favorit'
                          : '${breed.name} dihapus dari favorit',
                    ),
                  ),
                );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth >= 700) {
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildImageGallery(context, breed, height: 260),
                        const SizedBox(height: 16),
                        _buildPhysicalSummaryRow(breed),
                      ],
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  flex: 6,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: _buildDetailsSections(
                      context,
                      breed: breed,
                      isFavorite: isFavorite,
                      note: note,
                    ),
                  ),
                ),
              ],
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildImageGallery(context, breed, height: 240),
              const SizedBox(height: 20),
              _buildTitleAndGroup(context, breed),
              const SizedBox(height: 16),
              _buildPhysicalSummaryRow(breed),
              ..._buildDetailsSections(
                context,
                breed: breed,
                isFavorite: isFavorite,
                note: note,
                includeTitleHeader: false,
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTitleAndGroup(BuildContext context, Breed breed) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                breed.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (breed.hypoallergenic)
              Chip(
                avatar: Icon(
                  Icons.verified_outlined,
                  size: 18,
                  color: colorScheme.primary,
                ),
                label: const Text('Hypoallergenic'),
              ),
          ],
        ),
        if (breed.groupName != null) ...[
          const SizedBox(height: 4),
          Text(
            breed.groupName!,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildPhysicalSummaryRow(Breed breed) {
    return Row(
      children: [
        Expanded(
          child: _InfoTile(
            icon: Icons.public_outlined,
            label: 'Asal',
            value: breed.originCountry,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _InfoTile(
            icon: Icons.favorite_border_rounded,
            label: 'Usia',
            value: breed.lifeSpanLabel,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _InfoTile(
            icon: Icons.monitor_weight_outlined,
            label: 'Berat',
            value: breed.weightLabel,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _InfoTile(
            icon: Icons.height_rounded,
            label: 'Tinggi',
            value: breed.heightLabel,
          ),
        ),
      ],
    );
  }

  List<Widget> _buildDetailsSections(
    BuildContext context, {
    required Breed breed,
    required bool isFavorite,
    required String note,
    bool includeTitleHeader = true,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasCoatInfo =
        breed.coat.type != null ||
        breed.coat.length != null ||
        breed.coat.colors.isNotEmpty;

    return [
      if (includeTitleHeader) ...[
        _buildTitleAndGroup(context, breed),
        const SizedBox(height: 16),
      ] else
        const SizedBox(height: 20),
      Text(
        'Tentang Ras',
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        breed.description,
        style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
      ),
      if (hasCoatInfo) ...[
        const SizedBox(height: 20),
        Text(
          'Informasi Bulu',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (breed.coat.type != null || breed.coat.length != null)
                  Text(
                    'Tipe: ${breed.coat.type ?? '-'} • Panjang: ${breed.coat.length ?? '-'}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                if (breed.coat.colors.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Warna: ${breed.coat.colors.join(', ')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
      if (breed.traits.temperament.isNotEmpty) ...[
        const SizedBox(height: 20),
        Text(
          'Temperamen',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: breed.traits.temperament
              .map((item) => Chip(label: Text(item)))
              .toList(),
        ),
      ],
      if (breed.traits.hasAnyScore) ...[
        const SizedBox(height: 20),
        Text(
          'Karakteristik (Skala 1–5)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                if (breed.traits.energy != null)
                  _TraitBar(label: 'Energi', score: breed.traits.energy!),
                if (breed.traits.trainability != null)
                  _TraitBar(
                    label: 'Mudah Dilatih',
                    score: breed.traits.trainability!,
                  ),
                if (breed.traits.apartmentFriendly != null)
                  _TraitBar(
                    label: 'Ramah Apartemen',
                    score: breed.traits.apartmentFriendly!,
                  ),
                if (breed.traits.goodWithChildren != null)
                  _TraitBar(
                    label: 'Ramah Anak',
                    score: breed.traits.goodWithChildren!,
                  ),
                if (breed.traits.grooming != null)
                  _TraitBar(
                    label: 'Perawatan Bulu',
                    score: breed.traits.grooming!,
                  ),
                if (breed.traits.shedding != null)
                  _TraitBar(
                    label: 'Kerontokan Bulu',
                    score: breed.traits.shedding!,
                  ),
              ],
            ),
          ),
        ),
      ],
      if (isFavorite) ...[
        const SizedBox(height: 20),
        Card(
          child: ListTile(
            leading: Icon(
              Icons.edit_note_rounded,
              color: colorScheme.primary,
            ),
            title: const Text('Catatan Pribadi'),
            subtitle: Text(
              note.isEmpty
                  ? 'Ketuk untuk menambah catatan tentang ras ini'
                  : note,
            ),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => _showNoteDialog(context, note),
          ),
        ),
      ],
      const SizedBox(height: 16),
    ];
  }

  Widget _buildImageGallery(
    BuildContext context,
    Breed breed, {
    required double height,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final images = breed.images;
    final heroTag = 'breed-image-${breed.id}';

    if (images.length <= 1) {
      return Hero(
        tag: heroTag,
        child: BreedNetworkImage(
          imageUrl: breed.detailImageUrl,
          height: height,
          borderRadius: BorderRadius.circular(20),
          placeholderIconSize: 64,
          semanticLabel: 'Foto ${breed.name}',
        ),
      );
    }

    return Hero(
      tag: heroTag,
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: PageView.builder(
                itemCount: images.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentImageIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return BreedNetworkImage(
                    imageUrl: images[index].bestDetailUrl,
                    height: height,
                    placeholderIconSize: 64,
                    semanticLabel: 'Foto ${breed.name} ${index + 1}',
                  );
                },
              ),
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: Material(
                type: MaterialType.transparency,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.scrim.withAlpha(160),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_currentImageIndex + 1} / ${images.length}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          children: [
            Icon(icon, size: 20, color: colorScheme.primary),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TraitBar extends StatelessWidget {
  const _TraitBar({required this.label, required this.score});

  final String label;
  final int score;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = score.clamp(0, 5);
    final targetValue = clamped / 5;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              Text(
                '$clamped / 5',
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: targetValue),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: animatedValue,
                  minHeight: 7,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
