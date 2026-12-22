import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/network/short_ttl_cache.dart';
import 'package:shiftly/features/holidays/domain/holiday_models.dart';
import 'package:shiftly/features/holidays/domain/holidays_repository.dart';
import 'package:shiftly/features/holidays/presentation/holidays_screen_actions.dart';

class _Holidays implements HolidaysRepository {
  int calls = 0;
  @override
  Future<HolidaysOverviewModel> list(String workspaceId, {int? year}) async {
    calls++;
    return const HolidaysOverviewModel(
      policy: defaultHolidayPolicy,
      holidays: [],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('reopen uses cache while refresh, holiday writes and session changes invalidate it', () async {
    final repo = _Holidays();
    var loaded = 0;
    Future<void> load(String workspace, {bool refresh = false}) =>
        fetchHolidaysWithCallbacks(
          repo: repo,
          workspaceId: workspace,
          refresh: refresh,
          isCurrent: () => true,
          setLoading: (_, [error]) {
            expect(error, isNull);
          },
          onLoaded: (_) => loaded++,
        );
    await load('a');
    await load('a');
    expect(repo.calls, 1);
    await load('b');
    await load('a', refresh: true);
    expect(repo.calls, 3);
    ShortTtlCache.invalidateWrite('/workspaces/a/team-work/tasks');
    await load('a');
    expect(repo.calls, 3);
    ShortTtlCache.invalidateWrite('/workspaces/a/holidays');
    await load('a');
    ShortTtlCache.clearAll();
    await load('a');
    expect(repo.calls, 5);
    expect(loaded, 7);
  });
}
