import 'activity.dart';

String sceneCaption(Activity activity) => switch (activity) {
  Activity.run => 'Ready for a new day?',
  Activity.cycle => 'Every step counts',
  Activity.laptop => 'Time to get things done',
  Activity.boxes => 'One box at a time',
  Activity.coffee => 'Coffee ready?',
  Activity.clock => 'A new shift, a fresh start',
  Activity.roster => 'A clear schedule, a better day',
  Activity.analytics => 'The numbers tell a story',
  Activity.meeting => 'Success starts with a team',
  Activity.approve => 'One decision moves the team forward',
  Activity.attendance => 'Who’s on shift today?',
  Activity.assign => 'A role for everyone',
  _ => throw ArgumentError.value(activity, 'activity', 'Refresh-only scene'),
};
