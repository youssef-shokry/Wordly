import 'dart:async';

import 'package:depi_final_project/features/translation/domain/entities/favorite_translation.dart';
import 'package:depi_final_project/features/translation/presentation/cubit/favorites_cubit.dart';
import 'package:depi_final_project/features/translation/presentation/services/translation_speech_service.dart';
import 'package:depi_final_project/features/translation/presentation/state/favorites_state.dart';
import 'package:depi_final_project/features/translation/presentation/widgets/favorite_translation_card.dart';
import 'package:depi_final_project/presentation/utils/app_colors.dart';
import 'package:depi_final_project/presentation/utils/app_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Lists the user's starred translations with search, listen, copy and remove.
class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});

  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}

class _FavouritesScreenState extends State<FavouritesScreen> {
  final TextEditingController _searchController = TextEditingController();
  late final TranslationSpeechService _speechService;
  String? _speakingId;

  @override
  void initState() {
    super.initState();
    _speechService = TranslationSpeechService(
      onPlaybackChanged: (isSpeaking) {
        if (mounted && !isSpeaking && _speakingId != null) {
          setState(() => _speakingId = null);
        }
      },
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    unawaited(_speechService.dispose());
    super.dispose();
  }

  /// Plays the translation, or stops it when this card is already playing.
  Future<void> _toggleSpeech(FavoriteTranslation item) async {
    final wasThisCard = _speakingId == item.id;
    if (_speakingId != null) await _speechService.stop();
    if (wasThisCard || !mounted) return;
    setState(() => _speakingId = item.id);
    try {
      await _speechService.speak(
        text: item.translatedText,
        languageCode: item.targetCode,
      );
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Bad state: ', '');
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Future<void> _copy(FavoriteTranslation item) async {
    await Clipboard.setData(ClipboardData(text: item.translatedText));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Copied to clipboard'),
          duration: Duration(seconds: 1),
        ),
      );
  }

  /// Removes the favorite and offers an undo, since the card disappears.
  void _remove(FavoriteTranslation item) {
    final cubit = context.read<FavoritesCubit>();
    if (_speakingId == item.id) unawaited(_speechService.stop());
    cubit.remove(item.id);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Removed from favorites'),
          action: SnackBarAction(label: 'Undo', onPressed: () => cubit.add(item)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.lightBg,
      child: BlocConsumer<FavoritesCubit, FavoritesState>(
        listenWhen: (previous, current) =>
            current.errorMessage != null &&
            current.errorMessage != previous.errorMessage,
        listener: (context, state) => ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(state.errorMessage!))),
        builder: (context, state) {
          final items = state.visibleItems;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: _SearchField(
                  controller: _searchController,
                  onChanged: context.read<FavoritesCubit>().search,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Text(
                  'Saved Vocabulary & Phrases',
                  style: AppStyles.blackInterSemiBoldBlack15.copyWith(
                    fontSize: 16,
                  ),
                ),
              ),
              Expanded(child: _buildBody(state, items)),
            ],
          );
        },
      ),
    );
  }

  Widget _buildBody(FavoritesState state, List<FavoriteTranslation> items) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.items.isEmpty) {
      return const _EmptyMessage(
        icon: Icons.star_border_rounded,
        title: 'No saved translations yet',
        message: 'Tap the star on a translation to save it here.',
      );
    }
    if (items.isEmpty) {
      return _EmptyMessage(
        icon: Icons.search_off_rounded,
        title: 'No matches found',
        message: 'Nothing saved matches "${state.query.trim()}".',
      );
    }
    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final item = items[index];
        return FavoriteTranslationCard(
          key: ValueKey(item.id),
          favorite: item,
          isSpeaking: _speakingId == item.id,
          onListen: () => _toggleSpeech(item),
          onCopy: () => _copy(item),
          onRemove: () => _remove(item),
        );
      },
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  const _SearchField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppStyles.blackInterRegularBlack14,
      decoration: InputDecoration(
        hintText: 'Search saved phrases, words, tags...',
        hintStyle: AppStyles.blackInterRegularDarkGrey14,
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: AppColors.darkGrey,
        ),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => value.text.isEmpty
              ? const SizedBox.shrink()
              : IconButton(
                  tooltip: 'Clear search',
                  icon: const Icon(Icons.close_rounded, size: 18),
                  color: AppColors.darkGrey,
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                  },
                ),
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lavenderBg),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.lavenderBg),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.electricBlue),
        ),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _EmptyMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: AppColors.darkGrey),
            const SizedBox(height: 12),
            Text(title, style: AppStyles.blackInterSemiBoldBlack15),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppStyles.blackInterRegularDarkGrey14,
            ),
          ],
        ),
      ),
    );
  }
}
