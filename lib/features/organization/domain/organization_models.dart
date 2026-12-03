typedef OrganizationDepartment = ({
  String id,
  String name,
  String? parentId,
  List<String> memberIds,
});
typedef OrganizationRole = ({String id, String name, List<String> permissions});
typedef OrganizationGrant = ({
  String id,
  String roleId,
  String membershipId,
  String? departmentId,
  bool includeDescendants,
});
typedef OrganizationPerson = ({
  String id,
  String name,
  String role,
  String status,
  String? jobTitle,
  List<String> permissions,
});

class OrganizationConfiguration {
  OrganizationConfiguration({
    required List<OrganizationDepartment> departments,
    required List<OrganizationRole> roles,
    required List<OrganizationGrant> grants,
  }) : departments = List.unmodifiable(departments),
       roles = List.unmodifiable(roles),
       grants = List.unmodifiable(grants);
  final List<OrganizationDepartment> departments;
  final List<OrganizationRole> roles;
  final List<OrganizationGrant> grants;
  OrganizationConfiguration withDepartment(OrganizationDepartment value) =>
      OrganizationConfiguration(
        departments: [...departments.where((d) => d.id != value.id), value],
        roles: roles,
        grants: grants,
      );
  OrganizationConfiguration withRole(OrganizationRole value) =>
      OrganizationConfiguration(
        departments: departments,
        roles: [...roles.where((r) => r.id != value.id), value],
        grants: grants,
      );
  OrganizationConfiguration withGrant(OrganizationGrant value) =>
      OrganizationConfiguration(
        departments: departments,
        roles: roles,
        grants: [...grants.where((g) => g.id != value.id), value],
      );
  OrganizationConfiguration withoutGrant(String id) =>
      OrganizationConfiguration(
        departments: departments,
        roles: roles,
        grants: grants.where((g) => g.id != id).toList(),
      );
}

class OrganizationSnapshot {
  OrganizationSnapshot({
    required this.revision,
    required this.actorId,
    required this.canManage,
    required this.configuration,
    required List<OrganizationPerson> people,
    required List<String> permissionCatalog,
  }) : people = List.unmodifiable(people),
       permissionCatalog = List.unmodifiable(permissionCatalog);
  final int revision;
  final String actorId;
  final bool canManage;
  final OrganizationConfiguration configuration;
  final List<OrganizationPerson> people;
  final List<String> permissionCatalog;
}
