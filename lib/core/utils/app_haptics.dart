import 'dart:async';

import 'package:flutter/services.dart';

void _safeHaptic(Future<void> Function() action) {
  unawaited(action().catchError((_) {}));
}

/// Light tactile feedback for tab, chip, and filter switches.
void hapticSelection() => _safeHaptic(HapticFeedback.selectionClick);

/// Subtle impact for secondary confirmations.
void hapticLight() => _safeHaptic(HapticFeedback.lightImpact);

/// Clear confirmation feedback for punches, approvals, and key actions.
void hapticMedium() => _safeHaptic(HapticFeedback.mediumImpact);

/// Stronger feedback for destructive or high-weight events.
void hapticHeavy() => _safeHaptic(HapticFeedback.heavyImpact);
