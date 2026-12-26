import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const NotesApp());

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Offline Notes',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xff7c3aed),
      useMaterial3: true,
    ),
    home: const NotesHome(),
  );
}

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
    this.done = false,
    this.pinned = false,
  });
  final String id;
  String title;
  String body;
  DateTime updatedAt;
  bool done;
  bool pinned;
  Map<String, Object> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
    'done': done,
    'pinned': pinned,
  };
  factory Note.fromJson(Map<String, dynamic> json) => Note(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    updatedAt:
        DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    done: json['done'] as bool? ?? false,
    pinned: json['pinned'] as bool? ?? false,
  );
}

class NotesHome extends StatefulWidget {
  const NotesHome({super.key});
  @override
  State<NotesHome> createState() => _NotesHomeState();
}

class _NotesHomeState extends State<NotesHome> {
  static const _storageKey = 'tau_offline_notes_v1';
  final _search = TextEditingController();
  List<Note> _notes = [];
  bool _loading = true;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw != null) {
      try {
        _notes = (jsonDecode(raw) as List<dynamic>)
            .map((item) => Note.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _notes = [];
      }
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(_notes.map((note) => note.toJson()).toList()),
    );
  }

  List<Note> get _visible {
    final query = _search.text.trim().toLowerCase();
    final result = _notes
        .where(
          (note) =>
              note.title.toLowerCase().contains(query) ||
              note.body.toLowerCase().contains(query),
        )
        .toList();
    result.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return result;
  }

  Future<void> _edit([Note? note]) async {
    final result = await showDialog<Note>(
      context: context,
      builder: (_) => NoteEditor(note: note),
    );
    if (result == null || !mounted) return;
    setState(() {
      final index = _notes.indexWhere((item) => item.id == result.id);
      if (index < 0)
        _notes.add(result);
      else
        _notes[index] = result;
    });
    await _save();
  }

  Future<void> _delete(Note note) async {
    setState(() => _notes.removeWhere((item) => item.id == note.id));
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final notes = _visible;
    return Scaffold(
      appBar: AppBar(title: const Text('Notes & Tasks')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        icon: const Icon(Icons.add),
        label: const Text('New note'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: SearchBar(
              controller: _search,
              hintText: 'Search title or content',
              leading: const Icon(Icons.search),
              onChanged: (_) => setState(() {}),
              trailing: [
                if (_search.text.isNotEmpty)
                  IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : notes.isEmpty
                ? Center(
                    child: Text(
                      _search.text.isEmpty
                          ? 'No notes yet. Create your first note.'
                          : 'No matching notes.',
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 100),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return Card(
                        child: ListTile(
                          isThreeLine: note.body.isNotEmpty,
                          leading: Checkbox(
                            value: note.done,
                            onChanged: (value) async {
                              setState(() {
                                note.done = value ?? false;
                                note.updatedAt = DateTime.now();
                              });
                              await _save();
                            },
                          ),
                          title: Text(
                            note.title,
                            style: TextStyle(
                              decoration: note.done
                                  ? TextDecoration.lineThrough
                                  : null,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          subtitle: Text(
                            '${note.body.isEmpty ? '' : '${note.body}\n'}Updated ${note.updatedAt.day}/${note.updatedAt.month}/${note.updatedAt.year}',
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) async {
                              if (value == 'edit') {
                                await _edit(note);
                              } else if (value == 'delete') {
                                await _delete(note);
                              } else {
                                setState(() {
                                  note.pinned = !note.pinned;
                                });
                                await _save();
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem(
                                value: 'pin',
                                child: Text(note.pinned ? 'Unpin' : 'Pin'),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete'),
                              ),
                            ],
                          ),
                          onTap: () => _edit(note),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class NoteEditor extends StatefulWidget {
  const NoteEditor({super.key, this.note});
  final Note? note;
  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  final _formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.note?.title ?? '');
    _body = TextEditingController(text: widget.note?.body ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(widget.note == null ? 'New note' : 'Edit note'),
    content: Form(
      key: _formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _title,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Title'),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'Add a title' : null,
            ),
            TextField(
              controller: _body,
              minLines: 3,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: 'Note or task details',
              ),
            ),
          ],
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(
        onPressed: () {
          if (!_formKey.currentState!.validate()) return;
          Navigator.pop(
            context,
            Note(
              id:
                  widget.note?.id ??
                  DateTime.now().microsecondsSinceEpoch.toString(),
              title: _title.text.trim(),
              body: _body.text.trim(),
              updatedAt: DateTime.now(),
              done: widget.note?.done ?? false,
              pinned: widget.note?.pinned ?? false,
            ),
          );
        },
        child: const Text('Save'),
      ),
    ],
  );
}
