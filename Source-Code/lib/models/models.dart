import 'dart:math' as math;

enum ExpenseCategory {
  accommodation,
  food,
  transportation,
  electricity,
  internet,
  entertainment,
}

extension ExpenseCategoryX on ExpenseCategory {
  String get key => name;
  static ExpenseCategory fromKey(String key) {
    return ExpenseCategory.values.firstWhere(
      (c) => c.name == key,
      orElse: () => ExpenseCategory.entertainment,
    );
  }
}

const List<ExpenseCategory> kExpenseCategories = ExpenseCategory.values;

class SalaryProfile {
  const SalaryProfile({
    this.monthlyGross = 60000,
    this.taxPercent = 10,
    this.pfPercent = 12,
    this.otherMonthlyDeductions = 200,
  });

  final double monthlyGross;
  final double taxPercent;
  final double pfPercent;
  final double otherMonthlyDeductions;

  double get monthlyTax => monthlyGross * taxPercent / 100;
  double get monthlyPf => monthlyGross * pfPercent / 100;
  double get monthlyDeductions =>
      monthlyTax + monthlyPf + otherMonthlyDeductions;
  double get monthlyTakeHome =>
      math.max(0, monthlyGross - monthlyDeductions);
  double get annualGross => monthlyGross * 12;
  double get annualTakeHome => monthlyTakeHome * 12;

  SalaryProfile copyWith({
    double? monthlyGross,
    double? taxPercent,
    double? pfPercent,
    double? otherMonthlyDeductions,
  }) {
    return SalaryProfile(
      monthlyGross: monthlyGross ?? this.monthlyGross,
      taxPercent: taxPercent ?? this.taxPercent,
      pfPercent: pfPercent ?? this.pfPercent,
      otherMonthlyDeductions:
          otherMonthlyDeductions ?? this.otherMonthlyDeductions,
    );
  }

  Map<String, dynamic> toMap() => {
        'monthlyGross': monthlyGross,
        'taxPercent': taxPercent,
        'pfPercent': pfPercent,
        'otherMonthlyDeductions': otherMonthlyDeductions,
      };

  factory SalaryProfile.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const SalaryProfile();
    double read(String key, double fallback) =>
        (map[key] as num?)?.toDouble() ?? fallback;
    return SalaryProfile(
      monthlyGross: read('monthlyGross', 60000),
      taxPercent: read('taxPercent', 10),
      pfPercent: read('pfPercent', 12),
      otherMonthlyDeductions: read('otherMonthlyDeductions', 200),
    );
  }
}

class JobOffer {
  const JobOffer({
    required this.id,
    required this.company,
    required this.role,
    required this.monthlySalary,
    required this.createdAt,
  });

  final String id;
  final String company;
  final String role;
  final double monthlySalary;
  final DateTime createdAt;

  double monthlyTakeHome(SalaryProfile profile) {
    final tax = monthlySalary * profile.taxPercent / 100;
    final pf = monthlySalary * profile.pfPercent / 100;
    return math.max(
      0,
      monthlySalary - tax - pf - profile.otherMonthlyDeductions,
    );
  }

  double annualTakeHome(SalaryProfile profile) =>
      monthlyTakeHome(profile) * 12;

  JobOffer copyWith({
    String? company,
    String? role,
    double? monthlySalary,
  }) {
    return JobOffer(
      id: id,
      company: company ?? this.company,
      role: role ?? this.role,
      monthlySalary: monthlySalary ?? this.monthlySalary,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'company': company,
        'role': role,
        'monthlySalary': monthlySalary,
        'createdAt': createdAt.toIso8601String(),
      };

  factory JobOffer.fromMap(Map<String, dynamic> map) {
    return JobOffer(
      id: map['id'] as String,
      company: map['company'] as String? ?? '',
      role: map['role'] as String? ?? '',
      monthlySalary: (map['monthlySalary'] as num?)?.toDouble() ?? 0,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class CityProfile {
  const CityProfile({
    required this.id,
    required this.name,
    required this.expenses,
    required this.createdAt,
    this.isSample = false,
  });

  final String id;
  final String name;
  final Map<String, double> expenses;
  final DateTime createdAt;
  final bool isSample;

  double expenseFor(ExpenseCategory category) =>
      expenses[category.key] ?? 0;

  double get totalExpenses =>
      expenses.values.fold(0.0, (sum, value) => sum + value);

  Map<String, double> get normalizedExpenses => {
        for (final c in ExpenseCategory.values) c.key: expenseFor(c),
      };

  CityProfile copyWith({
    String? name,
    Map<String, double>? expenses,
    bool? isSample,
  }) {
    return CityProfile(
      id: id,
      name: name ?? this.name,
      expenses: expenses ?? this.expenses,
      createdAt: createdAt,
      isSample: isSample ?? this.isSample,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'expenses': expenses,
        'createdAt': createdAt.toIso8601String(),
        'isSample': isSample,
      };

  factory CityProfile.fromMap(Map<String, dynamic> map) {
    final raw = map['expenses'] as Map<String, dynamic>? ?? const {};
    final parsed = <String, double>{
      for (final e in raw.entries)
        e.key: (e.value as num?)?.toDouble() ?? 0,
    };
    return CityProfile(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      expenses: parsed,
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      isSample: map['isSample'] as bool? ?? false,
    );
  }
}

class CityComparisonSnapshot {
  const CityComparisonSnapshot({
    required this.cityId,
    required this.cityName,
    required this.totalExpenses,
    required this.savingsMonthly,
    required this.savingsPercent,
    required this.expenses,
  });

  final String cityId;
  final String cityName;
  final double totalExpenses;
  final double savingsMonthly;
  final double savingsPercent;
  final Map<String, double> expenses;

  double get savingsAnnual => savingsMonthly * 12;

  Map<String, dynamic> toMap() => {
        'cityId': cityId,
        'cityName': cityName,
        'totalExpenses': totalExpenses,
        'savingsMonthly': savingsMonthly,
        'savingsPercent': savingsPercent,
        'expenses': expenses,
      };

  factory CityComparisonSnapshot.fromMap(Map<String, dynamic> map) {
    final raw = map['expenses'] as Map<String, dynamic>? ?? const {};
    return CityComparisonSnapshot(
      cityId: map['cityId'] as String? ?? '',
      cityName: map['cityName'] as String? ?? '',
      totalExpenses: (map['totalExpenses'] as num?)?.toDouble() ?? 0,
      savingsMonthly: (map['savingsMonthly'] as num?)?.toDouble() ?? 0,
      savingsPercent: (map['savingsPercent'] as num?)?.toDouble() ?? 0,
      expenses: {
        for (final e in raw.entries)
          e.key: (e.value as num?)?.toDouble() ?? 0,
      },
    );
  }
}

class ComparisonRecord {
  const ComparisonRecord({
    required this.id,
    required this.createdAt,
    required this.salarySourceLabel,
    required this.monthlyTakeHome,
    required this.cities,
  });

  final String id;
  final DateTime createdAt;
  final String salarySourceLabel;
  final double monthlyTakeHome;
  final List<CityComparisonSnapshot> cities;

  CityComparisonSnapshot? get bestCity {
    if (cities.isEmpty) return null;
    return cities.reduce(
      (a, b) => (a.savingsMonthly >= b.savingsMonthly) ? a : b,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'salarySourceLabel': salarySourceLabel,
        'monthlyTakeHome': monthlyTakeHome,
        'cities': cities.map((c) => c.toMap()).toList(),
      };

  factory ComparisonRecord.fromMap(Map<String, dynamic> map) {
    final list = map['cities'] as List<dynamic>? ?? const [];
    return ComparisonRecord(
      id: map['id'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      salarySourceLabel: map['salarySourceLabel'] as String? ?? '',
      monthlyTakeHome: (map['monthlyTakeHome'] as num?)?.toDouble() ?? 0,
      cities: list
          .whereType<Map>()
          .map((e) => CityComparisonSnapshot.fromMap(
                Map<String, dynamic>.from(e),
              ))
          .toList(),
    );
  }
}

class UserData {
  UserData({
    this.salary = const SalaryProfile(),
    List<JobOffer>? offers,
    List<CityProfile>? cities,
    List<ComparisonRecord>? history,
    this.avatarIndex = 0,
  })  : offers = offers ?? [],
        cities = cities ?? [],
        history = history ?? [];

  SalaryProfile salary;
  List<JobOffer> offers;
  List<CityProfile> cities;
  List<ComparisonRecord> history;
  int avatarIndex;

  CityProfile? get cheapestCity {
    if (cities.isEmpty) return null;
    return cities.reduce(
      (a, b) => a.totalExpenses <= b.totalExpenses ? a : b,
    );
  }

  Map<String, dynamic> toMap() => {
        'salary': salary.toMap(),
        'offers': offers.map((o) => o.toMap()).toList(),
        'cities': cities.map((c) => c.toMap()).toList(),
        'history': history.map((h) => h.toMap()).toList(),
        'avatarIndex': avatarIndex,
      };

  factory UserData.fromMap(Map<String, dynamic>? map) {
    if (map == null) return UserData();
    final offers = (map['offers'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => JobOffer.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    final cities = (map['cities'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => CityProfile.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    final history = (map['history'] as List<dynamic>? ?? const [])
        .whereType<Map>()
        .map((e) => ComparisonRecord.fromMap(Map<String, dynamic>.from(e)))
        .toList();
    return UserData(
      salary: SalaryProfile.fromMap(
        map['salary'] == null
            ? null
            : Map<String, dynamic>.from(map['salary'] as Map),
      ),
      offers: offers,
      cities: cities,
      history: history,
      avatarIndex: (map['avatarIndex'] as num?)?.toInt() ?? 0,
    );
  }
}
