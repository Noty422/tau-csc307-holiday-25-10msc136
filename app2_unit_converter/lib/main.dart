import 'package:material_ui/material_ui.dart';

void main() => runApp(const CalculatorApp());

class CalculatorApp extends StatelessWidget {
  const CalculatorApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Unit & CGPA Calculator',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xff2563eb),
      useMaterial3: true,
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

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Student Toolkit'),
        bottom: const TabBar(
          tabs: [
            Tab(text: 'Unit converter'),
            Tab(text: 'CGPA calculator'),
          ],
        ),
      ),
      body: TabBarView(children: [_converter(), _cgpa()]),
    ),
  );

  Widget _converter() => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      DropdownButtonFormField<String>(
        initialValue: _category,
        decoration: const InputDecoration(
          labelText: 'Category',
          border: OutlineInputBorder(),
        ),
        items: _unitsByCategory.keys
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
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
          labelText: 'Value',
          border: OutlineInputBorder(),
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
          const Padding(
            padding: EdgeInsets.all(8),
            child: Icon(Icons.arrow_forward),
          ),
          Expanded(
            child: _unitDropdown(_to, (value) => setState(() => _to = value)),
          ),
        ],
      ),
      const SizedBox(height: 18),
      FilledButton.icon(
        onPressed: () {
          final value = double.tryParse(_value.text.trim());
          if (value == null) {
            setState(() => _result = 'Enter a valid number to convert.');
            return;
          }
          setState(
            () => _result = '${_convert(value).toStringAsFixed(2)} $_to',
          );
        },
        icon: const Icon(Icons.calculate_outlined),
        label: const Text('Convert'),
      ),
      if (_result.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Text(
            _result,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
    ],
  );

  Widget _unitDropdown(String value, ValueChanged<String> change) =>
      DropdownButtonFormField<String>(
        initialValue: value,
        decoration: const InputDecoration(border: OutlineInputBorder()),
        items: _unitsByCategory[_category]!
            .map((unit) => DropdownMenuItem(value: unit, child: Text(unit)))
            .toList(),
        onChanged: (unit) => change(unit!),
      );

  Widget _cgpa() => Form(
    key: _formKey,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        TextFormField(
          controller: _courseName,
          decoration: const InputDecoration(
            labelText: 'Course title or code',
            border: OutlineInputBorder(),
          ),
          validator: (value) => value == null || value.trim().isEmpty
              ? 'Enter a course title'
              : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _units,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Credit units',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            final number = int.tryParse(value ?? '');
            return number == null || number <= 0
                ? 'Enter a positive whole number'
                : null;
          },
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _grade,
          decoration: const InputDecoration(
            labelText: 'Grade',
            border: OutlineInputBorder(),
          ),
          items: ['A', 'B', 'C', 'D', 'E', 'F']
              .map(
                (grade) => DropdownMenuItem(value: grade, child: Text(grade)),
              )
              .toList(),
          onChanged: (value) => setState(() => _grade = value!),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            setState(() {
              _courses.add(
                Course(_courseName.text.trim(), int.parse(_units.text), _grade),
              );
              _courseName.clear();
              _units.clear();
              _formKey.currentState!.reset();
            });
          },
          icon: const Icon(Icons.add),
          label: const Text('Add course'),
        ),
        Card(
          child: ListTile(
            title: const Text('Current GPA'),
            trailing: Text(
              _gpa.toStringAsFixed(2),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        for (var i = 0; i < _courses.length; i++)
          ListTile(
            title: Text(_courses[i].name),
            subtitle: Text(
              '${_courses[i].units} credits · Grade ${_courses[i].grade}',
            ),
            trailing: IconButton(
              tooltip: 'Remove course',
              icon: const Icon(Icons.delete_outline),
              onPressed: () => setState(() => _courses.removeAt(i)),
            ),
          ),
      ],
    ),
  );
}
