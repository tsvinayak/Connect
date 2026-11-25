class AssociatedJob {
  final String id;
  final String doctorId;
  final String jobId;
  String
      stage; // 'Interested' | 'Applied' | 'Shortlisted' | 'Interview scheduled' | 'Offer made' | 'Joined' | 'Dropped'
  String? official; // 'NEW' | 'SHORTLISTED' | 'JOINED' | 'DROPPED' | null
  final List<String> comments;
  final DateTime createdAt;
  String? dropReason;

  AssociatedJob({
    required this.id,
    required this.doctorId,
    required this.jobId,
    required this.stage,
    this.official,
    List<String>? comments,
    DateTime? createdAt,
    this.dropReason,
  })  : comments = comments ?? [],
        createdAt = createdAt ?? DateTime.now();
}
