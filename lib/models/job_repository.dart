import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;

import 'package:finalprojectfall2026/models/csv_cleaner.dart';
import 'package:finalprojectfall2026/models/job_listing.dart';

class JobRepository {
  static const assetPath = 'assets/software_engineer_salaries.csv';
  static const datasetTitle = 'Software Engineer Jobs & Salaries 2024';
  static const datasetAuthor = 'emreksz';
  static const datasetUrl =
      'https://www.kaggle.com/datasets/emreksz/software-engineer-jobs-and-salaries-2024';

  Future<Dataset> loadDataset() async {
    final text = await rootBundle.loadString(assetPath);
    return compute(cleanCsvText, text);
  }
}
