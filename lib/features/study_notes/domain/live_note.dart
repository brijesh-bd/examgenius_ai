import 'study_note.dart';

/// Builds the live note from blocks. Blocks are stored BY POSITION, so a
/// replay after reconnecting (the server resends every block so far) never
/// duplicates anything, and later blocks never move earlier ones.
class LiveNoteAssembler {
  final Map<String, List<Object?>> _lists = {};
  String _overview = '';
  ({int index, Map<String, dynamic> item})? _draft;

  bool get isEmpty =>
      _overview.isEmpty &&
      _lists.values.every((l) => l.every((x) => x == null)) &&
      _draft == null;

  /// Number of explanation sections already complete (for "new section" hints).
  int get sections =>
      (_lists['explanation'] ?? const []).whereType<Object>().length;

  /// Applies one event; true when the visible note changed.
  bool apply(NotesStreamEvent e) {
    switch (e) {
      case NotesBlock(:final key, :final index, :final item):
        if (key == 'overview') {
          if (item is! String || item == _overview) return false;
          _overview = item;
          return true;
        }
        final list = _lists.putIfAbsent(key, () => []);
        while (list.length <= index) {
          list.add(null);
        }
        final same =
            list[index] != null && list[index].toString() == item.toString();
        list[index] = item;
        if (key == 'explanation' && _draft?.index == index) _draft = null;
        return !same;
      case NotesDraft(:final index, :final item):
        final done = (_lists['explanation'] ?? const []);
        if (index < done.length && done[index] != null) return false;
        _draft = (index: index, item: item);
        return true;
      case NotesReset():
        _lists.clear();
        _overview = '';
        _draft = null;
        return true;
      default:
        return false;
    }
  }

  /// The note so far, parsed with the same model as a saved note.
  NoteContent content() {
    final json = <String, dynamic>{'overview': _overview};
    for (final MapEntry(:key, :value) in _lists.entries) {
      json[key] = [for (final x in value) ?x];
    }
    if (_draft case (index: _, :final item)) {
      json['explanation'] = [
        ...(json['explanation'] as List? ?? const []),
        item,
      ];
    }
    return NoteContent.fromJson(json);
  }

  /// True while a section is being written (shown as "Writing…").
  bool get writing => _draft != null;
}
