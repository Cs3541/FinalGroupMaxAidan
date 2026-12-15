import 'dart:math';

import 'package:finalprojectfall2026/models/job_listing.dart';

Dataset cleanCsvText(String text) {
  if (text.startsWith('﻿')) text = text.substring(1);
  return cleanRows(parseCsv(text));
}

final _whitespace = RegExp(r'\s+');
final _money = RegExp(r'\$\s*([\d,]+(?:\.\d+)?)\s*([kK])?');
const _missingMarkers = {'', '-1', 'nan', 'n/a', 'na', 'null', 'none'};

Dataset cleanRows(List<List<String>> rows) {
  if (rows.isEmpty) {
    return const Dataset(
      jobs: [],
      report: CleaningReport(totalRows: 0, incomplete: 0, badFormat: 0, duplicates: 0, kept: 0),
    );
  }

  final header = rows.first.map((h) => h.trim().toLowerCase()).toList();
  int col(List<String> names) {
    for (final n in names) {
      final i = header.indexOf(n);
      if (i >= 0) return i;
    }
    return -1;
  }

  final cCompany = col(['company', 'company name']);
  final cScore = col(['company score', 'rating']);
  final cTitle = col(['job title', 'title']);
  final cLocation = col(['location']);
  final cSalary = col(['salary', 'salary estimate']);
  if (cCompany < 0 || cTitle < 0 || cLocation < 0 || cSalary < 0) {
    throw FormatException(
        'The CSV needs Company, Job Title, Location and Salary columns. Found: $header');
  }

  final dataRows = rows.skip(1).where((r) => r.any((f) => f.trim().isNotEmpty)).toList();
  var incomplete = 0, badFormat = 0, duplicates = 0;
  final seen = <String>{};
  final kept = <JobListing>[];

  for (final r in dataRows) {
    if (r.length != header.length) {
      badFormat++;
      continue;
    }

    String get(int i) =>
        (i >= 0 && i < r.length) ? r[i].replaceAll(_whitespace, ' ').trim() : '';
    final company = get(cCompany);
    final title = get(cTitle);
    final location = get(cLocation);
    final salaryText = get(cSalary);

    if ([company, title, location, salaryText]
        .any((f) => _missingMarkers.contains(f.toLowerCase()))) {
      incomplete++;
      continue;
    }

    final range = parseSalary(salaryText);
    if (range == null) {
      badFormat++;
      continue;
    }

    final key = [company, title, location, salaryText].map((s) => s.toLowerCase()).join('|');
    if (!seen.add(key)) {
      duplicates++;
      continue;
    }

    final score = double.tryParse(get(cScore));
    kept.add(JobListing(
      company: company,
      companyScore: (score != null && score > 0 && score <= 5) ? score : null,
      title: title,
      location: location,
      salaryText: salaryText,
      minSalary: range.$1,
      maxSalary: range.$2,
    ));
  }

  return Dataset(
    jobs: kept,
    report: CleaningReport(
      totalRows: dataRows.length,
      incomplete: incomplete,
      badFormat: badFormat,
      duplicates: duplicates,
      kept: kept.length,
    ),
  );
}

(double, double)? parseSalary(String text) {
  final nums = <double>[];
  for (final m in _money.allMatches(text)) {
    final n = double.tryParse(m.group(1)!.replaceAll(',', ''));
    if (n == null) continue;
    nums.add(m.group(2) != null ? n * 1000 : n);
  }
  if (nums.isEmpty) return null;

  final factor = text.toLowerCase().contains('hour') ? 2080.0 : 1.0;
  final low = nums.reduce(min) * factor;
  final high = nums.reduce(max) * factor;
  if (low < 10000 || high > 1000000) return null;
  return (low, high);
}

List<List<String>> parseCsv(String text) {
  final rows = <List<String>>[];
  var row = <String>[];
  final field = StringBuffer();
  var inQuotes = false;

  for (var i = 0; i < text.length; i++) {
    final c = text[i];
    if (inQuotes) {
      if (c == '"') {
        if (i + 1 < text.length && text[i + 1] == '"') {
          field.write('"');
          i++;
        } else {
          inQuotes = false;
        }
      } else {
        field.write(c);
      }
    } else {
      switch (c) {
        case '"':
          inQuotes = true;
        case ',':
          row.add(field.toString());
          field.clear();
        case '\r':
          break;
        case '\n':
          row.add(field.toString());
          field.clear();
          rows.add(row);
          row = <String>[];
        default:
          field.write(c);
      }
    }
  }
  if (field.isNotEmpty || row.isNotEmpty) {
    row.add(field.toString());
    rows.add(row);
  }
  return rows;
}
