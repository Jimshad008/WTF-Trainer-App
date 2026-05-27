class CallRequest {
  final String id;
  final String memberId;
  final String trainerId;
  final DateTime requestedAt;
  final DateTime scheduledFor;
  final String note;
  final String status; // 'pending', 'approved', 'declined', 'cancelled'

  CallRequest({
    required this.id,
    required this.memberId,
    required this.trainerId,
    required this.requestedAt,
    required this.scheduledFor,
    required this.note,
    this.status = 'pending',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'memberId': memberId,
        'trainerId': trainerId,
        'requestedAt': requestedAt.toIso8601String(),
        'scheduledFor': scheduledFor.toIso8601String(),
        'note': note,
        'status': status,
      };

  factory CallRequest.fromJson(Map<String, dynamic> json) => CallRequest(
        id: json['id'],
        memberId: json['memberId'],
        trainerId: json['trainerId'],
        requestedAt: DateTime.parse(json['requestedAt']),
        scheduledFor: DateTime.parse(json['scheduledFor']),
        note: json['note'],
        status: json['status'],
      );
}
