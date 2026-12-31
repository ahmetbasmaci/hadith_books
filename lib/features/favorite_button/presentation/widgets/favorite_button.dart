import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/core.dart';
import '../../../features.dart';

/// Instant O(1) favorite heart toggle backed by FavoriteCubit's in-memory key cache.
/// Zero per-card Cubit allocations, zero FutureBuilder SQLite queries while scrolling.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.hadith, this.afterPressed});

  final HadithEntity hadith;
  final Function(bool isFavorite)? afterPressed;

  @override
  Widget build(BuildContext context) {
    final favoriteCubit = context.read<FavoriteCubit>();
    final key = FavoriteCubit.keyOf(hadith.bookId, hadith.id);

    return ValueListenableBuilder<Set<String>>(
      valueListenable: favoriteCubit.favoriteKeysNotifier,
      builder: (context, favKeys, _) {
        final isFav = favKeys.contains(key);
        final colors = context.themeColors;
        final neutral = colors.onBackground.withValues(alpha: 0.68);
        return AnimatedIconParent(
          color: isFav ? colors.favoriteBtn : neutral,
          isActive: isFav,
          child: isFav
              ? AppIcons.favoriteFilledIcon(key: const ValueKey('fav_on'), color: colors.favoriteBtn)
              : AppIcons.favoriteIcon(key: const ValueKey('fav_off'), color: neutral),
          onPressed: () async {
            HapticFeedback.lightImpact();
            final isNowFav = await favoriteCubit.toggleFavorite(hadith);
            afterPressed?.call(isNowFav);
          },
        );
      },
    );
  }
}
