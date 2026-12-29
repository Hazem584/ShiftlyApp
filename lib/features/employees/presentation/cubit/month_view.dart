import '../../domain/repositories/team_tools.dart';
import '../../domain/team_month.dart';

typedef MonthView = ({
  DateTime month,
  MonthStats? current,
  MonthStats? prior,
  TeamData? info,
  bool failed,
  bool busy,
});
MonthView emptyMonth(
  DateTime month, {
  bool busy = false,
  bool failed = false,
}) => (
  month: month,
  current: null,
  prior: null,
  info: null,
  failed: failed,
  busy: busy,
);
