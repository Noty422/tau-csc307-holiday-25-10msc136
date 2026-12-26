import 'package:material_ui/material_ui.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Student Toolkit',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff3658c8)),
      scaffoldBackgroundColor: const Color(0xfff5f7fb),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xfff5f7fb),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xfff7f8fc),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xffe2e7f0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xff3658c8), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        margin: EdgeInsets.zero,
      ),
    ),
    home: const CalculatorHome(),
  );
}

class Course {
  Course(this.name, this.units, this.grade);
  final String name;
  final int units;
  final String grade;
  int get points =>
      const {'A': 5, 'B': 4, 'C': 3, 'D': 2, 'E': 1, 'F': 0}[grade]!;
}

class CalculatorHome extends StatefulWidget {
  const CalculatorHome({super.key});
  @override
  State<CalculatorHome> createState() => _CalculatorHomeState();
}

class _CalculatorHomeState extends State<CalculatorHome> {
  final _value = TextEditingController();
  final _courseName = TextEditingController();
  final _units = TextEditingController();
  String _category = 'Temperature';
  String _from = '°C';
  String _to = '°F';
  String _result = '';
  String _grade = 'A';
  final List<Course> _courses = [];
  final _formKey = GlobalKey<FormState>();
  final Map<String, List<String>> _unitsByCategory = const {
    'Temperature': ['°C', '°F'],
    'Length': ['m', 'cm', 'ft'],
    'Weight': ['kg', 'g', 'lb'],
  };

  @override
  void dispose() {
    _value.dispose();
    _courseName.dispose();
    _units.dispose();
    super.dispose();
  }

  double _convert(double value) {
    if (_category == 'Temperature') {
      if (_from == _to) return value;
      return _from == '°C' ? value * 9 / 5 + 32 : (value - 32) * 5 / 9;
    }
    const length = {'m': 1.0, 'cm': .01, 'ft': .3048};
    const weight = {'kg': 1.0, 'g': .001, 'lb': .453592};
    final factors = _category == 'Length' ? length : weight;
    return value * factors[_from]! / factors[_to]!;
  }

  double get _gpa {
    final credits = _courses.fold<int>(0, (sum, course) => sum + course.units);
    if (credits == 0) return 0;
    return _courses.fold<int>(
          0,
          (sum, course) => sum + course.units * course.points,
        ) /
        credits;
  }

  int get _credits =>
      _courses.fold<int>(0, (sum, course) => sum + course.units);

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        toolbarHeight: 76,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xffe8edff),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.school_rounded, color: Color(0xff3658c8)),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Student toolkit', style: TextStyle(fontSize: 17)),
                Text(
                  'A little help with your studies',
                  style: TextStyle(fontSize: 12, color: Color(0xff778196)),
                ),
              ],
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(64),
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: _ToolkitTabs(),
          ),
        ),
      ),
      body: TabBarView(children: [_converter(), _cgpa()]),
    ),
  );

  Widget _pageContent({
    required String eyebrow,
    required String title,
    required String description,
    required Widget child,
  }) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
    children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eyebrow.toUpperCase(),
                style: const TextStyle(
                  color: Color(0xff5269bd),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.6),
              ),
              const SizedBox(height: 6),
              Text(
                description,
                style: const TextStyle(color: Color(0xff778196), height: 1.5),
              ),
              const SizedBox(height: 22),
              child,
            ],
          ),
        ),
      ),
    ],
  );

  Widget _converter() => _pageContent(
    eyebrow: 'Quick conversion',
    title: 'Convert your units',
    description: 'Choose a category, enter a value, and get a clear result.',
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Conversion category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: _unitsByCategory.keys
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (value) => setState(() {
                _category = value!;
                _from = _unitsByCategory[value]!.first;
                _to = _unitsByCategory[value]!.last;
                _result = '';
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _value,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
                signed: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Enter a value',
                prefixIcon: Icon(Icons.pin_outlined),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _unitDropdown(
                    _from,
                    (value) => setState(() => _from = value),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Expanded(
                  child: _unitDropdown(
                    _to,
                    (value) => setState(() => _to = value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  final value = double.tryParse(_value.text.trim());
                  if (value == null) {
                    setState(
                      () => _result = 'Enter a valid number to convert.',
                    );
                    return;
                  }
                  setState(
                    () =>
                        _result = '${_convert(value).toStringAsFixed(2)} $_to',
                  );
                },
                icon: const Icon(Icons.swap_horiz_rounded),
                label: const Text('Convert units'),
              ),
            ),
            if (_result.isNotEmpty) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xffeef2ff),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'RESULT',
                      style: TextStyle(
                        color: Color(0xff5269bd),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _result,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: const Color(0xff253b8c),
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );

  Widget _unitDropdown(String value, ValueChanged<String> change) =>
      DropdownButtonFormField<String>(
        initialValue: value,
        decoration: const InputDecoration(labelText: 'Unit'),
        items: _unitsByCategory[_category]!
            .map((unit) => DropdownMenuItem(value: unit, child: Text(unit)))
            .toList(),
        onChanged: (unit) => change(unit!),
      );

  Widget _cgpa() => _pageContent(
    eyebrow: 'Grade tracker',
    title: 'Calculate your GPA',
    description: 'Add your courses and credits to see your weighted grade.',
    child: Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff314da9), Color(0xff627ce0)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .15),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.auto_graph_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current GPA',
                        style: TextStyle(color: Colors.white70),
                      ),
                      Text(
                        _gpa.toStringAsFixed(2),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 32,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '$_credits credits',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextFormField(
                    controller: _courseName,
                    decoration: const InputDecoration(
                      labelText: 'Course title or code',
                      prefixIcon: Icon(Icons.menu_book_outlined),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Enter a course title'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _units,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Credit units',
                            prefixIcon: Icon(Icons.stacked_bar_chart_rounded),
                          ),
                          validator: (value) {
                            final number = int.tryParse(value ?? '');
                            return number == null || number <= 0
                                ? 'Use a positive number'
                                : null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _grade,
                          decoration: const InputDecoration(labelText: 'Grade'),
                          items: ['A', 'B', 'C', 'D', 'E', 'F']
                              .map(
                                (grade) => DropdownMenuItem(
                                  value: grade,
                                  child: Text(grade),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(() => _grade = value!),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () {
                        if (!_formKey.currentState!.validate()) return;
                        setState(() {
                          _courses.add(
                            Course(
                              _courseName.text.trim(),
                              int.parse(_units.text),
                              _grade,
                            ),
                          );
                          _courseName.clear();
                          _units.clear();
                          _formKey.currentState!.reset();
                        });
                      },
                      icon: const Icon(Icons.add_rounded),
                      label: const Text('Add course'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Text(
                'Your courses',
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              Text(
                '${_courses.length} added',
                style: const TextStyle(color: Color(0xff778196)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_courses.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'Your added courses will appear here.',
                style: TextStyle(color: Color(0xff778196)),
              ),
            ),
          for (var i = 0; i < _courses.length; i++)
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xffe8edff),
                  foregroundColor: const Color(0xff3658c8),
                  child: Text(_courses[i].grade),
                ),
                title: Text(
                  _courses[i].name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${_courses[i].units} credits · Grade ${_courses[i].grade}',
                ),
                trailing: IconButton(
                  tooltip: 'Remove course',
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => setState(() => _courses.removeAt(i)),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _ToolkitTabs extends StatelessWidget {
  const _ToolkitTabs();

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    decoration: BoxDecoration(
      color: const Color(0xffe9edf6),
      borderRadius: BorderRadius.circular(16),
    ),
    padding: const EdgeInsets.all(4),
    child: TabBar(
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      indicator: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      labelColor: const Color(0xff304ca8),
      unselectedLabelColor: const Color(0xff78839b),
      labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
      tabs: const [
        Tab(text: 'Unit converter'),
        Tab(text: 'CGPA calculator'),
      ],
    ),
  );
}
