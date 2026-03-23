/// add_prayer_page.dart
///
/// 역할: 기도 제목을 추가하거나 편집하는 페이지.
///       prayer 파라미터가 null이면 추가 모드, 있으면 편집 모드로 동작한다.
/// 주요 클래스: AddPrayerPage, _AddPrayerPageState
/// 연관 파일: lib/services/data_service.dart, lib/models/prayer_topic.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/prayer_topic.dart';
import '../l10n/app_strings.dart';
import '../themes/ui_colors.dart';
import '../services/bible_reference_parser.dart';
import '../widgets/bible_verse_card.dart';

/// AddPrayerPage
///
/// 역할: 기도 제목 추가/편집 화면.
class AddPrayerPage extends StatefulWidget {
  /// 카테고리 (추가 모드에서 사용)
  final String category;

  /// null이면 추가 모드, 있으면 편집 모드
  final PrayerTopic? prayer;

  const AddPrayerPage({Key? key, required this.category, this.prayer}) : super(key: key);

  @override
  State<AddPrayerPage> createState() => _AddPrayerPageState();
}

class _AddPrayerPageState extends State<AddPrayerPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  bool get _isEditing => widget.prayer != null;

  // 성경 참조 감지
  List<BibleReference> _detectedRefs = [];
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.prayer?.title ?? '');
    _contentController = TextEditingController(text: widget.prayer?.content ?? '');
    _contentController.addListener(_onContentChanged);
    // 초기 내용에서 참조 감지
    _detectReferences(_contentController.text);
  }

  void _onContentChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _detectReferences(_contentController.text);
    });
  }

  void _detectReferences(String text) {
    final refs = BibleReferenceParser.findAll(text);
    if (mounted) setState(() => _detectedRefs = refs);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _contentController.removeListener(_onContentChanged);
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  /// _save
  ///
  /// 역할: 입력값을 검증한 후 기도 제목을 저장(추가 또는 수정)하고 이전 화면으로 돌아간다.
  Future<void> _save() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.titleRequired)),
      );
      return;
    }

    final content = _contentController.text.trim();

    if (_isEditing) {
      // [편집 모드]: 기존 기도 제목 업데이트
      final updated = widget.prayer!.copyWith(
        title: title,
        content: content,
      );
      await dataService.updatePrayer(updated);
    } else {
      // [추가 모드]: 새 기도 제목 생성
      await dataService.addPrayer(category: widget.category, title: title, content: content);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.prayerSaved)),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(_isEditing ? S.editPrayer : S.addPrayer),
        actions: [
          // [저장 버튼]
          TextButton(
            onPressed: _save,
            child: Text(
              S.save,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: primaryColor,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // [제목 입력 필드]
            Container(
              decoration: BoxDecoration(
                color: uiColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: uiColors.cardShadows,
              ),
              child: TextField(
                controller: _titleController,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: uiColors.cardBodyText,
                ),
                decoration: InputDecoration(
                  hintText: S.prayerTitleHint,
                  hintStyle: TextStyle(color: uiColors.disabledText),
                  contentPadding: const EdgeInsets.all(16),
                  border: InputBorder.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // [내용 입력 필드]
            Container(
              decoration: BoxDecoration(
                color: uiColors.cardBackground,
                borderRadius: BorderRadius.circular(16),
                boxShadow: uiColors.cardShadows,
              ),
              child: TextField(
                controller: _contentController,
                maxLines: 8,
                style: TextStyle(
                  fontSize: 15,
                  color: uiColors.cardBodyText,
                ),
                decoration: InputDecoration(
                  hintText: S.prayerContentHint,
                  hintStyle: TextStyle(color: uiColors.disabledText),
                  contentPadding: const EdgeInsets.all(16),
                  border: InputBorder.none,
                ),
              ),
            ),

            // [감지된 성경 말씀]
            if (_detectedRefs.isNotEmpty) ...[
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.menu_book_rounded,
                      size: 16, color: primaryColor.withValues(alpha: 0.7)),
                  const SizedBox(width: 6),
                  Text(
                    S.bibleVerses,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: primaryColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: uiColors.cardBackground,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: uiColors.cardShadows,
                ),
                child: Column(
                  children: _detectedRefs
                      .map((ref) => BibleVerseCard(
                            reference: ref,
                            bibleService: bibleService,
                          ))
                      .toList(),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
