import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/features/organization/domain/organization_models.dart';

sealed class OrganizationState {
  const OrganizationState();
}

final class OrganizationLoading extends OrganizationState {
  const OrganizationLoading();
}

final class OrganizationFailed extends OrganizationState {
  const OrganizationFailed(this.failure);
  final Failure failure;
}

final class OrganizationLoaded extends OrganizationState {
  const OrganizationLoaded(
    this.snapshot,
    this.draft, {
    this.dirty = false,
    this.saving = false,
    this.failure,
    this.notice,
  });
  final OrganizationSnapshot snapshot;
  final OrganizationConfiguration draft;
  final bool dirty, saving;
  final Failure? failure;
  final String? notice;
}
