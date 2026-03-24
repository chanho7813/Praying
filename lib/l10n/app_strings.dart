/// app_strings.dart
///
/// 역할: 앱 전체 UI에서 사용하는 문자열을 한국어/영어 두 언어로 제공하는 정적 다국어 클래스
/// 주요 클래스: S (정적 getter 모음), languageNotifier (언어 상태 ValueNotifier)
/// 연관 파일: lib/main.dart (언어 초기화), lib/screens/*.dart (각 화면에서 S.xxx 사용)
import 'package:flutter/foundation.dart';

/// 앱 언어 상태 — main.dart에서 초기화됨
final ValueNotifier<String> languageNotifier = ValueNotifier<String>('ko');

/// [S]
///
/// 역할: 앱 전체 UI 문자열을 현재 언어 설정에 따라 반환하는 정적 다국어 클래스
class S {
  static bool get _en => languageNotifier.value == 'en';

  // ── 하단 탭 ──────────────────────────────────────────────────
  static String get praise       => _en ? 'Praise'       : '찬양';
  static String get thanks       => _en ? 'Thanks'       : '감사';
  static String get intercession => _en ? 'Intercession' : '중보';
  static String get confession   => _en ? 'Confession'   : '자백';
  static String get petition     => _en ? 'Petition'     : '간구';
  static String get settings     => _en ? 'Settings'     : '설정';

  // ── 공통 ─────────────────────────────────────────────────────
  static String get cancel => _en ? 'Cancel' : '취소';
  static String get save   => _en ? 'Save'   : '저장';
  static String get delete => _en ? 'Delete' : '삭제';
  static String get edit   => _en ? 'Edit'   : '편집';
  static String get add    => _en ? 'Add'    : '추가';

  // ── 앱 종료 다이얼로그 ────────────────────────────────────────
  static String get exitApp     => _en ? 'Exit App'                        : '앱 종료';
  static String get exitConfirm => _en ? 'Are you sure you want to exit?'  : '정말 종료하시겠습니까?';
  static String get exitAction  => _en ? 'Exit'                            : '종료';

  // ── 기도 목록 페이지 ─────────────────────────────────────────
  static String get noPrayersYet       => _en ? 'No prayer requests yet'            : '아직 기도 제목이 없습니다';
  static String get addFirstPrayer     => _en ? 'Tap + to add your first prayer'    : '+ 버튼을 눌러 첫 기도 제목을 추가하세요';

  // ── 카테고리별 페이지 제목/부제목 ──────────────────────────────
  static String categoryTitle(String category) {
    switch (category) {
      case 'praise':       return _en ? 'Praise'       : '찬양';
      case 'thanks':       return _en ? 'Thanksgiving'  : '감사';
      case 'intercession': return _en ? 'Intercession' : '중보';
      case 'confession':   return _en ? 'Confession'   : '자백';
      case 'petition':     return _en ? 'Petition'     : '간구';
      default:             return _en ? 'Prayers'      : '기도';
    }
  }

  static String categorySubtitle(String category) {
    switch (category) {
      case 'praise':       return _en ? 'Let everything that has breath praise the LORD. (Ps 150:6)'                                                                                : '호흡이 있는 자마다 여호와를 찬양할지어다 (시편 150:6)';
      case 'thanks':       return _en ? 'Give thanks in all circumstances, for this is God\'s will for you in Christ Jesus. (1 Thess 5:18)'                                         : '범사에 감사하라 이는 그리스도 예수 안에서 너희를 향하신 하나님의 뜻이니라 (살전 5:18)';
      case 'intercession': return _en ? 'I urge, then, first of all, that requests, prayers, intercession and thanksgiving be made for everyone. (1 Tim 2:1)'                       : '그러므로 내가 첫째로 권하노니 모든 사람을 위하여 간구와 기도와 도고와 감사를 하되 (딤전 2:1)';
      case 'confession':   return _en ? 'If we confess our sins, he is faithful and just and will forgive us our sins and purify us from all unrighteousness. (1 John 1:9)'          : '만일 우리가 우리 죄를 자백하면 저는 미쁘시고 의로우사 우리 죄를 사하시며 모든 불의에서 우리를 깨끗케 하실 것이요 (요일 1:9)';
      case 'petition':     return _en ? 'Do not be anxious about anything, but in everything, by prayer and petition, with thanksgiving, present your requests to God. (Phil 4:6)'   : '아무것도 염려하지 말고 오직 모든 일에 기도와 간구로 너희 구할 것을 감사함으로 하나님께 아뢰라 (빌 4:6)';
      default:             return _en ? 'Bring your requests before God'                                                                                                             : '기도 제목을 하나님께 올려드리세요';
    }
  }
  static String prayerCount(int n)     => _en ? '$n prayer${n == 1 ? '' : 's'}'     : '기도 $n개';
  static String get allPrayers         => _en ? 'All'                               : '전체';
  static String get activePrayers      => _en ? 'Active'                            : '진행 중';
  static String get answeredPrayers    => _en ? 'Answered'                          : '응답됨';

  // ── 기도 제목 추가/편집 ──────────────────────────────────────
  static String get addPrayer        => _en ? 'Add Prayer'                      : '기도 제목 추가';
  static String get editPrayer       => _en ? 'Edit Prayer'                     : '기도 제목 편집';
  static String get prayerTitleHint  => _en ? 'Prayer title'                    : '기도 제목';
  static String get prayerContentHint=> _en ? 'Write your prayer details here...' : '기도 내용을 작성하세요...';
  static String get titleRequired    => _en ? 'Please enter a title'            : '제목을 입력해주세요';
  static String get prayerSaved      => _en ? 'Prayer saved'                    : '기도 제목이 저장되었습니다';
  static String get prayerDeleted    => _en ? 'Prayer deleted'                  : '기도 제목이 삭제되었습니다';
  static String get markAnswered     => _en ? 'Mark as Answered'                : '응답됨으로 표시';
  static String get markActive       => _en ? 'Mark as Active'                  : '진행 중으로 표시';
  static String get deleteConfirm    => _en ? 'Delete this prayer?'             : '이 기도 제목을 삭제하시겠습니까?';
  static String get deleteConfirmBody=> _en ? 'This action cannot be undone.'   : '이 작업은 되돌릴 수 없습니다.';

  // ── 성경 말씀 참조 ──────────────────────────────────────────────
  static String get bibleVerses    => _en ? 'Bible Verses'            : '성경 말씀';
  static String get verseNotFound  => _en ? 'Verse not found'         : '구절을 찾을 수 없습니다';

  // ── 설정 페이지 ───────────────────────────────────────────────
  static String get settingsTitle    => _en ? 'Settings'                  : '환경 설정';
  static String get settingsSubtitle => _en ? 'Manage your app settings'  : '앱 설정을 관리하세요';
  static String get appSettings      => _en ? 'App Settings'             : '앱 설정';
  static String get language         => _en ? 'Language'                  : '언어';
  static String get languageCurrent  => _en ? 'English'                   : '한국어';
  static String get theme            => _en ? 'Theme'                     : '테마';
  static String get selectTheme      => _en ? 'Select Theme'              : '테마 선택';
  static String get selectThemeHint  => _en ? 'Choose your preferred color theme' : '원하는 색상 테마를 선택하세요';
  static String get info             => _en ? 'Info'                      : '정보';
  static String get version          => _en ? 'Version'                   : '버전';
}
