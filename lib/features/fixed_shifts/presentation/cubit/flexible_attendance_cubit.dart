import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shiftly/core/device/attendance_device_info.dart';
import 'package:shiftly/core/error/api_exception.dart';
import 'package:shiftly/core/error/failure.dart';
import 'package:shiftly/core/location/captured_selfie.dart';
import 'package:shiftly/core/location/location_reader.dart';
import 'package:shiftly/core/location/selfie_capture.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/fixed_shift_repository.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shift_cubit_helpers.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/fixed_shifts_cubit.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_clock_out.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_host.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_attendance_loader.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/flexible_clock_in_controller.dart';
import 'package:shiftly/features/fixed_shifts/presentation/cubit/offline_punch_enqueue_helper.dart';

class FlexibleAttendanceCubit extends Cubit<FlexibleAttendanceState>
    implements FlexibleAttendanceHost {
  FlexibleAttendanceCubit(
    this._repository, {
    this.onAttendanceChanged,
    String Function()? uuid,
    DateTime Function()? now,
    AttendanceLocationReader? locationReader,
    this._selfieReader,
    this._selfieCaptureReader,
    this._deviceInfoReader,
  }) : _now = now ?? DateTime.now,
       _uuid = uuid ?? fixedShiftUuid,
       _locationReader = locationReader ?? readDeviceAttendanceLocation,
       super(const FlexibleAttendanceState());
  final FixedShiftRepository _repository;
  final FutureOr<void> Function()? onAttendanceChanged;
  final String Function() _uuid;
  final DateTime Function() _now;
  final AttendanceLocationReader _locationReader;
  final AttendanceSelfieReader? _selfieReader;
  final Future<CapturedSelfie?> Function({required bool requiredForPunch})?
  _selfieCaptureReader;
  final Future<AttendanceDeviceInfo?> Function()? _deviceInfoReader;
  bool _lastLivenessVerified = false;
  FeatureSessionScope? _scope;
  int _generation = 0, _revision = 0;
  bool _refreshQueued = false, _busy = false;
  Future<void>? _loadInFlight;
  final _consumed = <String>{};
  late final _clockIn = FlexibleClockInController(this);

  void bindSession(FeatureSessionScope? scope) {
    final valid = scope?.isEmployee == true ? scope : null;
    if (_scope == valid) return;
    _scope = valid;
    _generation++;
    _revision++;
    _refreshQueued = false;
    _busy = false;
    _consumed.clear();
    _loadInFlight = null;
    emit(const FlexibleAttendanceState());
    if (valid != null) unawaited(load());
  }

  Future<void> load({bool refresh = false}) {
    if (_scope == null) return Future.value();
    if (_busy) {
      _refreshQueued = true;
      return Future.value();
    }
    if (_loadInFlight case final running?) {
      if (refresh && !_refreshQueued) {
        _refreshQueued = true;
        _revision++;
      }
      return running;
    }
    final revision = ++_revision;
    late final Future<void> future;
    future = loadFlexibleAttendance(this, refresh: refresh, revision: revision)
        .whenComplete(() async {
          if (!identical(_loadInFlight, future)) return;
          _loadInFlight = null;
          if (_refreshQueued && !_busy) {
            _refreshQueued = false;
            await load(refresh: true);
          }
        });
    return _loadInFlight = future;
  }

  Future<void> dismissRejectedOfflinePunches() async {
    final current = _scope;
    if (current == null) return;
    await clearRejectedOfflinePunchesForScope(current);
    await load();
  }

  Future<FixedShiftMutationResult> clockOut() => performFlexibleClockOut(this);
  Future<FixedShiftMutationResult> clockIn(EligibleShiftOccurrence entry) =>
      _clockIn.clockIn(entry);
  Future<FixedShiftMutationResult> recoverClockIn() async {
    if (state.offlinePending == 0) return _clockIn.recoverClockIn();
    await load(refresh: true);
    return state.offlinePending == 0 && state.current?.isOpen == true
        ? FixedShiftMutationResult.success
        : FixedShiftMutationResult.queued;
  }

  @override
  FeatureSessionScope? get scope => _scope;
  @override
  int get generation => _generation;
  @override
  bool get busy => _busy;
  @override
  Set<String> get consumed => _consumed;
  @override
  FixedShiftRepository get repository => _repository;
  @override
  String newRequestId() => _uuid();
  @override
  DateTime now() => _now();
  @override
  Future<AttendanceLocationPoint?> readLocation({
    required bool requiredForPunch,
  }) async {
    final mode = state.eligibility?.geofenceMode ?? 'OFF';
    if (mode == 'OFF') return null;
    return _locationReader(
      requiredForPunch: requiredForPunch && mode == 'ENFORCE',
    );
  }

  @override
  bool get lastSelfieLivenessVerified => _lastLivenessVerified;

  @override
  Future<AttendanceDeviceInfo?> readDeviceInfo() =>
      _deviceInfoReader?.call() ?? Future.value(null);

  @override
  Future<String?> readSelfie() async {
    _lastLivenessVerified = false;
    final mode = state.eligibility?.selfieMode ?? 'OFF';
    if (mode == 'OFF') return null;
    final required = mode == 'REQUIRED';
    String? selfie;
    if (_selfieCaptureReader != null) {
      final captured = await _selfieCaptureReader(requiredForPunch: required);
      _lastLivenessVerified = captured?.livenessVerified ?? false;
      selfie = captured?.base64;
    } else {
      selfie = await _selfieReader?.call(requiredForPunch: required);
    }
    if ((selfie == null || selfie.isEmpty) && required) {
      throw const ApiException(
        code: 'SELFIE_REQUIRED',
        message: 'Take a front-camera selfie to clock in at this workspace.',
        kind: FailureKind.validation,
      );
    }
    return selfie;
  }

  @override
  void emitState(FlexibleAttendanceState value) => emit(value);
  @override
  bool current(FeatureSessionScope scope, int gen, int rev) =>
      !isClosed && _scope == scope && _generation == gen && _revision == rev;
  @override
  int beginMutation() {
    _busy = true;
    _loadInFlight = null;
    _refreshQueued = false;
    return ++_revision;
  }

  @override
  void release(FeatureSessionScope scope, int gen, int rev) {
    if (!current(scope, gen, rev)) return;
    _busy = false;
    if (_refreshQueued) {
      _refreshQueued = false;
      unawaited(load(refresh: true));
    }
  }

  @override
  Future<void> refreshAfterMutation(
    FeatureSessionScope scope,
    int gen,
    int rev,
  ) => refreshAfterAttendanceMutation(
    this,
    scope,
    gen,
    rev,
    onAttendanceChanged,
  );
}
