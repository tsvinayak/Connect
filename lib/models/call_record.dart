class CallRecord {
  final String id;
  final String doctorId;
  final String
      outcome; // 'Connected' | 'Call back later' | 'Not reachable' | 'Wrong number' | 'Not interested' | 'Do not call'
  final DateTime date;
  final String? trackingNoteId;
  final int checkedPoints;
  final int totalPoints;

  CallRecord({
    required this.id,
    required this.doctorId,
    required this.outcome,
    required this.date,
    this.trackingNoteId,
    required this.checkedPoints,
    required this.totalPoints,
  });
}

class NoteRecord {
  final String id;
  final String doctorId;
  final String text;
  final String date;

  NoteRecord({
    required this.id,
    required this.doctorId,
    required this.text,
    required this.date,
  });
}
