import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/core/error/api_result.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/features/organization/data/api_organization_repository.dart';
import 'package:shiftly/features/organization/data/organization_codec.dart';
import 'package:shiftly/features/organization/domain/organization_models.dart';
import 'package:shiftly/features/organization/domain/organization_repository.dart';
import 'package:shiftly/features/organization/domain/organization_use_cases.dart';
import 'package:shiftly/features/organization/presentation/organization_cubit.dart';
import 'package:shiftly/features/organization/presentation/organization_state.dart';

String id(int n) => '00000000-0000-4000-8000-${n.toString().padLeft(12, '0')}';
OrganizationSnapshot snapshot({String? actor, bool manager = true}) =>
    OrganizationSnapshot(
      revision: 1,
      actorId: actor ?? id(1),
      canManage: manager,
      configuration: OrganizationConfiguration(
        departments: [],
        roles: [],
        grants: [],
      ),
      people: [],
      permissionCatalog: ['attendance.read', 'payroll.read'],
    );

class OrganizationTestRepository implements OrganizationRepository {
  OrganizationSnapshot value = snapshot();
  Completer<ApiResult<int>>? pendingSave;
  Failure? saveFailure;
  int saves = 0;
  @override
  Future<ApiResult<OrganizationSnapshot>> load(String w) async =>
      ApiSuccess(value);
  @override
  Future<ApiResult<int>> save(
    String w,
    int r,
    OrganizationConfiguration c,
  ) async {
    saves++;
    return pendingSave?.future ??
        (saveFailure == null ? const ApiSuccess(2) : ApiFailure(saveFailure!));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _ResponseAdapter implements HttpClientAdapter {
  _ResponseAdapter(this.body, {this.status = 200});
  final Object body;
  final int status;
  RequestOptions? request;
  @override
  void close({bool force = false}) {}
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }
}

void main() {
  test('same HR title does not imply identical operation permissions', () {
    final actions = OrganizationUseCases(OrganizationTestRepository());
    final hr = (
      id: id(1),
      name: 'HR',
      role: 'EMPLOYEE',
      status: 'ACTIVE',
      jobTitle: 'HR',
      permissions: ['attendance.read'],
    );
    expect(actions.sections(hr), ['attendance']);
    expect(actions.sections(hr), isNot(contains('payroll')));
  });
  test('prevents self review even when the caller has the permission', () {
    final actions = OrganizationUseCases(OrganizationTestRepository());
    final person = (
      id: id(1),
      name: 'HR',
      role: 'EMPLOYEE',
      status: 'ACTIVE',
      jobTitle: null,
      permissions: ['attendance.review'],
    );
    expect(
      actions.mayReview(snapshot(), person, (
        id: id(2),
        section: 'attendance',
        status: 'PENDING',
        fields: [],
      )),
      isFalse,
    );
  });
  test('department drafts do not create a second workspace membership', () {
    final actions = OrganizationUseCases(OrganizationTestRepository());
    final config = actions.department(
      snapshot().configuration,
      null,
      'Inbound',
      null,
      [id(1)],
    );
    expect(config.departments.single.memberIds, [id(1)]);
    expect(config.grants, isEmpty);
  });
  test('revision conflicts preserve the complete editable draft', () async {
    final repository = OrganizationTestRepository()
      ..saveFailure = const Failure(
        message: 'Reload before saving',
        code: 'ORGANIZATION_CHANGED',
      );
    final cubit = OrganizationCubit(OrganizationUseCases(repository));
    addTearDown(cubit.close);
    cubit.bind(id(9), id(1));
    await cubit.stream.firstWhere((s) => s is OrganizationLoaded);
    cubit.role(null, 'HR', ['attendance.read']);
    await cubit.save();
    final state = cubit.state as OrganizationLoaded;
    expect(state.dirty, isTrue);
    expect(state.draft.roles.single.name, 'HR');
    expect(state.failure?.code, 'ORGANIZATION_CHANGED');
  });
  test(
    'duplicate organization saves are blocked while one is pending',
    () async {
      final pending = Completer<ApiResult<int>>();
      final repository = OrganizationTestRepository()..pendingSave = pending;
      final cubit = OrganizationCubit(OrganizationUseCases(repository));
      addTearDown(cubit.close);
      cubit.bind(id(9), id(1));
      await cubit.stream.firstWhere((s) => s is OrganizationLoaded);
      cubit.role(null, 'HR', ['attendance.read']);
      final first = cubit.save();
      await cubit.save();
      expect(repository.saves, 1);
      pending.complete(const ApiSuccess(2));
      await first;
      expect((cubit.state as OrganizationLoaded).dirty, isFalse);
    },
  );
  test(
    'a save response from the previous membership cannot restore its data',
    () async {
      final pending = Completer<ApiResult<int>>();
      final repository = OrganizationTestRepository()..pendingSave = pending;
      final cubit = OrganizationCubit(OrganizationUseCases(repository));
      addTearDown(cubit.close);
      cubit.bind(id(9), id(1));
      await cubit.stream.firstWhere((s) => s is OrganizationLoaded);
      cubit.role(null, 'HR', []);
      final save = cubit.save();
      cubit.bind(null, null);
      pending.complete(const ApiSuccess(2));
      await save;
      expect(cubit.state, isA<OrganizationLoading>());
    },
  );
  test(
    'API save includes its revision and scope instead of only a role title',
    () async {
      final adapter = _ResponseAdapter({'revision': 2});
      final dio = Dio()..httpClientAdapter = adapter;
      addTearDown(dio.close);
      final repo = ApiOrganizationRepository(dio);
      final config = OrganizationUseCases(
        OrganizationTestRepository(),
      ).department(snapshot().configuration, id(2), 'Inbound', null, [id(1)]);
      final result = await repo.save(id(9), 1, config);
      expect(result, isA<ApiSuccess<int>>());
      expect((adapter.request!.data as Map)['revision'], 1);
      expect(
        ((adapter.request!.data as Map)['departments'] as List)
            .single['memberIds'],
        [id(1)],
      );
    },
  );
  test(
    'data boundary preserves authorization failure and support request ID',
    () async {
      final dio = Dio()
        ..httpClientAdapter = _ResponseAdapter({
          'message': 'Denied',
          'requestId': 'request-org',
          'code': 'ORGANIZATION_ACCESS_DENIED',
        }, status: 403);
      addTearDown(dio.close);
      final result = await ApiOrganizationRepository(dio).load(id(9));
      expect(result, isA<ApiFailure<OrganizationSnapshot>>());
      expect((result as ApiFailure).failure.requestId, 'request-org');
      expect((result as ApiFailure).failure.kind, FailureKind.authorization);
    },
  );
  test('malformed organization documents fail closed at the data boundary', () {
    expect(
      () => decodeOrganization({'revision': 'one', 'canManage': true}),
      throwsFormatException,
    );
  });
}
