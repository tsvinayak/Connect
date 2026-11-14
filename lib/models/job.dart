class Job {
  final String id;
  final String title;
  final String hospital;
  final String place;
  final String? district;
  final String specialty;
  final String salary;
  final bool elite;
  final bool open;
  final int score;
  final String description;
  final String hr;

  Job({
    required this.id,
    required this.title,
    required this.hospital,
    required this.place,
    this.district,
    required this.specialty,
    required this.salary,
    this.elite = false,
    this.open = true,
    required this.score,
    required this.description,
    required this.hr,
  });

  String get effectiveDistrict {
    if (district != null && district!.isNotEmpty) return district!;
    switch (place) {
      case 'Kochi':
      case 'Ernakulam':
        return 'Ernakulam';
      case 'Thrissur':
        return 'Thrissur';
      case 'Kottayam':
        return 'Kottayam';
      case 'Kozhikode':
        return 'Kozhikode';
      case 'Kannur':
        return 'Kannur';
      default:
        return place;
    }
  }
}
