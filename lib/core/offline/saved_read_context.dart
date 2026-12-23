import 'read_sync_state.dart';

class SavedReadContext {
  const SavedReadContext(this.owner, this.generation, this.category, this.key);

  final String owner;
  final int generation;
  final ReadCategory category;
  final String key;
}
