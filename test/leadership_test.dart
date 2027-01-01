import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/leadership/domain/team_data.dart';
import 'package:shiftly/features/leadership/domain/team_repository.dart';
import 'package:shiftly/features/leadership/presentation/team_cubit.dart';
import 'package:shiftly/features/leadership/presentation/team_screen.dart';

class FakeTeam implements TeamRepository {
  bool allowed = true, broken = false;
  @override
  Future<bool> access() async => allowed;
  @override
  Future<void> action(String id, String path, Data body) async {
    if (id == 'bad') throw StateError('failed');
  }

  @override
  Future<TeamData> roster(int page, String? unit) async {
    if (broken) throw StateError('failed');
    return TeamData({
      'timezone': 'UTC',
      'date': '2027-01-01',
      'items': [
        {
          'id': 'a',
          'name': 'Ahmed',
          'rights': ['attendance.read', 'tasks.assign', 'attendance.punch'],
          'today': [],
          'state': 'upcoming',
          'week': {'minutes': 0, 'overtime': 0},
          'previous': {'minutes': 0, 'overtime': 0},
          'requests': [
            {'kind': 'leave', 'id': 'leave', 'reason': 'Vacation'},
          ],
        },
      ],
      'page': page,
      'total': 1,
      'limit': 30,
    });
  }
}

void main() {
  test('self and directory grants cannot activate management', () {
    expect(
      canManage({
        'owner': false,
        'grants': [
          {
            'scope': 'SELF',
            'role': {
              'permissions': ['attendance.punch'],
            },
          },
          {
            'scope': 'UNIT',
            'role': {
              'permissions': ['people.read'],
            },
          },
        ],
      }),
      false,
    );
    expect(
      canManage({
        'owner': false,
        'grants': [
          {
            'scope': 'UNIT',
            'role': {
              'permissions': ['tasks.assign'],
            },
          },
        ],
      }),
      true,
    );
  });
  test('partial failures, errors and access withdrawal clear roster', () async {
    final repo = FakeTeam(), c = TeamCubit(repo);
    await c.refresh();
    await c.load();
    expect(
      await c.submit([
        ({'id': 'bad', 'name': 'Ali'}, 'tasks', {}),
        ({'id': 'ok'}, 'tasks', {}),
      ]),
      ['Ali'],
    );
    repo.broken = true;
    await c.refresh();
    expect(c.state.failed, true);
    expect(c.state.team, isNull);
    repo.broken = false;
    await c.refresh();
    expect(c.state.team, isNotNull);
    repo.allowed = false;
    await c.refresh();
    expect(c.state.allowed, false);
    expect(c.state.team, isNull);
    await c.close();
  });
  for (final width in [360.0, 768.0, 1280.0]) {
    testWidgets('scoped team actions at $width', (tester) async {
      await tester.binding.setSurfaceSize(Size(width, 750));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = TeamCubit(FakeTeam());
      addTearDown(c.close);
      await c.refresh();
      await c.load();
      await tester.pumpWidget(
        MaterialApp(
          theme: width == 360 ? ThemeData.dark() : ThemeData.light(),
          locale: Locale(width == 360 ? 'ar' : 'en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          home: BlocProvider.value(value: c, child: TeamScreen(c.state)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ahmed'));
      await tester.pumpAndSettle();
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.text('Base pay'), findsNothing);
      await tester.tap(find.byIcon(Icons.checklist));
      await tester.pumpAndSettle();
      expect(find.byType(CheckboxListTile), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
