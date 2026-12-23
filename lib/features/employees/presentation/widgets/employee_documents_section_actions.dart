import 'package:flutter/material.dart';
import 'package:shiftly/core/di/service_locator.dart';
import 'package:shiftly/core/error/api_error_parser.dart';
import 'package:shiftly/core/services/toast_service.dart';
import 'package:shiftly/features/employees/domain/entities/employee_document.dart';
import 'package:shiftly/features/employees/domain/repositories/employee_documents_repository.dart';
import 'package:shiftly/features/employees/presentation/dialogs/add_employee_document_dialog.dart';

import 'employee_documents_section.dart';

abstract class EmployeeDocumentsSectionActions
    extends State<EmployeeDocumentsSection> {
  List<EmployeeDocument> docs = const [];
  bool loading = true;
  EmployeeDocumentsRepository? get repo =>
      getIt.isRegistered<EmployeeDocumentsRepository>()
      ? getIt<EmployeeDocumentsRepository>()
      : null;

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(covariant EmployeeDocumentsSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workspaceId != widget.workspaceId ||
        oldWidget.membershipId != widget.membershipId) {
      load();
    }
  }

  Future<void> load() async {
    final repo = this.repo;
    if (repo == null) return setState(() => loading = false);
    try {
      final list = await repo.listForEmployee(
        widget.workspaceId,
        widget.membershipId,
      );
      if (mounted) {
        setState(() {
          docs = list;
          loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> add() async {
    final repo = this.repo;
    if (repo == null) return;
    final res = await showAddEmployeeDocumentDialog(context);
    if (res == null || !mounted) return;
    try {
      final created = await repo.create(
        widget.workspaceId,
        widget.membershipId,
        type: res.type,
        title: res.title,
        documentNumber: res.documentNumber,
        expiresAt: res.expiresAt,
      );
      if (res.file != null) {
        final f = res.file!;
        try {
          await repo.uploadFile(
            widget.workspaceId,
            widget.membershipId,
            created.id,
            bytes: f.bytes,
            fileName: f.name,
            mimeType: f.mimeType,
          );
        } catch (e) {
          if (mounted) {
            ToastService.error(
              context,
              message: ApiErrorParser.parse(e).message,
            );
          }
          await load();
          return;
        }
      }
      if (mounted) ToastService.success(context, message: 'Document added.');
      await load();
    } catch (e) {
      if (mounted) {
        ToastService.error(context, message: ApiErrorParser.parse(e).message);
      }
    }
  }
}
