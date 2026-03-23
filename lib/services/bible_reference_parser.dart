/// bible_reference_parser.dart
///
/// 역할: 자유 텍스트에서 성경 구절 참조를 감지하고 파싱한다.
///       정식 이름(요한복음)과 축약 이름(요) 모두 지원하며,
///       범위(3:5-6), 쉼표(4:6,7), 상/하 표기를 처리한다.
/// 주요 클래스: BibleReference, BibleReferenceParser
/// 연관 파일: lib/data/bible_book_names.dart
import '../data/bible_book_names.dart';

/// BibleReference — 감지된 성경 참조 하나를 나타내는 데이터 클래스
class BibleReference {
  /// 정식 한국어 책 이름 (예: '요한복음')
  final String bookName;

  /// 장 번호
  final int chapter;

  /// 절 번호 목록 (범위 확장 포함)
  final List<int> verses;

  /// 상/하 표기 (null이면 전체)
  final String? portion;

  /// 원문에서 매칭된 문자열
  final String originalText;

  const BibleReference({
    required this.bookName,
    required this.chapter,
    required this.verses,
    this.portion,
    required this.originalText,
  });

  /// 참조 표시 문자열 (예: '요한복음 3:16', '시편 23:1-3')
  String get displayReference {
    if (verses.isEmpty) return '$bookName $chapter';
    if (verses.length == 1) return '$bookName $chapter:${verses.first}';

    // 연속 범위인지 확인
    bool isConsecutive = true;
    for (int i = 1; i < verses.length; i++) {
      if (verses[i] != verses[i - 1] + 1) {
        isConsecutive = false;
        break;
      }
    }

    if (isConsecutive) {
      return '$bookName $chapter:${verses.first}-${verses.last}';
    }
    return '$bookName $chapter:${verses.join(',')}';
  }
}

/// BibleReferenceParser — 자유 텍스트에서 성경 참조를 찾아내는 파서
class BibleReferenceParser {
  BibleReferenceParser._();

  static RegExp? _cachedRegex;

  /// _buildRegex — 정식 이름 + 축약 이름을 모두 포함하는 정규식 생성 (길이 역순)
  static RegExp _getRegex() {
    if (_cachedRegex != null) return _cachedRegex!;

    // 모든 이름을 길이 역순으로 정렬 (긴 이름 우선 매칭)
    final allNames = <String>[
      ...BibleBookNames.allBooks,
      ...BibleBookNames.abbreviations.keys,
    ];
    allNames.sort((a, b) => b.length.compareTo(a.length));

    // 특수문자 이스케이프
    final escaped = allNames.map((n) => RegExp.escape(n)).join('|');

    // 패턴: (책이름)\s*(\d+)\s*[:장]\s*(\d+)([-~,\d상하절\s]*)
    _cachedRegex = RegExp(
      '($escaped)\\s*(\\d+)\\s*[:장]\\s*(\\d+[상하]?(?:\\s*[-~,]\\s*\\d+[상하]?)*)',
    );
    return _cachedRegex!;
  }

  /// findAll — 텍스트에서 모든 성경 참조를 찾아 반환한다.
  static List<BibleReference> findAll(String text) {
    if (text.isEmpty) return [];

    final regex = _getRegex();
    final matches = regex.allMatches(text);
    final results = <BibleReference>[];

    for (final match in matches) {
      final rawBook = match.group(1)!;
      final chapter = int.parse(match.group(2)!);
      final verseStr = match.group(3)!;

      // 축약 이름을 정식 이름으로 변환
      final bookName = BibleBookNames.resolve(rawBook);
      if (bookName == null) continue;

      // 상/하 추출
      String? portion;
      final portionMatch = RegExp(r'([상하])$').firstMatch(verseStr);
      if (portionMatch != null) {
        portion = portionMatch.group(1);
      }

      // 절 번호 파싱 (쉼표 분리 → 범위 확장)
      final verses = <int>[];
      for (final part in verseStr.split(',')) {
        final rangeParts = part.split(RegExp(r'[-~]'));
        if (rangeParts.length == 2) {
          final start = _extractInt(rangeParts[0]);
          final end = _extractInt(rangeParts[1]);
          if (start != null && end != null) {
            for (var i = start; i <= end; i++) {
              verses.add(i);
            }
          }
        } else {
          final v = _extractInt(part);
          if (v != null) verses.add(v);
        }
      }

      if (verses.isEmpty) continue;

      results.add(BibleReference(
        bookName: bookName,
        chapter: chapter,
        verses: verses,
        portion: portion,
        originalText: match.group(0)!,
      ));
    }

    return results;
  }

  /// 숫자만 추출 (예: "9상" → 9)
  static int? _extractInt(String s) =>
      int.tryParse(s.trim().replaceAll(RegExp(r'[^0-9]'), ''));
}
