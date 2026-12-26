import 'package:material_ui/material_ui.dart';

void main() => runApp(const BudgetApp());

class BudgetApp extends StatelessWidget {
  const BudgetApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Holiday Budget',
    theme: ThemeData(
      colorSchemeSeed: const Color(0xff0f766e),
      useMaterial3: true,
    ),
    home: const ExpenseHome(),
  );
}

class BudgetTransaction {
  BudgetTransaction({
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    required this.income,
  });
  final String title;
  final double amount;
  final String category;
  final DateTime date;
  final bool income;
}

class ExpenseHome extends StatefulWidget {
  const ExpenseHome({super.key});
  @override
  State<ExpenseHome> createState() => _ExpenseHomeState();
}

class _ExpenseHomeState extends State<ExpenseHome> {
  final List<BudgetTransaction> _transactions = [];
  String _filter = 'All';
  String _typeFilter = 'All types';
  double get _income => _transactions
      .where((item) => item.income)
      .fold(0, (sum, item) => sum + item.amount);
  double get _expenses => _transactions
      .where((item) => !item.income)
      .fold(0, (sum, item) => sum + item.amount);
  List<BudgetTransaction> get _visible => _transactions
      .where(
        (item) =>
            (_filter == 'All' || item.category == _filter) &&
            (_typeFilter == 'All types' ||
                (_typeFilter == 'Income' && item.income) ||
                (_typeFilter == 'Expense' && !item.income)),
      )
      .toList();

  Future<void> _add() async {
    final item = await Navigator.of(context).push<BudgetTransaction>(
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );
    if (item != null && mounted) setState(() => _transactions.insert(0, item));
  }

  void _remove(BudgetTransaction item) {
    final index = _transactions.indexOf(item);
    setState(() => _transactions.remove(item));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Transaction deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => setState(() => _transactions.insert(index, item)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Holiday Budget'),
      actions: [
        IconButton(
          tooltip: 'Add transaction',
          onPressed: _add,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _add,
      icon: const Icon(Icons.add),
      label: const Text('Add transaction'),
    ),
    body: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
      children: [
        Card(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available balance',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 5),
                Text(
                  '₦${(_income - _expenses).toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _amountSummary(
                        'Income',
                        _income,
                        Icons.arrow_downward,
                        Colors.green,
                      ),
                    ),
                    Expanded(
                      child: _amountSummary(
                        'Expenses',
                        _expenses,
                        Icons.arrow_upward,
                        Colors.red,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Transactions', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            DropdownButton<String>(
              value: _filter,
              items: ['All', 'Food', 'Transport', 'Data', 'Other']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _filter = value!),
            ),
            DropdownButton<String>(
              value: _typeFilter,
              items: ['All types', 'Income', 'Expense']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _typeFilter = value!),
            ),
          ],
        ),
        if (_visible.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 36),
            child: Center(
              child: Text('No transactions yet. Add one to get started.'),
            ),
          ),
        for (final item in _visible)
          Dismissible(
            key: ObjectKey(item),
            direction: DismissDirection.endToStart,
            onDismissed: (_) => _remove(item),
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              color: Colors.red,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Icon(
                    item.income ? Icons.south_west : Icons.north_east,
                  ),
                ),
                title: Text(item.title),
                subtitle: Text(
                  '${item.category} · ${item.date.day}/${item.date.month}/${item.date.year}',
                ),
                trailing: Text(
                  '${item.income ? '+' : '−'}₦${item.amount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: item.income ? Colors.green : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _amountSummary(
    String label,
    double amount,
    IconData icon,
    Color color,
  ) => Row(
    children: [
      Icon(icon, color: color),
      const SizedBox(width: 5),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            Text(
              '₦${amount.toStringAsFixed(2)}',
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ],
  );
}

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});
  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  String _category = 'Food';
  bool _income = false;
  DateTime _date = DateTime.now();
  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (value != null) setState(() => _date = value);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Add transaction')),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(
              labelText: 'Title',
              border: OutlineInputBorder(),
            ),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Enter a title' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Amount (₦)',
              border: OutlineInputBorder(),
            ),
            validator: (value) {
              final amount = double.tryParse(value ?? '');
              return amount == null || amount <= 0
                  ? 'Enter an amount greater than zero'
                  : null;
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(
              labelText: 'Category',
              border: OutlineInputBorder(),
            ),
            items: ['Food', 'Transport', 'Data', 'Other']
                .map(
                  (value) => DropdownMenuItem(value: value, child: Text(value)),
                )
                .toList(),
            onChanged: (value) => setState(() => _category = value!),
          ),
          SwitchListTile(
            title: const Text('This is income'),
            value: _income,
            onChanged: (value) => setState(() => _income = value),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Date'),
            subtitle: Text('${_date.day}/${_date.month}/${_date.year}'),
            trailing: const Icon(Icons.calendar_month),
            onTap: _pickDate,
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () {
              if (!_formKey.currentState!.validate()) return;
              Navigator.pop(
                context,
                BudgetTransaction(
                  title: _title.text.trim(),
                  amount: double.parse(_amount.text),
                  category: _category,
                  date: _date,
                  income: _income,
                ),
              );
            },
            child: const Text('Save transaction'),
          ),
        ],
      ),
    ),
  );
}
