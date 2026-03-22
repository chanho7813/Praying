/// prayer_topic.dart
///
/// 역할: 기도 제목 데이터 모델.
///       Hive 어댑터를 통해 로컬 저장소에 직렬화/역직렬화된다.
/// 주요 클래스: PrayerTopic, PrayerTopicAdapter
/// 연관 파일: lib/services/data_service.dart (Hive Box 관리)
import 'package:hive/hive.dart';

/// PrayerTopic
///
/// 역할: 단일 기도 제목을 나타내는 불변 데이터 모델.
///       제목, 내용, 생성일, 응답 여부 등을 포함한다.
class PrayerTopic {
  /// 고유 식별자 (UUID)
  final String id;

  /// 카테고리: 'praise', 'thanks', 'intercession', 'confession', 'petition'
  final String category;

  /// 기도 제목
  final String title;

  /// 기도 내용 (상세 설명, 선택사항)
  final String content;

  /// 생성 일시
  final DateTime createdAt;

  /// 응답 여부 (true: 응답됨, false: 진행 중)
  final bool isAnswered;

  /// 응답된 일시 (null이면 아직 응답 전)
  final DateTime? answeredAt;

  const PrayerTopic({
    required this.id,
    required this.category,
    required this.title,
    this.content = '',
    required this.createdAt,
    this.isAnswered = false,
    this.answeredAt,
  });

  /// copyWith
  ///
  /// 역할: 현재 인스턴스를 기반으로 특정 필드만 변경한 새 인스턴스를 반환한다.
  PrayerTopic copyWith({
    String? title,
    String? content,
    bool? isAnswered,
    DateTime? answeredAt,
  }) {
    return PrayerTopic(
      id: id,
      category: category,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt,
      isAnswered: isAnswered ?? this.isAnswered,
      answeredAt: answeredAt ?? this.answeredAt,
    );
  }
}

/// PrayerTopicAdapter
///
/// 역할: PrayerTopic을 Hive에 저장하기 위한 TypeAdapter.
///       typeId=0으로 등록되며, 각 필드를 순서대로 읽고 쓴다.
class PrayerTopicAdapter extends TypeAdapter<PrayerTopic> {
  @override
  final int typeId = 0;

  @override
  PrayerTopic read(BinaryReader reader) {
    final id = reader.readString();
    final category = reader.readString();
    final title = reader.readString();
    final content = reader.readString();
    final createdAtMillis = reader.readInt();
    final isAnswered = reader.readBool();
    final hasAnsweredAt = reader.readBool();
    final answeredAtMillis = hasAnsweredAt ? reader.readInt() : null;

    return PrayerTopic(
      id: id,
      category: category,
      title: title,
      content: content,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMillis),
      isAnswered: isAnswered,
      answeredAt: answeredAtMillis != null
          ? DateTime.fromMillisecondsSinceEpoch(answeredAtMillis)
          : null,
    );
  }

  @override
  void write(BinaryWriter writer, PrayerTopic obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.category);
    writer.writeString(obj.title);
    writer.writeString(obj.content);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeBool(obj.isAnswered);
    writer.writeBool(obj.answeredAt != null);
    if (obj.answeredAt != null) {
      writer.writeInt(obj.answeredAt!.millisecondsSinceEpoch);
    }
  }
}
