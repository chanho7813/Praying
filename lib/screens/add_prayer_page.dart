/// add_prayer_page.dart
///
/// 역할: 기도 제목을 추가하거나 편집하는 페이지.
///       prayer 파라미터가 null이면 추가 모드, 있으면 편집 모드로 동작한다.
/// 주요 클래스: AddPrayerPage, _AddPrayerPageState
/// 연관 파일: lib/services/data_service.dart, lib/models/prayer_topic.dart
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/prayer_topic.dart';
import '../l10n/app_strings.dart';
import '../themes/ui_colors.dart';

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

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.prayer?.title ?? '');
    _contentController = TextEditingController(text: widget.prayer?.content ?? '');
  }

  @override
  void dispose() {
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
          ],
        ),
      ),
    );
  }
}
