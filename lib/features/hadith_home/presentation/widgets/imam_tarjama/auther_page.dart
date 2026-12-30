import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hadith_books/config/local/l10n.dart';

import '../../../../../core/core.dart';
import '../../../../features.dart';

class AutherPage extends StatefulWidget {
  const AutherPage({super.key, required this.hadithBooksEnum});

  final HadithBooksEnum hadithBooksEnum;

  @override
  State<AutherPage> createState() => _AutherPageState();
}

class _AutherPageState extends State<AutherPage> {
  int _currentIndex = 0;
  final PageController _pageController = PageController(initialPage: 0);
  late final Future<HadithBookFullModel> _overviewFuture;

  @override
  void initState() {
    super.initState();
    // Instant lightweight SQLite query (NO 7,277 hadiths loaded just to read book/imam info!)
    _overviewFuture = context.read<HadithHomeCubit>().getBookOverview(widget.hadithBooksEnum);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<HadithBookFullModel>(
      future: _overviewFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done || !snapshot.hasData) {
          return const AppWaitScreen();
        }
        return _buildBody(snapshot.data!);
      },
    );
  }

  Widget _buildBody(HadithBookFullModel hadithBookFullModel) {
    final isArabic = context.isArabicLang;
    final meta = hadithBookFullModel.hadithBook.metadata;
    final auther = hadithBookFullModel.auther;

    return Scaffold(
      body: SafeArea(
        child: PageView(
          controller: _pageController,
          onPageChanged: (index) => setState(() => _currentIndex = index),
          children: [
            AutherBody(
              title: meta.localizedName(isArabic),
              animationGiftPath: AppAnimations.bookPagesAnimation,
              content: meta.localizedDescription(isArabic),
            ),
            AutherBody(
              title: auther.localizedName(isArabic),
              animationGiftPath: AppAnimations.schollarAnimation,
              content: auther.localizedBio(isArabic),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => _pageController.jumpToPage(index),
        items: [
          BottomNavigationBarItem(icon: AppIcons.bookInfo, label: AppStrings.of(context).bookInfo),
          BottomNavigationBarItem(icon: AppIcons.imamInfo, label: AppStrings.of(context).imamInfo),
        ],
      ),
    );
  }
}
