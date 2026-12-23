typedef Json = Map<String, dynamic>;
typedef BudgetSalary = ({double amount, String currency, bool closed});

class BudgetInfo {
  const BudgetInfo([this.data = const {}]);
  final Json data;
  List<Json> get goals => (data['goals'] as List? ?? []).cast<Json>();
  List<Json> get plans => (data['plans'] as List? ?? []).cast<Json>();
  List<String> get labels => (data['labels'] as List? ?? []).cast<String>();
  double get previous => (data['previous'] as num? ?? 0).toDouble();
  String plan(String? series, String currency) {
    final rows = plans.where((p) => p['id'] == series);
    if (rows.isEmpty) return '';
    final paid = rows.where((p) => p['paid'] == true).firstOrNull;
    final rest = rows.where((p) => p['paid'] == false).firstOrNull;
    final count = paid?['count'] ?? 0;
    final dates =
        rows.map((p) => p['end']?.toString().split('T').first ?? '').toList()
          ..sort();
    return '$count/${count + (rest?['count'] ?? 0)} • ${(rest?['amount'] ?? 0).toStringAsFixed(2)} $currency • ${dates.last}';
  }
}
