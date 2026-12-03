import 'package:dio/dio.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/error/api_result.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/models/employee.dart';
import 'package:shiftly/features/organization/domain/organization_command.dart';
import 'package:shiftly/features/organization/domain/organization_models.dart';
import 'package:shiftly/features/organization/domain/organization_repository.dart';

import 'organization_codec.dart';

class ApiOrganizationRepository implements OrganizationRepository {
  const ApiOrganizationRepository(this._dio);
  final Dio _dio;
  String _path(String w) => '/workspaces/$w/organization';
  Future<ApiResult<T>> _boundary<T>(Future<T> Function() action) async {
    try {
      return ApiSuccess(await action());
    } catch (error) {
      final parsed = ApiErrorParser.parse(error);
      return ApiFailure(
        Failure(
          message: parsed.message,
          code: parsed.code,
          statusCode: parsed.statusCode,
          kind: parsed.kind,
          requestId: parsed.requestId,
        ),
      );
    }
  }

  @override
  Future<ApiResult<List<Employee>>> chatCandidates(String w, String g) =>
      _boundary(() async {
        final json = organizationMap(
          (await _dio.get<Object?>('/workspaces/$w/chat/groups/$g/candidates'))
              .data,
        );
        return organizationList(json['data']).map((v) {
          final p = organizationMap(v);
          return Employee(
            id: organizationText(p['id']),
            fullName: organizationText(p['name']),
            phone: null,
            email: null,
            jobTitle: p['jobTitle'] as String?,
            location: null,
            shift: null,
            startDate: null,
            employmentStatus: EmploymentStatus.active,
          );
        }).toList();
      });
  @override
  Future<ApiResult<void>> submit(
    String w,
    String m,
    OrganizationCommand command,
  ) => _boundary(() async {
    switch (command) {
      case OrganizationEmployeeChange(:final jobTitle, :final status):
        await _dio.patch<Object?>(
          '${_path(w)}/members/$m',
          data: {'jobTitle': jobTitle, 'status': status},
        );
      case OrganizationPayrollAdjustment(
        :final kind,
        :final amount,
        :final effectiveDate,
        :final reason,
      ):
        await _dio.post<Object?>(
          '${_path(w)}/payroll',
          data: {
            'employeeMembershipId': m,
            'kind': kind,
            'amount': amount,
            'effectiveDate': effectiveDate,
            'reason': reason,
          },
        );
      case OrganizationScheduleAssignment(
        :final templateId,
        :final weekdays,
        :final effectiveDate,
      ):
        await _dio.put<Object?>(
          '${_path(w)}/members/$m/schedule',
          data: {
            'shiftTemplateId': templateId,
            'expectedWeekdays': weekdays,
            'effectiveFrom': effectiveDate,
          },
        );
    }
  });
  @override
  Future<ApiResult<List<OrganizationTemplate>>> templates(String w, String m) =>
      _boundary(() async {
        final json = organizationMap(
          (await _dio.get<Object?>('${_path(w)}/members/$m/templates')).data,
        );
        return organizationList(json['data']).map((v) {
          final t = organizationMap(v);
          return (
            id: organizationText(t['id']),
            name: organizationText(t['name']),
          );
        }).toList();
      });
  @override
  Future<ApiResult<OrganizationSnapshot>> load(String w) => _boundary(
    () async => decodeOrganization((await _dio.get<Object?>(_path(w))).data),
  );
  @override
  Future<ApiResult<int>> save(
    String w,
    int revision,
    OrganizationConfiguration c,
  ) => _boundary(() async {
    final r = organizationMap(
      (await _dio.put<Object?>(
        _path(w),
        data: encodeOrganization(revision, c),
      )).data,
    );
    if (r['revision'] is! int) {
      throw const FormatException('Invalid saved revision');
    }
    return r['revision']! as int;
  });
  @override
  Future<ApiResult<List<OrganizationEntry>>> entries(
    String w,
    String m,
    String section,
    int page,
  ) => _boundary(() async {
    final json = organizationMap(
      (await _dio.get<Object?>(
        '${_path(w)}/members/$m/$section',
        queryParameters: {'page': page, 'limit': 20},
      )).data,
    );
    final rows = organizationList(
      json['data'] ?? json['history'] ?? json['entries'],
    );
    return rows.map((v) {
      final r = organizationMap(v);
      return (
        id: organizationText(r['id']),
        section: section,
        status: (r['reviewStatus'] ?? r['status'] ?? '') as String,
        fields: [
          for (final key in [
            'fullName',
            'email',
            'phone',
            'jobTitle',
            'joinedAt',
            'operationalDate',
            'clockInAt',
            'clockOutAt',
            'requestedIn',
            'requestedOut',
            'requestedClockInAt',
            'requestedClockOutAt',
            'startsAt',
            'endsAt',
            'reason',
            'rejectionReason',
            'reviewNote',
            'kind',
            'amount',
            'effectiveDate',
            'effectiveFrom',
            'effectiveTo',
          ])
            if (r[key] != null) (key, r[key].toString()),
        ],
      );
    }).toList();
  });
  @override
  Future<ApiResult<void>> review(
    String w,
    String section,
    String id,
    bool approve,
    String? reason,
  ) => _boundary(() async {
    await _dio.post<Object?>(
      '${_path(w)}/$section/$id/review',
      data: {
        'decision': approve ? 'APPROVED' : 'REJECTED',
        if (reason != null && reason.isNotEmpty)
          (section == 'corrections'
                  ? 'note'
                  : section == 'payroll'
                  ? 'reviewNote'
                  : 'rejectionReason'):
              reason,
      },
    );
  });
  @override
  Future<ApiResult<void>> createChat(
    String w,
    String name,
    String kind,
    String? departmentId,
    List<String> members,
    bool allHistory,
  ) => _boundary(() async {
    await _dio.post<Object?>(
      '/workspaces/$w/chat/groups',
      data: {
        'name': name,
        'kind': kind,
        'departmentId': ?departmentId,
        'memberMembershipIds': members,
        'historyPolicy': allHistory ? 'ALL' : 'SINCE_JOIN',
      },
    );
  });
}
