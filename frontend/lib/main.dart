import 'package:flutter/material.dart';
import 'package:flutter_localization/flutter_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:laptrinhdidong/core/theme/app_theme.dart';
import 'package:laptrinhdidong/core/theme/theme_provider.dart';
import 'package:laptrinhdidong/core/translate/applocale/app_locale.dart';
import 'package:laptrinhdidong/core/translate/state/language_code.dart';
import 'package:laptrinhdidong/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FlutterLocalization.instance.ensureInitialized();
  runApp(
    const ProviderScope(child: MyApp())
  );
}

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  final FlutterLocalization _localization = FlutterLocalization.instance;
  @override
  void initState() {

    _localization.init(mapLocales: [
      const MapLocale('vi', AppLocale.vietnam),
      const MapLocale('en', AppLocale.english),
      const MapLocale('ko', AppLocale.korea),
      const MapLocale('ja', AppLocale.japan),
      const MapLocale('zh', AppLocale.china),
    ], initLanguageCode: 'vi');

    _localization.onTranslatedLanguage = _onTranslatedLanguageCode;



    _loadSavedLanguageCode();
    super.initState();
  }


  void _onTranslatedLanguageCode(Locale? locale) async {
    if(locale != null){
      final SharedPreferences _sharePre = await SharedPreferences.getInstance();
      _sharePre.setString('languageCode', locale.languageCode);


      ref.read(LanguageCodeProvider.notifier).state = locale.languageCode;
    }
    setState(() {});
  }



  void _loadSavedLanguageCode () async {
    final SharedPreferences _sharePre = await SharedPreferences.getInstance();
    final languageCode = _sharePre.getString('languageCode') ?? 'vi';
    ref.read(LanguageCodeProvider.notifier).state = languageCode;
  }


  @override
  Widget build(BuildContext context) {



    final currentLanguageCode = ref.watch(LanguageCodeProvider);
    final ThemeModeState = ref.watch(ThemeModeNotifierProvider);

    final router = ref.watch(GoRouterProvider);
    return
      MaterialApp.router(
      routerConfig: router,
      title: 'Flutter Demo',
      darkTheme: AppTheme.dark,
      theme: AppTheme.light,
      themeMode: ThemeModeState.themeMode,
      locale: Locale(currentLanguageCode),
      localizationsDelegates: _localization.localizationsDelegates,

      supportedLocales: _localization.supportedLocales,
      debugShowCheckedModeBanner: false,
    );
  }
}

