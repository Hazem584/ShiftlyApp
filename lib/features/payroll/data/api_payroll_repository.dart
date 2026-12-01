import 'package:shiftly/core/network/api_client.dart';
import 'package:shiftly/core/serialization/api_model_parser.dart';
import 'package:shiftly/features/payroll/domain/payroll_repository.dart';

class ApiPayrollRepository implements PayrollRepository {
  const ApiPayrollRepository(this._client);
  final ApiClient _client;

  @override
  Future<WorkspacePayrollPolicy> getPolicy(String workspaceId) async {
    final response = await _client.dio.get<Object?>(
      '/workspaces/$workspaceId/payroll/policy',
    );
    return WorkspacePayrollPolicy.fromJson(
      ApiModelParser.map(response.data, 'payroll policy'),
    );
  }

  @override
  Future<WorkspacePayrollPolicy> updatePolicy(
    String workspaceId, {
    String? currency,
    String? latePolicyMode,
    double? lateDeductionMultiplier,
    int? lateThresholdCount,
    double? latePenaltyDays,
    int? standardMonthlyHours,
  }) async {
    final response = await _client.dio.patch<Object?>(
      '/workspaces/$workspaceId/payroll/policy',
      data: {
        'currency': ?currency,
        'latePolicyMode': ?latePolicyMode,
        'lateDeductionMultiplier': ?lateDeductionMultiplier,
        'lateThresholdCount': ?lateThresholdCount,
        'latePenaltyDays': ?latePenaltyDays,
        'standardMonthlyHours': ?standardMonthlyHours,
      },
    );
    return WorkspacePayrollPolicy.fromJson(
      ApiModelParser.map(response.data, 'payroll policy'),
    );
  }

  @override
  Future<PayrollEntriesBundle> listEntries(
    String workspaceId, {
    String? employeeMembershipId,
    String? kind,
    String? status,
    String? from,
    String? to,
  }) async {
    final response = await _client.dio.get<Object?>(
      '/workspaces/$workspaceId/payroll/entries',
      queryParameters: {
        'employeeMembershipId': ?employeeMembershipId,
        'kind': ?kind,
        'status': ?status,
        'from': ?from,
        'to': ?to,
      },
    );
    final body = ApiModelParser.map(response.data, 'payroll entries');
    final policy = WorkspacePayrollPolicy.fromJson(
      ApiModelParser.map(body['policy'], 'payroll policy'),
    );
    final list = ApiModelParser.list(body['data'], 'payroll entries list')
        .map((e) => PayrollEntry.fromJson(ApiModelParser.map(e, 'entry')))
        .toList();
    final summary = ApiModelParser.map(body['summary'], 'payroll summary');
    return PayrollEntriesBundle(
      policy: policy,
      entries: list,
      advancesTotal: (summary['advances'] as num?)?.toDouble() ?? 0,
      bonusesTotal: (summary['bonuses'] as num?)?.toDouble() ?? 0,
      penaltiesTotal: (summary['penalties'] as num?)?.toDouble() ?? 0,
      pendingAdvancesCount:
          ApiModelParser.optionalInteger(summary['pendingAdvancesCount']) ?? 0,
    );
  }

  @override
  Future<PayrollEntry> createEntry(
    String workspaceId, {
    required String employeeMembershipId,
    required String kind,
    required double amount,
    required String effectiveDate,
    required String reason,
  }) async {
    final response = await _client.dio.post<Object?>(
      '/workspaces/$workspaceId/payroll/entries',
      data: {
        'employeeMembershipId': employeeMembershipId,
        'kind': kind,
        'amount': amount,
        'effectiveDate': effectiveDate,
        'reason': reason,
      },
    );
    return PayrollEntry.fromJson(
      ApiModelParser.map(response.data, 'payroll entry'),
    );
  }

  @override
  Future<PayrollEntry> requestAdvance(
    String workspaceId, {
    required double amount,
    String? effectiveDate,
    required String reason,
  }) async {
    final response = await _client.dio.post<Object?>(
      '/workspaces/$workspaceId/payroll/advances/request',
      data: {
        'amount': amount,
        'effectiveDate': ?effectiveDate,
        'reason': reason,
      },
    );
    return PayrollEntry.fromJson(
      ApiModelParser.map(response.data, 'advance request'),
    );
  }

  @override
  Future<PayrollEntry> reviewEntry(
    String workspaceId,
    String entryId, {
    required String decision,
    String? reviewNote,
  }) async {
    final note = reviewNote?.trim();
    final response = await _client.dio.post<Object?>(
      '/workspaces/$workspaceId/payroll/entries/$entryId/review',
      data: {
        'decision': decision,
        if (note != null && note.isNotEmpty) 'reviewNote': note,
      },
    );
    return PayrollEntry.fromJson(
      ApiModelParser.map(response.data, 'reviewed entry'),
    );
  }

  @override
  Future<void> cancelEntry(String workspaceId, String entryId) async {
    await _client.dio.delete<Object?>(
      '/workspaces/$workspaceId/payroll/entries/$entryId',
    );
  }
}
