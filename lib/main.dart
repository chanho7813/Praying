// main.dart
//
// 역할: Praying 앱의 진입점.
//       Hive 초기화, 전역 상태(테마/언어) 설정, 2탭 메인 화면을 구성한다.
// 주요 클래스: MyApp, MainPage
// 연관 파일: lib/services/data_service.dart, lib/screens/*.dart,
//            lib/themes/color_themes.dart, lib/l10n/app_strings.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'services/data_service.dart';
import 'services/bible_service.dart';
import 'themes/color_themes.dart';
import 'l10n/app_strings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/splash_screen.dart';
import 'utils/import_calvary_prayers.dart';
import 'screens/group_list_page.dart';
import 'screens/settings_page.dart';

/// 전역 DataService 싱글턴
late DataService dataService;

/// 전역 BibleService 싱글턴
late BibleService bibleService;

/// 전역 테마 상태 — ValueListenableBuilder로 앱 전체 테마 즉시 반영
final ValueNotifier<AppColorTheme> themeNotifier =
    ValueNotifier<AppColorTheme>(AppColorThemes.white);

/// main
///
/// 역할: 앱 부트스트랩 — DataService 초기화 후 MyApp을 실행한다.
void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // [DataService 초기화]: Hive 초기화 + Box 열기
  dataService = DataService();
  await dataService.init();

  // [BibleService 초기화]: KRV 성경 JSON 로드
  bibleService = BibleService();
  await bibleService.init();

  // [공유 테마 설정]: 공유 패키지에 테마 getter 등록
  SharedThemesConfig.currentThemeGetter = () => dataService.getCurrentTheme();

  // [테마 복원]: 저장된 테마 이름으로 themeNotifier 초기화
  final savedTheme = dataService.getCurrentTheme();
  themeNotifier.value = AppColorThemes.getByName(savedTheme) ?? AppColorThemes.white;

  // [언어 복원]: 저장된 언어 코드로 languageNotifier 초기화
  final savedLang = dataService.getLanguage();
  languageNotifier.value = savedLang;

  // [갈보리팀 기도제목 1회 import]
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getBool('calvary_imported') != true) {
    await importCalvaryPrayers();
    await prefs.setBool('calvary_imported', true);
  }

  // [갈보리팀 태그 마이그레이션] '26년','1학기' 제거 → 이름이 tags[1]이 됨
  if (prefs.getBool('calvary_tags_migrated') != true) {
    final prayers = dataService.getPrayersByGroup('intercession', '갈보리팀');
    for (final p in prayers) {
      final newTags = p.tags.where((t) => t != '26년' && t != '1학기').toList();
      if (newTags.length != p.tags.length) {
        await dataService.updatePrayer(p.copyWith(tags: newTags));
      }
    }
    await prefs.setBool('calvary_tags_migrated', true);
  }

  // 네이티브 스플래시 최소 1초 유지
  await Future.delayed(const Duration(seconds: 1));
  FlutterNativeSplash.remove();

  runApp(const MyApp());
}

/// MyApp
///
/// 역할: 앱의 루트 위젯.
///       themeNotifier와 languageNotifier를 구독하여 테마/언어 변경 시
///       전체 위젯 트리를 재빌드한다.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppColorTheme>(
      valueListenable: themeNotifier,
      builder: (context, currentTheme, _) {
        return ValueListenableBuilder<String>(
          valueListenable: languageNotifier,
          builder: (context, currentLang, _) {
            return MaterialApp(
              title: 'Praying',
              debugShowCheckedModeBanner: false,
              theme: currentTheme.toThemeData(),
              home: SplashScreen(destination: () => const MainPage()),
            );
          },
        );
      },
    );
  }
}

/// MainPage
///
/// 역할: 2탭 하단 내비게이션 구조의 메인 화면.
///       탭: 기도 목록 / 설정
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  // 현재 선택된 탭 인덱스
  int _currentIndex = 0;

  // 각 탭의 GroupListPage 상태에 접근하기 위한 키
  final List<GlobalKey<GroupListPageState>> _groupKeys = List.generate(
    5, (_) => GlobalKey<GroupListPageState>(),
  );

  // 탭 페이지 목록 — IndexedStack으로 상태 유지
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      GroupListPage(key: _groupKeys[0], category: 'praise'),
      GroupListPage(key: _groupKeys[1], category: 'thanks'),
      GroupListPage(key: _groupKeys[2], category: 'intercession'),
      GroupListPage(key: _groupKeys[3], category: 'confession'),
      GroupListPage(key: _groupKeys[4], category: 'petition'),
      const SettingsPage(),
    ];
  }

  /// _onBackPressed
  ///
  /// 역할: 뒤로가기 시 앱 종료 확인 다이얼로그를 표시한다.
  /// 현재 탭의 GroupListPage가 상세 보기 중이면 목록으로 복귀, 아니면 종료 다이얼로그
  Future<bool> _onBackPressed() async {
    if (_currentIndex < 5) {
      final state = _groupKeys[_currentIndex].currentState;
      if (state != null && state.goBack()) return false;
    }
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(S.exitApp),
        content: Text(S.exitConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.exitAction),
          ),
        ],
      ),
    );
    if (result == true) {
      SystemNavigator.pop();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _onBackPressed();
      },
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          elevation: 0,
        ),
        body: IndexedStack(
          index: _currentIndex,
          children: _pages,
        ),
        bottomNavigationBar: ValueListenableBuilder<String>(
          valueListenable: languageNotifier,
          builder: (context, _, _) {
            return BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) => setState(() => _currentIndex = index),
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.music_note_rounded),
                  label: S.praise,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.favorite_rounded),
                  label: S.thanks,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.people_rounded),
                  label: S.intercession,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.person_rounded),
                  label: S.confession,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.front_hand_rounded),
                  label: S.petition,
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.tune_rounded),
                  label: S.settings,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
