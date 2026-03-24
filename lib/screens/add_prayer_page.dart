// add_prayer_page.dart
//
// 역할: 기도 제목을 추가하거나 편집하는 페이지.
//       prayer 파라미터가 null이면 추가 모드, 있으면 편집 모드로 동작한다.
// 주요 클래스: AddPrayerPage, _AddPrayerPageState
// 연관 파일: lib/services/data_service.dart, lib/models/prayer_topic.dart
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

  const AddPrayerPage({super.key, required this.category, this.prayer});

  @override
  State<AddPrayerPage> createState() => _AddPrayerPageState();
}

class _AddPrayerPageState extends State<AddPrayerPage> {
  late final TextEditingController _titleController;
  late final TextEditingController _contentController;
  late final FocusNode _contentFocus;
  bool get _isEditing => widget.prayer != null;

  // 성경 참조 감지
  List<BibleReference> _detectedRefs = [];
  Timer? _debounceTimer;

  // 태그
  late List<String> _selectedTags;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.prayer?.title ?? '');
    _contentController = TextEditingController(text: widget.prayer?.content ?? '');
    _contentFocus = FocusNode();
    _selectedTags = List.from(widget.prayer?.tags ?? []);
    _contentController.addListener(_onContentChanged);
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
    _contentFocus.dispose();
    super.dispose();
  }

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
      final updated = widget.prayer!.copyWith(
        title: title,
        content: content,
        tags: _selectedTags,
      );
      await dataService.updatePrayer(updated);
    } else {
      await dataService.addPrayer(
        category: widget.category,
        title: title,
        content: content,
        tags: _selectedTags,
      );
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(S.prayerSaved)),
    );
    Navigator.pop(context, true);
  }

  void _showTagSheet() {
    final existingTags = dataService.getAllTags(widget.category);
    final tagController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final uiColors = context.uiColors;
            final primaryColor = Theme.of(context).colorScheme.primary;

            void addNewTag() {
              final tag = tagController.text.trim();
              if (tag.isEmpty) return;
              if (!_selectedTags.contains(tag)) {
                setState(() => _selectedTags.add(tag));
                setSheetState(() {});
              }
              tagController.clear();
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // [핸들]
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // [제목]
                    Text(
                      S.addTag,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: uiColors.cardBodyText,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // [새 태그 입력]
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: tagController,
                            style: TextStyle(
                              fontSize: 15,
                              color: uiColors.cardBodyText,
                            ),
                            decoration: InputDecoration(
                              hintText: S.tagHint,
                              hintStyle: TextStyle(color: uiColors.disabledText),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: uiColors.cardBorder),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: uiColors.cardBorder),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: primaryColor),
                              ),
                              isDense: true,
                            ),
                            onSubmitted: (_) => addNewTag(),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: addNewTag,
                          icon: Icon(Icons.add_circle, color: primaryColor, size: 32),
                        ),
                      ],
                    ),

                    // [기존 태그 목록]
                    if (existingTags.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        S.tags,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: uiColors.cardSubtitle,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: existingTags.map((tag) {
                          final isSelected = _selectedTags.contains(tag);
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  _selectedTags.remove(tag);
                                } else {
                                  _selectedTags.add(tag);
                                }
                              });
                              setSheetState(() {});
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? primaryColor
                                    : uiColors.chipBackground,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? Colors.white
                                      : uiColors.chipText,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final topPadding = MediaQuery.of(context).padding.top;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          // [상단 바: X 닫기 + 저장]
          Padding(
            padding: EdgeInsets.only(top: topPadding + 8, left: 8, right: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: Icon(Icons.close, color: uiColors.cardBodyText),
                  onPressed: () => Navigator.pop(context),
                ),
                TextButton(
                  onPressed: _save,
                  style: TextButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: Text(
                    S.save,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // [입력 영역]
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // [태그 섹션]
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ..._selectedTags.map((tag) => Container(
                        padding: const EdgeInsets.only(left: 12, right: 4, top: 6, bottom: 6),
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              tag,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: primaryColor,
                              ),
                            ),
                            const SizedBox(width: 2),
                            GestureDetector(
                              onTap: () => setState(() => _selectedTags.remove(tag)),
                              child: Icon(
                                Icons.close_rounded,
                                size: 16,
                                color: primaryColor.withValues(alpha: 0.5),
                              ),
                            ),
                          ],
                        ),
                      )),
                      GestureDetector(
                        onTap: _showTagSheet,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: uiColors.cardBorder,
                              width: 1.5,
                            ),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add, size: 16, color: uiColors.disabledText),
                              const SizedBox(width: 4),
                              Text(
                                S.addTag,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: uiColors.disabledText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  Divider(color: uiColors.cardBorder, height: 1),
                  const SizedBox(height: 16),

                  // [제목 입력 — 크게]
                  TextField(
                    controller: _titleController,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: uiColors.cardBodyText,
                      height: 1.3,
                    ),
                    decoration: InputDecoration(
                      hintText: S.prayerTitleHint,
                      hintStyle: TextStyle(
                        color: uiColors.disabledText,
                        fontWeight: FontWeight.w700,
                        fontSize: 26,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) => _contentFocus.requestFocus(),
                  ),

                  const SizedBox(height: 16),
                  Divider(color: uiColors.cardBorder, height: 1),
                  const SizedBox(height: 16),

                  // [내용 입력 — 자유롭게]
                  TextField(
                    controller: _contentController,
                    focusNode: _contentFocus,
                    maxLines: null,
                    minLines: 12,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.7,
                      color: uiColors.cardBodyText,
                    ),
                    decoration: InputDecoration(
                      hintText: S.prayerContentHint,
                      hintStyle: TextStyle(
                        color: uiColors.disabledText,
                        height: 1.7,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),

                  // [감지된 성경 말씀]
                  if (_detectedRefs.isNotEmpty) ...[
                    const SizedBox(height: 32),
                    Divider(color: uiColors.cardBorder, height: 1),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Icon(Icons.menu_book_rounded,
                            size: 15, color: primaryColor.withValues(alpha: 0.6)),
                        const SizedBox(width: 6),
                        Text(
                          S.bibleVerses,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: primaryColor.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ...List.generate(_detectedRefs.length, (i) {
                      return Padding(
                        padding: EdgeInsets.only(bottom: i < _detectedRefs.length - 1 ? 8 : 0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: uiColors.cardBackground,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: uiColors.cardShadows,
                          ),
                          padding: const EdgeInsets.all(16),
                          child: BibleVerseCard(
                            reference: _detectedRefs[i],
                            bibleService: bibleService,
                          ),
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
