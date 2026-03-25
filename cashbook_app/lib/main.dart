import 'package:flutter/material.dart';
import 'dart:math';

void main() {
  runApp(const CashBookApp());
}

class CashBookApp extends StatelessWidget {
  const CashBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CashBook',
      theme: ThemeData(primarySwatch: Colors.green),
      home: const HomeScreen(),
    );
  }
}

class TransactionModel {
  final String id;
  final double amount;
  final String type;
  final String note;
  final DateTime date;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.note,
    required this.date,
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<TransactionModel> transactions = [];

  double get balance {
    double total = 0;
    for (var t in transactions) {
      if (t.type == 'income') {
        total += t.amount;
      } else {
        total -= t.amount;
      }
    }
    return total;
  }

  void addTransaction(double amount, String type, String note) {
    setState(() {
      transactions.add(TransactionModel(
        id: Random().nextDouble().toString(),
        amount: amount,
        type: type,
        note: note,
        date: DateTime.now(),
      ));
    });
  }

  void openAddDialog() {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String type = 'expense';

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Transaction"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Amount"),
            ),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: "Note"),
            ),
            DropdownButton<String>(
              value: type,
              items: const [
                DropdownMenuItem(value: 'income', child: Text("Income")),
                DropdownMenuItem(value: 'expense', child: Text("Expense")),
              ],
              onChanged: (val) {
                type = val!;
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              final amount = double.tryParse(amountController.text) ?? 0;
              addTransaction(amount, type, noteController.text);
              Navigator.pop(context);
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CashBook')),
      body: Column(
        children: [
          const SizedBox(height: 20),
          Text(
            "Balance: ${balance.toStringAsFixed(2)}",
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                final t = transactions[index];
                return ListTile(
                  title: Text(t.note),
                  subtitle: Text(t.type),
                  trailing: Text(
                    "${t.amount}",
                    style: TextStyle(
                      color: t.type == 'income' ? Colors.green : Colors.red,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: openAddDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}