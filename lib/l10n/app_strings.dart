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
  static String get prayers  => _en ? 'Prayers'  : '기도';
  static String get settings => _en ? 'Settings' : '설정';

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
  static String get prayerListTitle    => _en ? 'My Prayers'                        : '나의 기도';
  static String get prayerListSubtitle => _en ? 'Bring your requests before God'    : '기도 제목을 하나님께 올려드리세요';
  static String get noPrayersYet       => _en ? 'No prayer requests yet'            : '아직 기도 제목이 없습니다';
  static String get addFirstPrayer     => _en ? 'Tap + to add your first prayer'    : '+ 버튼을 눌러 첫 기도 제목을 추가하세요';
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
