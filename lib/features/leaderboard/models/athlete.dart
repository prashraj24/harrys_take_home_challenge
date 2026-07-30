import 'package:equatable/equatable.dart';

final class Athlete extends Equatable {
  const Athlete({
    required this.id,
    required this.displayName,
    required this.member,
    this.category,
    this.state,
  });

  final String id;
  final String displayName;
  final String? category;
  final String? state;
  final bool member;

  factory Athlete.fromJson(Map<String, dynamic> json) {
    return Athlete(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      category: json['category'] as String?,
      state: json['state'] as String?,
      member: json['member'] as bool,
    );
  }

  static const Athlete local = Athlete(
    id: 'ath_local',
    displayName: 'You',
    category: 'open_male',
    state: 'VIC',
    member: true,
  );

  @override
  List<Object?> get props => [id, displayName, category, state, member];
}
