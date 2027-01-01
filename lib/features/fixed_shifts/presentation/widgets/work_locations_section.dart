import 'package:flutter/material.dart';
import 'package:shiftly/core/session/feature_scope.dart';
import 'package:shiftly/features/fixed_shifts/domain/repositories/work_location_repository.dart';

import 'work_locations_section_state.dart';

class WorkLocationsSection extends StatefulWidget {
  const WorkLocationsSection({
    super.key,
    required this.scope,
    required this.repository,
    required this.isCurrent,
    this.onChanged,
  });
  final FeatureSessionScope scope;
  final WorkLocationRepository repository;
  final bool Function() isCurrent;
  final VoidCallback? onChanged;

  @override
  State<WorkLocationsSection> createState() => WorkLocationsSectionState();
}
