import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/breed.dart';
import '../providers/favorite_provider.dart';
import '../widgets/breed_network_image.dart';
import '../widgets/state_views.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  Future<void> _showEditNoteDialog(
    BuildContext context,
    Breed breed,
    String currentNote,
  ) async {
    final controller = TextEditingController(text: currentNote);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Catatan: ${breed.name}'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Tulis catatan pribadi...',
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
      await context.read<FavoriteProvider>().updateNote(breed.id, result);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text('Catatan pribadi diperbarui')),
          );
      }
    }
  }

  Future<void> _removeWithUndo(
    BuildContext context,
    Breed breed,
    String previousNote,
  ) async {
    final provider = context.read<FavoriteProvider>();
    await provider.removeFavorite(breed.id);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${breed.name} dihapus dari favorit'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () {
              provider.addFavorite(breed, note: previousNote);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final favoriteProvider = context.watch<FavoriteProvider>();
    final favorites = favoriteProvider.favorites;

    return Scaffold(
      appBar: AppBar(title: const Text('Ras Favorit')),
      body: favoriteProvider.isLoading && favorites.isEmpty
          ? const LoadingStateView(message: 'Memuat ras favorit tersimpan...')
          : favorites.isEmpty
          ? const EmptyStateView(
              icon: Icons.favorite_outline_rounded,
              title: 'Belum Ada Ras Favorit',
              subtitle:
                  'Ketuk ikon hati pada ras anjing yang kamu sukai untuk menyimpannya secara lokal.',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final breed = favorites[index];
                final note = favoriteProvider.getNote(breed.id);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Dismissible(
                    key: ValueKey<String>('fav-${breed.id}'),
                    direction: DismissDirection.endToStart,
                    onDismissed: (_) => _removeWithUndo(context, breed, note),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            Icons.delete_sweep_rounded,
                            color: colorScheme.onErrorContainer,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Hapus',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colorScheme.onErrorContainer,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    child: Card(
                      margin: EdgeInsets.zero,
                      clipBehavior: Clip.antiAlias,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        leading: Hero(
                          tag: 'breed-image-${breed.id}',
                          child: BreedNetworkImage(
                            imageUrl: breed.primaryImageUrl,
                            width: 56,
                            height: 56,
                            borderRadius: BorderRadius.circular(12),
                            placeholderIconSize: 26,
                            semanticLabel: 'Foto ${breed.name}',
                          ),
                        ),
                        title: Text(
                          breed.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(breed.originCountry),
                            if (note.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Catatan: $note',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colorScheme.primary,
                                ),
                              ),
                            ],
                          ],
                        ),
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            '/detail',
                            arguments: breed,
                          );
                        },
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit catatan',
                              icon: const Icon(Icons.edit_note_rounded),
                              onPressed: () =>
                                  _showEditNoteDialog(context, breed, note),
                            ),
                            IconButton(
                              tooltip: 'Hapus favorit',
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                color: colorScheme.error,
                              ),
                              onPressed: () =>
                                  _removeWithUndo(context, breed, note),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
