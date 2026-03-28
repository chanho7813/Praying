// prayer_list_page.dart
//
// 역할: 기도 제목 목록을 표시하는 메인 페이지.
//       전체/진행 중/응답됨 필터, 기도 제목 추가/편집/삭제/상태 변경을 지원한다.
// 주요 클래스: PrayerListPage, _PrayerListPageState
// 연관 파일: lib/services/data_service.dart, lib/models/prayer_topic.dart,
//            lib/screens/add_prayer_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/prayer_topic.dart';
import '../l10n/app_strings.dart';
import '../themes/ui_colors.dart';
import '../widgets/page_header.dart';
import '../widgets/bible_verse_card.dart';
import '../services/bible_reference_parser.dart';
import 'add_prayer_page.dart';

/// PrayerListPage
///
/// 역할: 기도 제목 목록 화면의 StatefulWidget.
///       상단 필터 칩과 기도 제목 카드 리스트를 표시한다.
class PrayerListPage extends StatefulWidget {
  /// 카테고리: 'praise', 'thanks', 'intercession', 'confession', 'petition'
  final String category;

  const PrayerListPage({super.key, required this.category});

  @override
  State<PrayerListPage> createState() => _PrayerListPageState();
}

class _PrayerListPageState extends State<PrayerListPage> {
  // 현재 선택된 태그 필터 (null이면 전체)
  String? _tagFilter;
  // 멀티탭 감지용
  int _tapCount = 0;
  String? _lastTapId;
  Timer? _tapTimer;

  /// _categoryIcon
  ///
  /// 역할: 카테고리에 맞는 아이콘을 반환한다.
  static IconData _categoryIcon(String category) {
    switch (category) {
      case 'praise':       return Icons.music_note_rounded;
      case 'thanks':       return Icons.favorite_rounded;
      case 'intercession': return Icons.people_rounded;
      case 'confession':   return Icons.person_rounded;
      case 'petition':     return Icons.front_hand_rounded;
      default:             return Icons.volunteer_activism_rounded;
    }
  }

  /// _getFilteredPrayers
  ///
  /// 역할: 현재 필터에 따라 기도 제목 목록을 반환한다.
  List<PrayerTopic> _getFilteredPrayers() {
    var prayers = dataService.getPrayersByCategory(widget.category);
    if (_tagFilter != null) {
      prayers = prayers.where((p) => p.tags.contains(_tagFilter)).toList();
    }
    return prayers;
  }

  /// _navigateToAdd
  ///
  /// 역할: 기도 제목 추가 페이지로 이동하고, 돌아오면 목록을 새로고침한다.
  Future<void> _navigateToAdd() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddPrayerPage(category: widget.category)),
    );
    if (result == true) setState(() {});
  }

  /// _navigateToEdit
  ///
  /// 역할: 기도 제목 편집 페이지로 이동하고, 돌아오면 목록을 새로고침한다.
  Future<void> _navigateToEdit(PrayerTopic prayer) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddPrayerPage(category: widget.category, prayer: prayer)),
    );
    if (result == true) setState(() {});
  }

  /// _deletePrayer
  ///
  /// 역할: 삭제 확인 다이얼로그를 표시하고, 확인 시 기도 제목을 삭제한다.
  Future<void> _deletePrayer(PrayerTopic prayer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(S.deleteConfirm),
        content: Text(S.deleteConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(S.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(S.delete, style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await dataService.deletePrayer(prayer.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(S.prayerDeleted)),
      );
      setState(() {});
    }
  }

  /// _formatDate
  ///
  /// 역할: DateTime을 'YYYY.MM.DD' 형식으로 변환한다.
  String _formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final uiColors = context.uiColors;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final prayers = _getFilteredPrayers();

    final allTags = dataService.getAllTags(widget.category);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: GestureDetector(
        onHorizontalDragEnd: (details) {
          if (allTags.isEmpty) return;
          final tagList = <String?>[null, ...allTags];
          final currentIndex = tagList.indexOf(_tagFilter);
          int nextIndex;
          if (details.velocity.pixelsPerSecond.dx < -200) {
            nextIndex = (currentIndex + 1) % tagList.length;
          } else if (details.velocity.pixelsPerSecond.dx > 200) {
            nextIndex = (currentIndex - 1 + tagList.length) % tagList.length;
          } else {
            return;
          }
          setState(() => _tagFilter = tagList[nextIndex]);
        },
        child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // [페이지 헤더]
            PageHeader(
              title: S.categoryTitle(widget.category),
              subtitle: S.categorySubtitle(widget.category),
              icon: _categoryIcon(widget.category),
            ),

            // [태그 필터 칩]
            Builder(builder: (_) {
              if (allTags.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildTagFilterChip(null, S.allPrayers, uiColors, primaryColor),
                      const SizedBox(width: 8),
                      ...allTags.map((tag) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: _buildTagFilterChip(tag, tag, uiColors, primaryColor),
                      )),
                    ],
                  ),
                ),
              );
            }),

            // [카운트 + 추가 버튼]
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Text(
                    S.prayerCount(prayers.length),
                    style: TextStyle(fontSize: 13, color: uiColors.sectionCount),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _navigateToAdd,
                    child: Icon(
                      Icons.add,
                      size: 20,
                      color: uiColors.cardTitle,
                    ),
                  ),
                ],
              ),
            ),

            // [기도 제목 목록 또는 빈 상태]
            if (prayers.isEmpty)
              _buildEmptyState(uiColors)
            else
              ...prayers.map((prayer) => _buildPrayerCard(prayer, uiColors, primaryColor)),
          ],
        ),
      ),
      ),
    );
  }

  /// _buildTagFilterChip
  Widget _buildTagFilterChip(
    String? tag,
    String label,
    UIColors uiColors,
    Color primaryColor,
  ) {
    final isSelected = _tagFilter == tag;
    return GestureDetector(
      onTap: () => setState(() => _tagFilter = tag),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withValues(alpha: 0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryColor : uiColors.cardBorder,
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? primaryColor : uiColors.chipText,
          ),
        ),
      ),
    );
  }

  /// _buildEmptyState
  ///
  /// 역할: 기도 제목이 없을 때 빈 상태 안내를 표시한다.
  Widget _buildEmptyState(UIColors uiColors) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 80),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: uiColors.emptyStateIconBackground(),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _categoryIcon(widget.category),
                size: 48,
                color: uiColors.emptyStateIcon,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              S.noPrayersYet,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: uiColors.emptyStateText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              S.addFirstPrayer,
              style: TextStyle(
                fontSize: 14,
                color: uiColors.disabledText,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// _buildPrayerCard
  ///
  /// 역할: 개별 기도 제목 카드를 렌더링한다.
  ///       탭: 편집, 길게 누르기: 팝업 메뉴 (응답 토글, 삭제)
  Widget _buildPrayerCard(
    PrayerTopic prayer,
    UIColors uiColors,
    Color primaryColor,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: () {
          if (_lastTapId == prayer.id) {
            _tapCount++;
          } else {
            _tapCount = 1;
            _lastTapId = prayer.id;
          }
          _tapTimer?.cancel();
          _tapTimer = Timer(const Duration(milliseconds: 300), () {
            if (_tapCount == 2) {
              dataService.incrementPrayed(prayer.id).then((_) => setState(() {}));
            } else if (_tapCount >= 3 && prayer.prayedCount > 0) {
              final updated = prayer.copyWith(prayedCount: prayer.prayedCount - 1);
              dataService.updatePrayer(updated).then((_) => setState(() {}));
            }
            _tapCount = 0;
            _lastTapId = null;
          });
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: uiColors.cardBackground,
            borderRadius: BorderRadius.circular(20),
            boxShadow: uiColors.cardShadows,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // [태그 + ⋮ 메뉴]
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: prayer.tags.isNotEmpty
                        ? Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: prayer.tags.map((tag) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: primaryColor.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                tag,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: primaryColor.withValues(alpha: 0.7),
                                ),
                              ),
                            )).toList(),
                          )
                        : const SizedBox.shrink(),
                  ),
                  GestureDetector(
                    onTapDown: (details) {
                      final position = details.globalPosition;
                      showMenu<String>(
                        context: context,
                        position: RelativeRect.fromLTRB(
                          position.dx, position.dy, position.dx, position.dy,
                        ),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        items: [
                          PopupMenuItem(
                            value: 'edit',
                            child: Row(
                              children: [
                                Icon(Icons.edit_outlined, size: 20, color: primaryColor),
                                const SizedBox(width: 8),
                                Text(S.edit),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: [
                                const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                                const SizedBox(width: 8),
                                Text(S.delete, style: const TextStyle(color: Colors.red)),
                              ],
                            ),
                          ),
                        ],
                      ).then((value) {
                        if (value == 'edit') _navigateToEdit(prayer);
                        if (value == 'delete') _deletePrayer(prayer);
                      });
                    },
                    child: Icon(Icons.more_vert, color: uiColors.listTileTrailingIcon, size: 20),
                  ),
                ],
              ),
              if (prayer.tags.isNotEmpty) const SizedBox(height: 6),
              // [제목 + 체크 표시]
              Row(
                children: [
                  Expanded(
                    child: Text(
                      prayer.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: uiColors.cardTitle,
                      ),
                    ),
                  ),
                  if (prayer.prayedCount > 0) ...[
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.check_circle_rounded,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '×${prayer.prayedCount}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ],
              ),
              // [내용]
              if (prayer.content.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  prayer.content,
                  style: TextStyle(
                    fontSize: 14,
                    color: uiColors.cardSubtitle,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              // [성경 말씀 카드]
              if (prayer.content.isNotEmpty)
                Builder(builder: (_) {
                  final refs = BibleReferenceParser.findAll(prayer.content);
                  if (refs.isEmpty) return const SizedBox.shrink();
                  return Column(
                    children: refs.map((ref) => Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: uiColors.cardBackground,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: uiColors.cardShadows,
                        ),
                        padding: const EdgeInsets.all(16),
                        child: BibleVerseCard(
                          reference: ref,
                          bibleService: bibleService,
                          collapsed: true,
                        ),
                      ),
                    )).toList(),
                  );
                }),
              // [날짜 — 오른쪽]
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _formatDate(prayer.createdAt),
                    style: TextStyle(
                      fontSize: 12,
                      color: uiColors.sectionCount,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
