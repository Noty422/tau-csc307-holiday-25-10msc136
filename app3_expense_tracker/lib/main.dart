import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(const BudgetApp());

String _formatAmount(double amount) {
  final fixed = amount.abs().toStringAsFixed(2).split('.');
  final groupedInteger = fixed.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final sign = amount < 0 ? '-' : '';
  final decimals = fixed[1] == '00' ? '' : '.${fixed[1]}';
  return '$sign$groupedInteger$decimals';
}

class BudgetApp extends StatelessWidget {
  const BudgetApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Holiday Budget',
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff157a70)),
      scaffoldBackgroundColor: const Color(0xfff5f7f8),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xfff5f7f8),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xfff6f8f8),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xffe3e9e8)),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: EdgeInsets.zero,
      ),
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

  Map<String, Object> toJson() => {
    'title': title,
    'amount': amount,
    'category': category,
    'date': date.toIso8601String(),
    'income': income,
  };

  factory BudgetTransaction.fromJson(Map<String, dynamic> json) =>
      BudgetTransaction(
        title: json['title'] as String,
        amount: (json['amount'] as num).toDouble(),
        category: json['category'] as String,
        date: DateTime.parse(json['date'] as String),
        income: json['income'] as bool,
      );
}

class ExpenseHome extends StatefulWidget {
  const ExpenseHome({super.key});
  @override
  State<ExpenseHome> createState() => _ExpenseHomeState();
}

class _ExpenseHomeState extends State<ExpenseHome> {
  static const _storageKey = 'budget_transactions_v1';
  final List<BudgetTransaction> _transactions = [];
  String _filter = 'All';
  String _typeFilter = 'All types';

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final encoded = preferences.getString(_storageKey);
      if (encoded == null) return;
      final records = (jsonDecode(encoded) as List<dynamic>)
          .map((item) => BudgetTransaction.fromJson(
                Map<String, dynamic>.from(item as Map),
              ))
          .toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      if (!mounted) return;
      setState(() {
        _transactions
          ..clear()
          ..addAll(records);
      });
    } catch (_) {
      // Keep the dashboard usable if stored data is damaged or outdated.
    }
  }

  Future<void> _saveTransactions() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _storageKey,
      jsonEncode(_transactions.map((item) => item.toJson()).toList()),
    );
  }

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
    if (item != null && mounted) {
      setState(() {
        _transactions.add(item);
        _transactions.sort((a, b) => b.date.compareTo(a.date));
      });
      await _saveTransactions();
    }
  }

  void _remove(BudgetTransaction item) {
    final index = _transactions.indexOf(item);
    setState(() => _transactions.remove(item));
    _saveTransactions();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: const Text('Transaction deleted'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() => _transactions.insert(
              index.clamp(0, _transactions.length).toInt(),
              item,
            ));
            _saveTransactions();
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      toolbarHeight: 76,
      title: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xffe1f2ee),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.account_balance_wallet_rounded,
              color: Color(0xff157a70),
            ),
          ),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Holiday budget', style: TextStyle(fontSize: 17)),
              Text(
                'Your spending at a glance',
                style: TextStyle(fontSize: 12, color: Color(0xff71817f)),
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton.filledTonal(
          tooltip: 'Add transaction',
          onPressed: _add,
          icon: const Icon(Icons.add_rounded),
        ),
        const SizedBox(width: 12),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _add,
      backgroundColor: const Color(0xff157a70),
      foregroundColor: Colors.white,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add transaction'),
    ),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _summaryCard(context),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text(
                      'Transactions',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    Text(
                      '${_visible.length} records',
                      style: const TextStyle(color: Color(0xff71817f)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                _filters(),
                const SizedBox(height: 10),
                Expanded(
                  child: _visible.isEmpty
                      ? _emptyState()
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 84),
                          itemCount: _visible.length,
                          itemBuilder: (context, index) {
                            final item = _visible[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Dismissible(
                                key: ObjectKey(item),
                                direction: DismissDirection.endToStart,
                                onDismissed: (_) => _remove(item),
                                background: Container(
                                  alignment: Alignment.centerRight,
                                  padding: const EdgeInsets.only(right: 22),
                                  decoration: BoxDecoration(
                                    color: const Color(0xffc54444),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Icon(
                                    Icons.delete_outline_rounded,
                                    color: Colors.white,
                                  ),
                                ),
                                child: _transactionTile(item),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _summaryCard(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [Color(0xff126d64), Color(0xff279a85)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: const Color(0xff126d64).withValues(alpha: .16),
          blurRadius: 24,
          offset: const Offset(0, 12),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'AVAILABLE BALANCE',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 11,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '₦${_formatAmount(_income - _expenses)}',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            letterSpacing: -.6,
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: _summaryMetric(
                'Total income',
                _income,
                Icons.south_west_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryMetric(
                'Total expenses',
                _expenses,
                Icons.north_east_rounded,
              ),
            ),
          ],
        ),
      ],
    ),
  );

  Widget _summaryMetric(String label, double amount, IconData icon) =>
      Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
                  Text(
                    '₦${_formatAmount(amount)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _filters() => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _filterDropdown(
        value: _filter,
        values: const ['All', 'Food', 'Transport', 'Data', 'Other'],
        icon: Icons.tune_rounded,
        onChanged: (value) => setState(() => _filter = value),
      ),
      _filterDropdown(
        value: _typeFilter,
        values: const ['All types', 'Income', 'Expense'],
        icon: Icons.swap_vert_rounded,
        onChanged: (value) => setState(() => _typeFilter = value),
      ),
    ],
  );

  Widget _filterDropdown({
    required String value,
    required List<String> values,
    required IconData icon,
    required ValueChanged<String> onChanged,
  }) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0xffe4eae9)),
      borderRadius: BorderRadius.circular(14),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        value: value,
        icon: const Icon(Icons.keyboard_arrow_down_rounded),
        items: values
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: (next) => onChanged(next!),
        hint: Icon(icon, size: 18),
      ),
    ),
  );

  Widget _transactionTile(BudgetTransaction item) {
    final color = item.income
        ? const Color(0xff16866f)
        : const Color(0xffc25a4c);
    final icon = switch (item.category) {
      'Food' => Icons.restaurant_rounded,
      'Transport' => Icons.directions_bus_rounded,
      'Data' => Icons.wifi_rounded,
      _ => item.income ? Icons.south_west_rounded : Icons.receipt_long_rounded,
    };
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .10),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: color, size: 21),
        ),
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${item.category} · ${item.date.day}/${item.date.month}/${item.date.year}',
          style: const TextStyle(color: Color(0xff71817f)),
        ),
        trailing: Text(
          '${item.income ? '+' : '−'}₦${_formatAmount(item.amount)}',
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _emptyState() => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: const Color(0xffe1f2ee),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: Color(0xff157a70),
              size: 25,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Nothing to show yet',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: 3),
          const Text(
            'Add a transaction to start tracking your budget.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Color(0xff71817f)),
          ),
        ],
      ),
    ),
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

  double? _parseAmount(String? value) => double.tryParse(
    (value ?? '').replaceAll(',', '').replaceAll('₦', '').trim(),
  );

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
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
          children: [
            Text(
              'Add a record',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            const Text(
              'Keep your holiday spending and income up to date.',
              style: TextStyle(color: Color(0xff71817f)),
            ),
            const SizedBox(height: 22),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _title,
                        decoration: const InputDecoration(
                          labelText: 'Transaction title',
                          prefixIcon: Icon(Icons.edit_note_rounded),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? 'Enter a title'
                            : null,
                      ),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _amount,
                        inputFormatters: [_ThousandsSeparatorInputFormatter()],
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Amount',
                          prefixText: '₦ ',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        validator: (value) {
                          final amount = _parseAmount(value);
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
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: ['Food', 'Transport', 'Data', 'Other']
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(value),
                              ),
                            )
                            .toList(),
                        onChanged: (value) =>
                            setState(() => _category = value!),
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile.adaptive(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('This is income'),
                        subtitle: const Text('Turn on for money received'),
                        value: _income,
                        onChanged: (value) => setState(() => _income = value),
                      ),
                      const Divider(height: 24),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.calendar_month_outlined),
                        title: const Text('Transaction date'),
                        subtitle: Text(
                          '${_date.day}/${_date.month}/${_date.year}',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xff157a70),
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: () {
                            if (!_formKey.currentState!.validate()) return;
                            Navigator.pop(
                              context,
                              BudgetTransaction(
                                title: _title.text.trim(),
                                amount: _parseAmount(_amount.text)!,
                                category: _category,
                                date: _date,
                                income: _income,
                              ),
                            );
                          },
                          icon: const Icon(Icons.check_rounded),
                          label: const Text('Save transaction'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ThousandsSeparatorInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text.replaceAll(',', '');
    final cleaned = StringBuffer();
    var decimalAdded = false;
    for (final character in raw.split('')) {
      if (RegExp(r'\d').hasMatch(character)) {
        cleaned.write(character);
      } else if (character == '.' && !decimalAdded) {
        cleaned.write(character);
        decimalAdded = true;
      }
    }

    final value = cleaned.toString();
    final pieces = value.split('.');
    final groupedInteger = pieces.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final formatted = pieces.length == 1
        ? groupedInteger
        : '$groupedInteger.${pieces.last}';

    final oldCursor = newValue.selection.extentOffset
        .clamp(0, raw.length)
        .toInt();
    final meaningfulBeforeCursor = raw
        .substring(0, oldCursor)
        .replaceAll(RegExp(r'[^\d.]'), '')
        .length;
    var cursor = 0;
    var meaningfulSeen = 0;
    while (cursor < formatted.length && meaningfulSeen < meaningfulBeforeCursor) {
      if (formatted[cursor] != ',') meaningfulSeen++;
      cursor++;
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: cursor),
    );
  }
}
