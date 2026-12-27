import '../models/models.dart';

/// Sample monthly cost-of-living estimates for popular Indian cities.
/// These are clearly labelled estimates and can be edited by the user.
class CityTemplate {
  const CityTemplate({
    required this.name,
    required this.expenses,
  });

  final String name;
  final Map<ExpenseCategory, double> expenses;

  double get total =>
      expenses.values.fold(0.0, (sum, value) => sum + value);

  Map<String, double> get expenseMap => {
        for (final entry in expenses.entries) entry.key.key: entry.value,
      };
}

const List<CityTemplate> kSampleCityTemplates = [
  CityTemplate(
    name: 'Bangalore',
    expenses: {
      ExpenseCategory.accommodation: 18000,
      ExpenseCategory.food: 7000,
      ExpenseCategory.transportation: 4000,
      ExpenseCategory.electricity: 2500,
      ExpenseCategory.internet: 1000,
      ExpenseCategory.entertainment: 5500,
    },
  ),
  CityTemplate(
    name: 'Chennai',
    expenses: {
      ExpenseCategory.accommodation: 13000,
      ExpenseCategory.food: 6500,
      ExpenseCategory.transportation: 3500,
      ExpenseCategory.electricity: 2200,
      ExpenseCategory.internet: 1000,
      ExpenseCategory.entertainment: 3800,
    },
  ),
  CityTemplate(
    name: 'Coimbatore',
    expenses: {
      ExpenseCategory.accommodation: 9000,
      ExpenseCategory.food: 5000,
      ExpenseCategory.transportation: 2500,
      ExpenseCategory.electricity: 1800,
      ExpenseCategory.internet: 900,
      ExpenseCategory.entertainment: 2800,
    },
  ),
  CityTemplate(
    name: 'Hyderabad',
    expenses: {
      ExpenseCategory.accommodation: 13000,
      ExpenseCategory.food: 6500,
      ExpenseCategory.transportation: 3500,
      ExpenseCategory.electricity: 2200,
      ExpenseCategory.internet: 1000,
      ExpenseCategory.entertainment: 2800,
    },
  ),
  CityTemplate(
    name: 'Pune',
    expenses: {
      ExpenseCategory.accommodation: 14000,
      ExpenseCategory.food: 7000,
      ExpenseCategory.transportation: 4000,
      ExpenseCategory.electricity: 2500,
      ExpenseCategory.internet: 1000,
      ExpenseCategory.entertainment: 3500,
    },
  ),
  CityTemplate(
    name: 'Mumbai',
    expenses: {
      ExpenseCategory.accommodation: 22000,
      ExpenseCategory.food: 9000,
      ExpenseCategory.transportation: 4500,
      ExpenseCategory.electricity: 3000,
      ExpenseCategory.internet: 1200,
      ExpenseCategory.entertainment: 5300,
    },
  ),
];
