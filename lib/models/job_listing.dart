class JobListing {
  final String company;
  final double? companyScore;
  final String title;
  final String location;
  final String salaryText;
  final double minSalary;
  final double maxSalary;

  const JobListing({
    required this.company,
    required this.companyScore,
    required this.title,
    required this.location,
    required this.salaryText,
    required this.minSalary,
    required this.maxSalary,
  });

  double get avgSalary => (minSalary + maxSalary) / 2;

  bool get isCity => location.contains(',');

  String? get state =>
      isCity ? location.substring(location.lastIndexOf(',') + 1).trim() : null;
}

class CleaningReport {
  final int totalRows;
  final int incomplete;
  final int badFormat;
  final int duplicates;
  final int kept;

  const CleaningReport({
    required this.totalRows,
    required this.incomplete,
    required this.badFormat,
    required this.duplicates,
    required this.kept,
  });
}

class Dataset {
  final List<JobListing> jobs;
  final CleaningReport report;
  const Dataset({required this.jobs, required this.report});
}
