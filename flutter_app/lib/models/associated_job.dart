class AssociatedJob {
  final String id;
  final String doctorId;
  final String jobId;
  String
      stage; // 'Interested' | 'Applied' | 'Shortlisted' | 'Interview scheduled' | 'Offer made' | 'Joined' | 'Dropped' | 'Application Withdrawn'
  String? official; // 'NEW' | 'SHORTLISTED' | null
  final List<String> comments;

  AssociatedJob({
    required this.id,
    required this.doctorId,
    required this.jobId,
    required this.stage,
    this.official,
    List<String>? comments,
  }) : comments = comments ?? [];
}
