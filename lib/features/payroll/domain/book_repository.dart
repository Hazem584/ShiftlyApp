typedef PayData = Map<String, dynamic>;
typedef BookState = ({
  List<PayData> rows,
  bool busy,
  String? error,
  String date,
  PayData trend,
});
List<PayData> payRows(dynamic items) => (items as List? ?? []).cast<PayData>();
String dayKey(DateTime date) => date.toIso8601String().split('T').first;
String cash(num? value) => (value ?? 0).toStringAsFixed(2);

abstract interface class BookRepository {
  Future<PayData> read(String ws, String path, {PayData query = const {}});
  Future<void> write(String ws, String path, PayData data);
  Future<List<PayData>> list(String ws, String date, {String? member});
}
