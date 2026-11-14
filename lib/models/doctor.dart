class Doctor {
  final String id;
  final String name;
  final String specialty;
  final String place;
  final String initials;
  String owner;
  final bool plus;
  final bool verified;
  String next;
  String due;
  bool dnc;
  final String intent;
  final String experience;
  final String preference;
  bool candidate;

  Doctor({
    required this.id,
    required this.name,
    required this.specialty,
    required this.place,
    required this.initials,
    required this.owner,
    this.plus = false,
    this.verified = true,
    required this.next,
    required this.due,
    this.dnc = false,
    required this.intent,
    required this.experience,
    required this.preference,
    this.candidate = false,
  });

  Doctor copyWith({
    String? owner,
    String? next,
    String? due,
    bool? dnc,
    bool? candidate,
  }) {
    return Doctor(
      id: id,
      name: name,
      specialty: specialty,
      place: place,
      initials: initials,
      owner: owner ?? this.owner,
      plus: plus,
      verified: verified,
      next: next ?? this.next,
      due: due ?? this.due,
      dnc: dnc ?? this.dnc,
      intent: intent,
      experience: experience,
      preference: preference,
      candidate: candidate ?? this.candidate,
    );
  }
}
