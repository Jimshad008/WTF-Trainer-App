class SessionLog {
  final String id;
  final String memberId;
  final String trainerId;
  final DateTime startedAt;
  final DateTime endedAt;
  final int durationSec;
  final int? rating;
  final String? trainerNotes;
  final String? memberNotes;

  SessionLog({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.startedAt,
    required this.endedAt,
    required this.durationSec,
    this.rating,
    this.trainerNotes,
    this.memberNotes,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'memberId': memberId,
        'trainerId': trainerId,
        'startedAt': startedAt.toIso8601String(),
        'endedAt': endedAt.toIso8601String(),
        'durationSec': durationSec,
        'rating': rating,
        'trainerNotes': trainerNotes,
        'memberNotes': memberNotes,
      };

  factory SessionLog.fromJson(Map<String, dynamic> json) => SessionLog(
        id: json['id'],
        memberId: json['memberId'],
        trainerId: json['trainerId'],
        startedAt: DateTime.parse(json['startedAt']),
        endedAt: DateTime.parse(json['endedAt']),
        durationSec: json['durationSec'],
        rating: json['rating'],
        trainerNotes: json['trainerNotes'],
        memberNotes: json['memberNotes'],
      );
}
