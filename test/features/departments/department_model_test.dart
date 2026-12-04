import 'package:flutter_test/flutter_test.dart';
import 'package:shiftly/features/departments/domain/department_model.dart';

void main() {
  group('DepartmentModel.fromJson', () {
    test('parses backend list item with leaderName and memberCount', () {
      final model = DepartmentModel.fromJson(<String, Object?>{
        'id': 'dept-1',
        'workspaceId': 'ws-1',
        'name': 'Inbound',
        'description': null,
        'joinCode': '44E4B03613',
        'leaderMembershipId': 'm-1',
        'leaderName': 'Ahmed Ali',
        'leader': <String, Object?>{
          'id': 'm-1',
          'fullName': 'Ahmed Ali',
        },
        'memberCount': 5,
      });

      expect(model.id, 'dept-1');
      expect(model.name, 'Inbound');
      expect(model.joinCode, '44E4B03613');
      expect(model.leaderName, 'Ahmed Ali');
      expect(model.memberCount, 5);
    });

    test('falls back to nested leader.profile.fullName when leaderName absent', () {
      final model = DepartmentModel.fromJson(<String, Object?>{
        'id': 'dept-2',
        'workspaceId': 'ws-1',
        'name': 'Outbound',
        'leader': <String, Object?>{
          'profile': <String, Object?>{'fullName': 'Sara Hassan'},
        },
        '_count': <String, Object?>{'members': 3},
      });

      expect(model.leaderName, 'Sara Hassan');
      expect(model.memberCount, 3);
    });
  });
}
