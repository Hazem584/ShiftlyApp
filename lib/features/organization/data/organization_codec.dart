import 'package:shiftly/features/organization/domain/organization_models.dart';

Map<String, Object?> organizationMap(Object? raw) {
  if (raw is! Map) throw const FormatException('Invalid organization response');
  return Map<String, Object?>.from(raw);
}

List<Object?> organizationList(Object? raw) {
  if (raw is! List) throw const FormatException('Invalid organization list');
  return List<Object?>.from(raw);
}

String organizationText(Object? raw) {
  if (raw is! String || raw.isEmpty) {
    throw const FormatException('Invalid organization text');
  }
  return raw;
}

List<String> organizationStrings(Object? raw) =>
    List.unmodifiable(organizationList(raw).map(organizationText));
OrganizationSnapshot decodeOrganization(Object? raw) {
  final json = organizationMap(raw);
  if (json['revision'] is! int || json['canManage'] is! bool) {
    throw const FormatException('Invalid organization revision');
  }
  return OrganizationSnapshot(
    revision: json['revision']! as int,
    actorId: organizationId(json['actorId']),
    canManage: json['canManage']! as bool,
    permissionCatalog: organizationStrings(json['permissionCatalog']),
    people: organizationList(json['members']).map((v) {
      final m = organizationMap(v);
      return (
        id: organizationId(m['id']),
        name: organizationText(m['name']),
        role: organizationText(m['role']),
        status: organizationText(m['status']),
        jobTitle: m['jobTitle'] as String?,
        permissions: organizationStrings(m['permissions']),
      );
    }).toList(),
    configuration: OrganizationConfiguration(
      departments: organizationList(json['departments']).map((v) {
        final d = organizationMap(v);
        return (
          id: organizationId(d['id']),
          name: organizationText(d['name']),
          parentId: d['parentId'] as String?,
          memberIds: organizationStrings(d['memberIds']),
        );
      }).toList(),
      roles: organizationList(json['roles']).map((v) {
        final r = organizationMap(v);
        return (
          id: organizationId(r['id']),
          name: organizationText(r['name']),
          permissions: organizationStrings(r['permissions']),
        );
      }).toList(),
      grants: organizationList(json['grants']).map((v) {
        final g = organizationMap(v);
        return (
          id: organizationId(g['id']),
          roleId: organizationId(g['roleId']),
          membershipId: organizationId(g['membershipId']),
          departmentId: g['departmentId'] as String?,
          includeDescendants: g['includeDescendants'] as bool,
        );
      }).toList(),
    ),
  );
}

Map<String, Object?> encodeOrganization(
  int revision,
  OrganizationConfiguration config,
) => {
  'revision': revision,
  'departments': [
    for (final d in config.departments)
      {
        'id': d.id,
        'name': d.name,
        'parentId': d.parentId,
        'memberIds': d.memberIds,
      },
  ],
  'roles': [
    for (final r in config.roles)
      {'id': r.id, 'name': r.name, 'permissions': r.permissions},
  ],
  'grants': [
    for (final g in config.grants)
      {
        'id': g.id,
        'roleId': g.roleId,
        'membershipId': g.membershipId,
        'departmentId': g.departmentId,
        'includeDescendants': g.includeDescendants,
      },
  ],
};

String organizationId(Object? raw) {
  final value = organizationText(raw);
  if (!RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-4[0-9a-fA-F]{3}-[89abAB][0-9a-fA-F]{3}-[0-9a-fA-F]{12}$',
  ).hasMatch(value)) {
    throw const FormatException('Invalid organization ID');
  }
  return value;
}
