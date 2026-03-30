// data_service.dart
//
// 역할: Hive 기반 로컬 데이터 영속화 서비스.
//       기도 제목 CRUD, 설정(테마/언어) 저장·조회를 담당한다.
// 주요 클래스: DataService
// 연관 파일: lib/models/prayer_topic.dart, lib/main.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/prayer_topic.dart';

/// DataService
///
/// 역할: 앱의 모든 데이터를 Hive Box를 통해 관리하는 싱글턴 서비스.
///       prayers Box에 기도 제목, settings Box에 테마/언어 설정을 저장한다.
class DataService {
  late Box<PrayerTopic> _prayersBox;
  late Box _settingsBox;
  final _uuid = const Uuid();

  /// init
  ///
  /// 역할: Hive를 초기화하고 TypeAdapter를 등록한 뒤, Box들을 연다.
  Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(PrayerTopicAdapter());
    _prayersBox = await Hive.openBox<PrayerTopic>('prayers');
    _settingsBox = await Hive.openBox('settings');
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // 기도 제목 CRUD
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// getAllPrayers
  ///
  /// 역할: 모든 기도 제목을 생성일 역순(최신순)으로 반환한다.
  List<PrayerTopic> getAllPrayers() {
    final prayers = _prayersBox.values.toList();
    prayers.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return prayers;
  }

  /// getPrayersByCategory
  ///
  /// 역할: 특정 카테고리의 기도 제목을 최신순으로 반환한다.
  List<PrayerTopic> getPrayersByCategory(String category) {
    return getAllPrayers().where((p) => p.category == category).toList();
  }

  /// getActivePrayersByCategory
  ///
  /// 역할: 특정 카테고리의 진행 중인 기도 제목만 최신순으로 반환한다.
  List<PrayerTopic> getActivePrayersByCategory(String category) {
    return getPrayersByCategory(category).where((p) => !p.isAnswered).toList();
  }

  /// getAnsweredPrayersByCategory
  ///
  /// 역할: 특정 카테고리의 응답된 기도 제목만 최신순으로 반환한다.
  List<PrayerTopic> getAnsweredPrayersByCategory(String category) {
    return getPrayersByCategory(category).where((p) => p.isAnswered).toList();
  }

  /// addPrayer
  ///
  /// 역할: 새 기도 제목을 생성하여 Hive에 저장한다.
  Future<PrayerTopic> addPrayer({
    required String category,
    required String title,
    String content = '',
    List<String> tags = const [],
  }) async {
    final prayer = PrayerTopic(
      id: _uuid.v4(),
      category: category,
      title: title,
      content: content,
      createdAt: DateTime.now(),
      tags: tags,
    );
    await _prayersBox.put(prayer.id, prayer);
    return prayer;
  }

  /// updatePrayer
  ///
  /// 역할: 기존 기도 제목을 업데이트한다.
  Future<void> updatePrayer(PrayerTopic prayer) async {
    await _prayersBox.put(prayer.id, prayer);
  }

  /// deletePrayer
  ///
  /// 역할: 기도 제목을 ID로 삭제한다.
  Future<void> deletePrayer(String id) async {
    await _prayersBox.delete(id);
  }

  /// toggleAnswered
  ///
  /// 역할: 기도 제목의 응답 상태를 토글한다.
  Future<PrayerTopic?> toggleAnswered(String id) async {
    final prayer = _prayersBox.get(id);
    if (prayer == null) return null;

    final updated = prayer.copyWith(
      isAnswered: !prayer.isAnswered,
      answeredAt: !prayer.isAnswered ? DateTime.now() : null,
    );
    await _prayersBox.put(id, updated);
    return updated;
  }

  /// incrementPrayed
  ///
  /// 역할: 기도 횟수를 1 증가시킨다.
  Future<PrayerTopic?> incrementPrayed(String id) async {
    final prayer = _prayersBox.get(id);
    if (prayer == null) return null;

    final updated = prayer.copyWith(prayedCount: prayer.prayedCount + 1);
    await _prayersBox.put(id, updated);
    return updated;
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // 태그
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// getAllTags — 해당 카테고리에서 사용된 모든 고유 태그 반환
  List<String> getAllTags(String category) {
    final tags = <String>{};
    for (final p in getPrayersByCategory(category)) {
      tags.addAll(p.tags);
    }
    final sorted = tags.toList()..sort();
    return sorted;
  }

  /// getPrayersByTag — 특정 카테고리에서 특정 태그가 있는 기도 목록
  List<PrayerTopic> getPrayersByTag(String category, String tag) {
    return getPrayersByCategory(category)
        .where((p) => p.tags.contains(tag))
        .toList();
  }

  /// getGroups — 카테고리의 그룹 목록 (각 기도제목의 첫 번째 태그)
  List<String> getGroups(String category) {
    final groups = <String>{};
    for (final p in getPrayersByCategory(category)) {
      if (p.tags.isNotEmpty) groups.add(p.tags.first);
    }
    return groups.toList()..sort();
  }

  /// getSubTags — 특정 카테고리+그룹 내 하위 태그 목록 (두 번째 태그)
  List<String> getSubTags(String category, String group) {
    final subs = <String>{};
    for (final p in getPrayersByCategory(category)) {
      if (p.tags.isNotEmpty && p.tags.first == group && p.tags.length > 1) {
        subs.add(p.tags[1]);
      }
    }
    return subs.toList()..sort();
  }

  /// getPrayersByGroup — 특정 카테고리+그룹의 기도제목
  List<PrayerTopic> getPrayersByGroup(String category, String group) {
    return getPrayersByCategory(category)
        .where((p) => p.tags.isNotEmpty && p.tags.first == group)
        .toList();
  }

  /// getPrayersByGroupAndSub — 특정 카테고리+그룹+하위태그의 기도제목
  List<PrayerTopic> getPrayersByGroupAndSub(String category, String group, String sub) {
    return getPrayersByGroup(category, group)
        .where((p) => p.tags.length > 1 && p.tags[1] == sub)
        .toList();
  }

  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  // 설정 관리
  // ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  /// getCurrentTheme — 현재 테마 이름 반환 (기본: 'white')
  String getCurrentTheme() => _settingsBox.get('theme', defaultValue: 'white');

  /// setTheme — 테마 이름 저장
  Future<void> setTheme(String themeName) async {
    await _settingsBox.put('theme', themeName);
  }

  /// getLanguage — 현재 언어 코드 반환 (기본: 'ko')
  String getLanguage() => _settingsBox.get('language', defaultValue: 'ko');

  /// setLanguage — 언어 코드 저장
  Future<void> setLanguage(String lang) async {
    await _settingsBox.put('language', lang);
  }
}
