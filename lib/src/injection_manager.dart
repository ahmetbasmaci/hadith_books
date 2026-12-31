import 'package:get_it/get_it.dart';

import '../core/database/database_manager.dart';
import '../core/database/i_database_manager.dart';
import '../core/packages/local_storage/local_storage.dart';
import '../core/packages/mail_sender/mail_sender_manager.dart';
import '../core/services/daily_hadith_service.dart';
import '../core/services/daily_widget_service.dart';
import '../core/services/gharib_hadith_service.dart';
import '../core/services/hadith_bab_service.dart';
import '../core/services/hadith_grade_service.dart';
import '../features/features.dart';
import 'src.dart';

class InjectionManager {
  InjectionManager._();
  static final _instance = InjectionManager._();
  static InjectionManager get instance => _instance;

  //! Global singleton Cubits (zero duplicate instances or leaks)
  ThemeCubit get themeCubit => _sl<ThemeCubit>();
  LocaleCubit get localeCubit => _sl<LocaleCubit>();
  ChangeFontSizeSliderCubit get changeFontSizeSliderCubit => _sl<ChangeFontSizeSliderCubit>();
  ChangeHadithViewTypeCubit get changeHadithViewTypeCubit => _sl<ChangeHadithViewTypeCubit>();
  ChangeHadithFontStyleCubit get changeHadithFontStyleCubit => _sl<ChangeHadithFontStyleCubit>();
  ExpandAllOptionCubit get expandAllOptionCubit => _sl<ExpandAllOptionCubit>();
  HadithHomeCubit get hadithHomeCubit => _sl<HadithHomeCubit>();
  HomePageScreensCubit get homePageScreensCubit => _sl<HomePageScreensCubit>();
  HadithSearchFilterCubit get hadithSearchFilterCubit => _sl<HadithSearchFilterCubit>();
  SettingsCubit get settingsCubit => _sl<SettingsCubit>();
  FavoriteCubit get favoriteCubit => _sl<FavoriteCubit>();
  SearchCubit get searchCubit => _sl<SearchCubit>();
  SharhCubit get sharhCubit => _sl<SharhCubit>();
  ReadingPreferencesCubit get readingPreferencesCubit => _sl<ReadingPreferencesCubit>();
  ReadingGoalCubit get readingGoalCubit => _sl<ReadingGoalCubit>();
  FavoriteFoldersCubit get favoriteFoldersCubit => _sl<FavoriteFoldersCubit>();
  HadithNotesCubit get hadithNotesCubit => _sl<HadithNotesCubit>();
  DailyNotificationCubit get dailyNotificationCubit => _sl<DailyNotificationCubit>();
  TopicsCubit get topicsCubit => _sl<TopicsCubit>();

  //! Scoped factory Cubits (disposed by their owning page/delegate)
  HadithViewCubit get hadithViewCubit => _sl<HadithViewCubit>();
  FavoriteButtonCubit get favoriteButtonCubit => _sl<FavoriteButtonCubit>();
  AppDeveloperCubit get appDeveloperCubit => _sl<AppDeveloperCubit>();
  OnBoardCubit get onBoardCubit => _sl<OnBoardCubit>();
  SplashCubit get splashCubit => _sl<SplashCubit>();
  SearchCubit createDelegateSearchCubit() => SearchCubit(_sl(), _sl(), _sl());

  //! Services & DataSources
  ILocalStorage get localStorage => _sl<ILocalStorage>();
  IDatabaseManager get databaseManager => _sl<IDatabaseManager>();
  ISearchDatabaseManager get searchDatabaseManager => _sl<ISearchDatabaseManager>();
  IHadithBabService get hadithBabService => _sl<IHadithBabService>();
  IHadithGradeService get hadithGradeService => _sl<IHadithGradeService>();
  IGharibHadithService get gharibHadithService => _sl<IGharibHadithService>();
  IDailyHadithService get dailyHadithService => _sl<IDailyHadithService>();
  IDailyWidgetService get dailyWidgetService => _sl<IDailyWidgetService>();
  IDailyNotificationService get dailyNotificationService => _sl<IDailyNotificationService>();
  ITopicsDataSource get topicsDataSource => _sl<ITopicsDataSource>();
  UserDataBackupService get userDataBackupService => _sl<UserDataBackupService>();

  late final AppInitializationCubit appInitializationCubit;
  final _sl = GetIt.instance;

  Future<void> init() async {
    await _initExternal();
    await _initSearch();
    await _initSharh();
    await _initTheme();
    await _initLocale();
    await _initReadingControls();
    await _initHadith();
    await _initScholarlyAndRetention();
    await _initSettings();
    await _initFavoriteButton();
    await _initFavorite();
    await _initAppDeveloperCubit();
    await _initOnBoardCubit();
    await _initSplashCubit();
    await _initAppInitialization();
  }

  Future<void> _initExternal() async {
    _sl.registerLazySingleton<ILocalStorage>(() => LocalStorage());
    _sl.registerLazySingleton<IDatabaseManager>(() => DatabaseManager());
    _sl.registerLazySingleton<IMailSenderManager>(() => MailSenderManager());
    _sl.registerLazySingleton<IHadithBabService>(() => HadithBabService());
    _sl.registerLazySingleton<IHadithGradeService>(() => HadithGradeService());
    _sl.registerLazySingleton<IDailyWidgetService>(() => DailyWidgetService());
    _sl.registerLazySingleton<UserDataBackupService>(() => UserDataBackupService(_sl()));
  }

  Future<void> _initSearch() async {
    _sl.registerLazySingleton<ISearchDatabaseManager>(() => SearchDatabaseManager(_sl()));
    _sl.registerLazySingleton<ISearchDataSource>(() => SearchDataSource(_sl()));
    _sl.registerLazySingleton<ISearchRepository>(() => SearchRepository(_sl()));
    _sl.registerLazySingleton(() => WarmUpSearchUseCase(_sl()));
    _sl.registerLazySingleton(() => SearchUseCase(_sl()));
    _sl.registerLazySingleton(() => SearchCubit(_sl(), _sl(), _sl()));
  }

  Future<void> _initScholarlyAndRetention() async {
    _sl.registerLazySingleton<IGharibHadithService>(() => GharibHadithService(_sl()));
    _sl.registerLazySingleton<ITopicsDataSource>(() => TopicsDataSource(_sl()));
    _sl.registerLazySingleton<IDailyHadithService>(() => DailyHadithService(_sl(), _sl()));
    _sl.registerLazySingleton<IDailyNotificationService>(() => DailyNotificationService(_sl()));
    _sl.registerLazySingleton<IFavoriteFoldersDataSource>(() => FavoriteFoldersDataSource(_sl()));
    _sl.registerLazySingleton<IHadithNotesDataSource>(() => HadithNotesDataSource(_sl()));

    _sl.registerLazySingleton<ReadingPreferencesCubit>(() => ReadingPreferencesCubit(_sl()));
    _sl.registerLazySingleton<ReadingGoalCubit>(() => ReadingGoalCubit(_sl()));
    _sl.registerLazySingleton<FavoriteFoldersCubit>(() => FavoriteFoldersCubit(_sl()));
    _sl.registerLazySingleton<HadithNotesCubit>(() => HadithNotesCubit(_sl()));
    _sl.registerLazySingleton<DailyNotificationCubit>(() => DailyNotificationCubit(_sl(), _sl()));
    _sl.registerLazySingleton<TopicsCubit>(() => TopicsCubit(_sl()));
  }

  Future<void> _initTheme() async {
    _sl.registerLazySingleton(() => ThemeCubit(_sl()));
  }

  Future<void> _initLocale() async {
    _sl.registerLazySingleton(() => LocaleCubit(_sl()));
  }

  Future<void> _initReadingControls() async {
    _sl.registerLazySingleton(() => ChangeFontSizeSliderCubit(_sl()));
    _sl.registerLazySingleton(() => ChangeHadithViewTypeCubit(_sl()));
    _sl.registerLazySingleton(() => ChangeHadithFontStyleCubit(_sl()));
    _sl.registerLazySingleton(() => ExpandAllOptionCubit(_sl()));
  }

  Future<void> _initHadith() async {
    _sl.registerLazySingleton<IHadithBookDataSource>(() => HadithBookDataSource(_sl(), _sl()));
    _sl.registerLazySingleton<IHadithBookRepository>(() => HadithBookRepository(_sl()));

    _sl.registerLazySingleton(() => GetHadithBookUseCase(_sl()));
    _sl.registerLazySingleton(() => GetAllHadithBookUseCase(_sl()));
    _sl.registerLazySingleton(() => GetAllAuthersUseCase(_sl()));
    _sl.registerLazySingleton(() => GetAutherByIdUseCase(_sl()));
    _sl.registerLazySingleton(() => GetLastReadedHadithId(_sl()));

    _sl.registerLazySingleton(() => HadithHomeCubit(_sl(), _sl(), _sl(), _sl(), _sl(), _sl(), _sl(), _sl()));
    _sl.registerLazySingleton(() => HomePageScreensCubit());
    _sl.registerLazySingleton(() => HadithSearchFilterCubit(_sl()));

    _sl.registerFactory(() => HadithViewCubit(_sl(), _sl(), _sl()));
  }

  Future<void> _initSettings() async {
    _sl.registerLazySingleton(() => SettingsCubit());
  }

  Future<void> _initFavoriteButton() async {
    _sl.registerLazySingleton<IFavoriteButtonCheckContentIfFavoriteDataSource>(
        () => FavoriteButtonCheckContentIfFavoriteDataSource(_sl()));
    _sl.registerLazySingleton<IFavoriteButtonReadWriteDataSource>(() => FavoriteButtonReadWriteDataSource(_sl()));
    _sl.registerLazySingleton<IFavoriteButtonRepository>(() => FavoriteButtonRepository(_sl(), _sl()));

    _sl.registerLazySingleton(() => FavoriteButtonAddItemUseCase(_sl()));
    _sl.registerLazySingleton(() => FavoriteButtonCheckContentIfFavoriteUseCase(_sl()));
    _sl.registerLazySingleton(() => FavoriteButtonRemoveItemUseCase(_sl()));

    _sl.registerFactory(() => FavoriteButtonCubit(_sl(), _sl(), _sl()));
  }

  Future<void> _initFavorite() async {
    _sl.registerLazySingleton<IFavoriteGetAllDataSource>(() => FavoriteGetAllDataSource(_sl()));
    _sl.registerLazySingleton<IFavoriteSelectedBooksDataSource>(() => FavoriteSelectedBooksDataSource(_sl()));
    _sl.registerLazySingleton<IFavoriteRepository>(() => FavoriteRepository(_sl(), _sl()));

    _sl.registerLazySingleton(() => FavoriteGetAllUseCase(_sl()));
    _sl.registerLazySingleton(() => FavoriteSaveSelectedBooksUseCase(_sl()));
    _sl.registerLazySingleton(() => FavoriteGetSavedSelectedBooksUseCase(_sl()));

    _sl.registerLazySingleton(
      () => FavoriteCubit(_sl(), _sl(), _sl(), _sl(), _sl(), _sl(), _sl()),
    );
    _sl.registerFactory(() => FavoriteFilterCubit(_sl()));
  }

  Future<void> _initAppDeveloperCubit() async {
    _sl.registerLazySingleton<IAppDeveloperSaveMessageToDbDataSource>(
        () => AppDeveloperSaveMessageToDbDataSource(_sl()));
    _sl.registerLazySingleton<IAppDeveloperRepository>(() => AppDeveloperRepository(_sl()));
    _sl.registerLazySingleton(() => AppDeveloperSaveMessageToDbUseCase(_sl()));
    _sl.registerFactory(() => AppDeveloperCubit(_sl()));
  }

  Future<void> _initOnBoardCubit() async {
    _sl.registerFactory(() => OnBoardCubit(_sl()));
  }

  Future<void> _initSplashCubit() async {
    _sl.registerFactory(() => SplashCubit(_sl()));
  }

  Future<void> _initSharh() async {
    _sl.registerLazySingleton<ISharhDatabaseManager>(() => SharhDatabaseManager());
    _sl.registerLazySingleton<ISharhDataSource>(() => SharhDataSource(_sl()));
    _sl.registerLazySingleton<ISharhRepository>(() => SharhRepository(_sl()));
    _sl.registerLazySingleton<SharhCubit>(() => SharhCubit(_sl()));
  }

  Future<void> _initAppInitialization() async {
    _sl.registerLazySingleton(() => AppInitializationCubit(_sl()));
    appInitializationCubit = _sl<AppInitializationCubit>();
  }
}
