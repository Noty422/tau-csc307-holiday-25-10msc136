import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const NotesApp());

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Notes & Tasks',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff6551b8)),
      scaffoldBackgroundColor: const Color(0xfff6f5fa),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xfff6f5fa),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xfff8f7fb),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xffe8e5f1)),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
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
    final needsStarterNotes = raw == null ||
        (raw.trim() == '[]' &&
            !(preferences.getBool('tau_starter_notes_added_v1') ?? false));
    if (raw != null && !needsStarterNotes) {
      try {
        _notes = (jsonDecode(raw) as List<dynamic>)
            .map((item) => Note.fromJson(item as Map<String, dynamic>))
            .toList();
      } catch (_) {
        _notes = [];
      }
    } else {
      final now = DateTime.now();
      _notes = [
        Note(
          id: 'starter-csc307',
          title: 'Review CSC 307 practical',
          body: 'Run through the four Flutter apps and note any final fixes.',
          updatedAt: now,
          pinned: true,
        ),
        Note(
          id: 'starter-converter',
          title: 'Practice unit conversions',
          body: 'Try temperature, length, and weight examples in the toolkit.',
          updatedAt: now.subtract(const Duration(minutes: 8)),
        ),
        Note(
          id: 'starter-budget',
          title: 'Update holiday budget',
          body: 'Record food, transport, and data spending for today.',
          updatedAt: now.subtract(const Duration(minutes: 16)),
        ),
        Note(
          id: 'starter-files',
          title: 'Back up course materials',
          body:
              'Keep lecture notes and assignment files together in one folder.',
          updatedAt: now.subtract(const Duration(minutes: 24)),
        ),
        Note(
          id: 'starter-study-plan',
          title: 'Plan weekly study blocks',
          body: 'Choose a few short sessions for reading and coding practice.',
          updatedAt: now.subtract(const Duration(minutes: 32)),
        ),
      ];
      await preferences.setString(
        _storageKey,
        jsonEncode(_notes.map((note) => note.toJson()).toList()),
      );
      await preferences.setBool('tau_starter_notes_added_v1', true);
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
      if (index < 0) {
        _notes.add(result);
      } else {
        _notes[index] = result;
      }
    });
    await _save();
  }

  Future<void> _delete(Note note) async {
    setState(() => _notes.removeWhere((item) => item.id == note.id));
    await _save();
  }

  Future<void> _toggleDone(Note note, bool done) async {
    setState(() {
      note.done = done;
      note.updatedAt = DateTime.now();
    });
    await _save();
  }

  Future<void> _togglePin(Note note) async {
    setState(() => note.pinned = !note.pinned);
    await _save();
  }

  @override
  Widget build(BuildContext context) {
    final notes = _visible;
    final activeCount = _notes.where((note) => !note.done).length;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xffebe7fb),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.sticky_note_2_rounded,
                color: Color(0xff6551b8),
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Notes & tasks', style: TextStyle(fontSize: 17)),
                Text(
                  'Your plans, all in one place',
                  style: TextStyle(fontSize: 12, color: Color(0xff817b91)),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _edit(),
        backgroundColor: const Color(0xff6551b8),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New note'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 6, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A clearer head starts here.',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Capture a thought or keep a task moving.',
                            style: TextStyle(color: Color(0xff817b91)),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xffebe7fb),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        '$activeCount open',
                        style: const TextStyle(
                          color: Color(0xff5945aa),
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SearchBar(
                  controller: _search,
                  hintText: 'Search notes and tasks',
                  leading: const Icon(Icons.search_rounded),
                  elevation: const WidgetStatePropertyAll(0),
                  backgroundColor: const WidgetStatePropertyAll(Colors.white),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: const BorderSide(color: Color(0xffe8e5f1)),
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  trailing: [
                    if (_search.text.isNotEmpty)
                      IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Text(
                      _search.text.isEmpty ? 'Recent notes' : 'Search results',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      '${notes.length} items',
                      style: const TextStyle(color: Color(0xff817b91)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : notes.isEmpty
                      ? _emptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 88),
                          itemCount: notes.length,
                          itemBuilder: (context, index) {
                            final note = notes[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _noteCard(note),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _noteCard(Note note) => Card(
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _edit(note),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Checkbox(
                value: note.done,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                onChanged: (value) => _toggleDone(note, value ?? false),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            note.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              decoration: note.done
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: note.done ? const Color(0xff8c8798) : null,
                            ),
                          ),
                        ),
                        if (note.pinned) ...[
                          const SizedBox(width: 7),
                          const Icon(
                            Icons.push_pin_rounded,
                            size: 16,
                            color: Color(0xff6551b8),
                          ),
                        ],
                      ],
                    ),
                    if (note.body.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        note.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xff817b91),
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 7),
                    Text(
                      'Updated ${note.updatedAt.day}/${note.updatedAt.month}/${note.updatedAt.year}',
                      style: const TextStyle(
                        color: Color(0xff9792a2),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Note options',
              onSelected: (value) async {
                if (value == 'edit') {
                  await _edit(note);
                } else if (value == 'delete') {
                  await _delete(note);
                } else {
                  await _togglePin(note);
                }
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'edit', child: Text('Edit')),
                PopupMenuItem(
                  value: 'pin',
                  child: Text(note.pinned ? 'Unpin' : 'Pin'),
                ),
                const PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _emptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: const Color(0xffebe7fb),
              borderRadius: BorderRadius.circular(23),
            ),
            child: Icon(
              _search.text.isEmpty
                  ? Icons.note_add_outlined
                  : Icons.search_off_rounded,
              color: const Color(0xff6551b8),
              size: 30,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _search.text.isEmpty ? 'Start with a note' : 'No matches found',
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 5),
          Text(
            _search.text.isEmpty
                ? 'Your notes and tasks will show up here.'
                : 'Try a different word or phrase.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xff817b91)),
          ),
        ],
      ),
    ),
  );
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
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    title: Text(widget.note == null ? 'Create a note' : 'Edit note'),
    content: SizedBox(
      width: 420,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _title,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  prefixIcon: Icon(Icons.title_rounded),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Add a title'
                    : null,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _body,
                minLines: 4,
                maxLines: 8,
                decoration: const InputDecoration(
                  labelText: 'Note or task details',
                  alignLabelWithHint: true,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton.icon(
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
        icon: const Icon(Icons.check_rounded),
        label: const Text('Save note'),
      ),
    ],
  );
}
