import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/breed.dart';
import '../providers/favorite_provider.dart';

class BreedDetailPage extends StatelessWidget {
  const BreedDetailPage({super.key, required this.breed});

  final Breed breed;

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
      context.read<FavoriteProvider>().updateNote(breed.id, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final favoriteProvider = context.watch<FavoriteProvider>();
    final isFavorite = favoriteProvider.isFavorite(breed.id);
    final note = favoriteProvider.getNote(breed.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(breed.name),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Hapus dari favorit' : 'Simpan ke favorit',
            icon: Icon(
              isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: isFavorite ? colorScheme.primary : null,
            ),
            onPressed: () {
              context.read<FavoriteProvider>().toggleFavorite(breed);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.pets_rounded,
                  size: 64,
                  color: colorScheme.onSecondaryContainer,
                ),
                const SizedBox(height: 8),
                Text(
                  breed.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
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
          const SizedBox(height: 16),
          Row(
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
          ),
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
                leading: Icon(Icons.edit_note_rounded, color: colorScheme.primary),
                title: const Text('Catatan Pribadi'),
                subtitle: Text(
                  note.isEmpty ? 'Ketuk untuk menambah catatan tentang ras ini' : note,
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => _showNoteDialog(context, note),
              ),
            ),
          ],
          const SizedBox(height: 16),
        ],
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
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: clamped / 5,
              minHeight: 7,
            ),
          ),
        ],
      ),
    );
  }
}
