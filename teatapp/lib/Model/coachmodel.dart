class Coach {
  final String name;
  final String specialty;
  final double rating;
  final int athletes;
  final int experience;
  final String location;
  final List<String> certifications;
  final List<TrainingProgram> programs;

  Coach({
    required this.name,
    required this.specialty,
    required this.rating,
    required this.athletes,
    required this.experience,
    required this.location,
    required this.certifications,
    required this.programs,
  });
}

class TrainingProgram {
  final String title;
  final String level;
  final String description;
  final int progress;
  final int weeks;
  final String nextSession;

  TrainingProgram({
    required this.title,
    required this.level,
    required this.description,
    required this.progress,
    required this.weeks,
    required this.nextSession,
  });
}
