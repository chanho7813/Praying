// bible_verse_card.dart
//
// 역할: 감지된 성경 구절을 카드 형태로 표시하는 위젯.
//       좌측 강조선 + 참조명 + 말씀 본문. 탭 시 한/영 전환.
// 주요 클래스: BibleVerseCard
// 연관 파일: lib/services/bible_reference_parser.dart, lib/services/bible_service.dart
import 'package:flutter/material.dart';
import '../services/bible_reference_parser.dart';
import '../services/bible_service.dart';
import '../themes/ui_colors.dart';
import '../l10n/app_strings.dart';

/// BibleVerseCard
///
/// 역할: 단일 BibleReference에 대한 말씀 본문을 카드로 표시한다.
class BibleVerseCard extends StatefulWidget {
  final BibleReference reference;
  final BibleService bibleService;
  final int? maxLines;
  final bool collapsed;

  const BibleVerseCard({
    super.key,
    required this.reference,
    required this.bibleService,
    this.maxLines,
    this.collapsed = false,
  });

  @override
  State<BibleVerseCard> createState() => _BibleVerseCardState();
}

class _BibleVerseCardState extends State<BibleVerseCard> {
  bool _showNiv = false;
  String? _nivText;
  bool _nivLoading = false;
  late bool _expanded;

  String? get _krvText => widget.bibleService.getVersesKrv(
        widget.reference.bookName,
        widget.reference.chapter,
        widget.reference.verses,
      );

  Future<void> _toggleTranslation() async {
    if (!_showNiv) {
      // KRV → NIV 전환
      if (!widget.bibleService.isNivLoaded) {
        setState(() => _nivLoading = true);
        await widget.bibleService.ensureNivLoaded();
        if (!mounted) return;
        setState(() => _nivLoading = false);
      }
      _nivText = widget.bibleService.getVersesNiv(
        widget.reference.bookName,
        widget.reference.chapter,
        widget.reference.verses,
      );
    }
    setState(() => _showNiv = !_showNiv);
  }

  @override
  void initState() {
    super.initState();
    _expanded = !widget.collapsed;
  }

  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final verseText = _showNiv ? _nivText : _krvText;
    final translationLabel = _showNiv ? 'NIV' : 'KRV';
    final ref = widget.reference;

    // NIV일 때 영어 책 이름 표시
    final displayBook = _showNiv
        ? (BibleService.korToEng[ref.bookName] ?? ref.bookName)
        : ref.bookName;
    final displayRef = _showNiv
        ? '$displayBook ${ref.chapter}:${ref.verses.length == 1 ? '${ref.verses.first}' : '${ref.verses.first}-${ref.verses.last}'}'
        : ref.displayReference;

    return Padding(
      padding: EdgeInsets.zero,
      child: GestureDetector(
        behavior: widget.collapsed ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
        onTap: widget.collapsed ? () => setState(() => _expanded = !_expanded) : null,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // [좌측 강조선]
              Container(
                width: 3,
                decoration: BoxDecoration(
                  color: primaryColor.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              // [내용]
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // [헤더: 참조명 + 번역본 토글]
                    Row(
                      children: [
                        Icon(Icons.menu_book_rounded,
                            size: 14, color: primaryColor.withValues(alpha: 0.7)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            displayRef,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: primaryColor,
                            ),
                          ),
                        ),
                        // [번역본 토글 버튼]
                          GestureDetector(
                            onTap: _toggleTranslation,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: primaryColor.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: _nivLoading
                                  ? SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                        color: primaryColor,
                                      ),
                                    )
                                  : Text(
                                      translationLabel,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: primaryColor,
                                      ),
                                    ),
                            ),
                          ),
                      ],
                    ),
                    // [말씀 본문 — 펼쳐진 상태에서만]
                    if (_expanded) ...[
                      const SizedBox(height: 6),
                      Text(
                        verseText ?? S.verseNotFound,
                        maxLines: widget.maxLines,
                        overflow: widget.maxLines != null ? TextOverflow.ellipsis : null,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.6,
                          color: uiColors.cardBodyText,
                          fontStyle:
                              verseText == null ? FontStyle.italic : FontStyle.normal,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
