import 'dart:async';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/prayer_topic.dart';
import '../l10n/app_strings.dart';
import '../themes/ui_colors.dart';
import '../widgets/page_header.dart';
import '../widgets/bible_verse_card.dart';
import '../services/bible_reference_parser.dart';
import 'group_detail_page.dart';
import 'add_prayer_page.dart';

class GroupListPage extends StatefulWidget {
  final String category;

  const GroupListPage({super.key, required this.category});

  @override
  State<GroupListPage> createState() => GroupListPageState();
}

class GroupListPageState extends State<GroupListPage> {
  String? _selectedGroup;

  /// 상세 보기 중이면 목록으로 복귀하고 true 반환, 아니면 false
  bool goBack() {
    if (_selectedGroup != null) {
      setState(() => _selectedGroup = null);
      return true;
    }
    return false;
  }

  // 멀티탭 감지용
  int _tapCount = 0;
  String? _lastTapId;
  Timer? _tapTimer;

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

  Future<void> _navigateToAdd() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddPrayerPage(category: widget.category)),
    );
    if (result == true) setState(() {});
  }

  Future<void> _navigateToEdit(PrayerTopic prayer) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddPrayerPage(category: widget.category, prayer: prayer)),
    );
    if (result == true) setState(() {});
  }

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
      setState(() {});
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}.${date.month.toString().padLeft(2, '0')}.${date.day.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _tapTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 그룹 상세 뷰 (인라인 — 하단바 유지)
    if (_selectedGroup != null) {
      return GroupDetailPage(
        category: widget.category,
        group: _selectedGroup!,
        onBack: () => setState(() => _selectedGroup = null),
      );
    }

    return _buildListView(context);
  }

  Widget _buildListView(BuildContext context) {
    final uiColors = context.uiColors;
    final primaryColor = Theme.of(context).colorScheme.primary;
    final groups = dataService.getGroups(widget.category);
    final ungrouped = dataService.getPrayersByCategory(widget.category)
        .where((p) => p.tags.isEmpty)
        .toList();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeader(
              title: S.categoryTitle(widget.category),
              subtitle: S.categorySubtitle(widget.category),
              icon: _categoryIcon(widget.category),
            ),

            // 카운트 + 추가 버튼
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  Text(
                    S.prayerCount(
                      dataService.getPrayersByCategory(widget.category).length,
                    ),
                    style: TextStyle(fontSize: 13, color: uiColors.sectionCount),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: _navigateToAdd,
                    child: Icon(Icons.add, size: 20, color: uiColors.cardTitle),
                  ),
                ],
              ),
            ),

            if (groups.isEmpty && ungrouped.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 60),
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
              )
            else ...[
              // 그룹 카드 목록
              ...groups.map((group) {
                final count = dataService.getPrayersByGroup(widget.category, group).length;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedGroup = group),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: uiColors.cardBackground,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: uiColors.cardShadows,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  group,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    color: uiColors.cardTitle,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '기도 $count개',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: uiColors.cardSubtitle,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: uiColors.cardSubtitle,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              // 태그 없는 기도제목 — 풀 카드 UI
              ...ungrouped.map((prayer) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildPrayerCard(prayer, uiColors, primaryColor),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerCard(
    PrayerTopic prayer,
    UIColors uiColors,
    Color primaryColor,
  ) {
    return GestureDetector(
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
            // [제목 + 체크 + ⋮ 메뉴]
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  const Icon(Icons.check_circle_rounded, color: Colors.green, size: 16),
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
                const SizedBox(width: 8),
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
            // [내용]
            if (prayer.content.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                prayer.content,
                style: TextStyle(fontSize: 14, color: uiColors.cardSubtitle),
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
            // [날짜]
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _formatDate(prayer.createdAt),
                  style: TextStyle(fontSize: 12, color: uiColors.sectionCount),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
