import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/core.dart';
import '../../../features.dart';

class FavoriteBodyWithLoading extends StatefulWidget {
  const FavoriteBodyWithLoading({super.key});

  @override
  State<FavoriteBodyWithLoading> createState() => _FavoriteBodyWithLoadingState();
}

class _FavoriteBodyWithLoadingState extends State<FavoriteBodyWithLoading> {
  @override
  void initState() {
    super.initState();
    context.read<FavoriteCubit>().ensureLoaded();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await context.read<FavoriteCubit>().updateSavedData(silent: true);
      },
      child: BlocConsumer<FavoriteCubit, FavoriteState>(
        listener: (context, state) {
          if (state is FavoriteErrorState) {
            ToatsHelper.error(state.message);
          }
        },
        builder: (context, state) {
          if (state is FavoriteErrorState) {
            return Center(child: Text(state.message, style: AppStyles.normal));
          }
          if (state is! FavoriteLoadedState) {
            return const HadithViewLoadingWidget(isLoading: true, child: HadithViewTempDataListCards());
          }

          return FavoriteBody(hadithBookEntities: state.selectedHadithBookEntitys);
        },
      ),
    );
  }
}
