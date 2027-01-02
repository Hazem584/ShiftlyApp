import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:shiftly/core/localization/app_localizations.dart';
import 'package:shiftly/features/field_tracking/domain/entities/live_field_employee.dart';

Widget buildLiveFieldMapBody(
  BuildContext context,
  List<LiveFieldEmployee> employees,
) {
  final markers = <Marker>[];
  final polylines = <Polyline>[];
  LatLng center = const LatLng(30.0444, 31.2357);
  final scheme = Theme.of(context).colorScheme;

  for (final emp in employees) {
    final route = emp.points
        .map((p) => LatLng(p.latitude, p.longitude))
        .toList(growable: false);
    if (route.length >= 2) {
      polylines.add(
        Polyline(points: route, color: scheme.primary, strokeWidth: 3.5),
      );
    }
    if (emp.latestLatitude != null && emp.latestLongitude != null) {
      final pos = LatLng(emp.latestLatitude!, emp.latestLongitude!);
      center = pos;
      markers.add(
        Marker(
          point: pos,
          width: 40,
          height: 40,
          child: Tooltip(
            message: emp.fullName,
            child: Icon(Icons.location_on, color: scheme.primary, size: 34),
          ),
        ),
      );
    }
    for (final v in emp.visits) {
      markers.add(
        Marker(
          point: LatLng(v.latitude, v.longitude),
          width: 30,
          height: 30,
          child: Tooltip(
            message: v.clientName ?? emp.fullName,
            child: Icon(Icons.flag_circle, color: scheme.error, size: 26),
          ),
        ),
      );
    }
  }

  return Column(
    children: [
      Expanded(
        flex: 3,
        child: FlutterMap(
          options: MapOptions(initialCenter: center, initialZoom: 12),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'app.shiftly.workforce',
            ),
            if (polylines.isNotEmpty) PolylineLayer(polylines: polylines),
            if (markers.isNotEmpty) MarkerLayer(markers: markers),
          ],
        ),
      ),
      Expanded(
        flex: 2,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: employees.length,
          itemBuilder: (context, i) {
            final e = employees[i];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.delivery_dining_outlined),
                title: Text(e.fullName),
                subtitle: Text(
                  context
                      .tr('{n} visits logged')
                      .replaceAll('{n}', '${e.visitCount}'),
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}
