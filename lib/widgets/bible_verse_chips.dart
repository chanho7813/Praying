/// bible_verse_chips.dart
///
/// 역할: 기도 목록 카드에서 감지된 성경 참조를 작은 칩으로 표시한다.
/// 주요 클래스: BibleVerseChips
/// 연관 파일: lib/services/bible_reference_parser.dart
import 'package:flutter/material.dart';
import '../services/bible_reference_parser.dart';

/// BibleVerseChips
///
/// 역할: BibleReference 목록을 가로 스크롤 가능한 작은 칩 행으로 표시한다.
class BibleVerseChips extends StatelessWidget {
  final List<BibleReference> references;

  const BibleVerseChips({Key? key, required this.references}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (references.isEmpty) return const SizedBox.shrink();

    final primaryColor = Theme.of(context).colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: references.map((ref) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: primaryColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.menu_book_rounded,
                    size: 11, color: primaryColor.withValues(alpha: 0.7)),
                const SizedBox(width: 4),
                Text(
                  ref.displayReference,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}
