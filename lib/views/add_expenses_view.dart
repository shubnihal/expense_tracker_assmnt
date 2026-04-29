import 'dart:math';

import 'package:assignment_task/providers/expenses_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AddExpensesView extends StatefulWidget {
  final Map<String, dynamic>? expense;
  const AddExpensesView({super.key, this.expense});

  @override
  State<AddExpensesView> createState() => _AddExpensesViewState();
}

class _AddExpensesViewState extends State<AddExpensesView> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _amountController;
  String selectedCurrency = "USD";
  String selectedCategory = "Food";

  List<String> currencies = ["USD", "EUR"];
  final List<String> categories = [
    "Food",
    "Transport",
    "Entertainment",
    "Utilities",
    "Other",
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(
      text: widget.expense?['title'] ?? "",
    );
    _amountController = TextEditingController(
      text: widget.expense != null ? widget.expense!['amount'].toString() : "",
    );
    if (widget.expense != null) {
      selectedCurrency = widget.expense!['currency'] ?? "USD";
      selectedCategory = widget.expense!['category'] ?? "Food";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Add Expense")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(labelText: "Title"),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a title";
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(labelText: "Amount"),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter an amount";
                  }
                  if (double.tryParse(value) == null) {
                    return "Please enter a valid number";
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                value: selectedCurrency,
                items: currencies
                    .map(
                      (currency) => DropdownMenuItem(
                        value: currency,
                        child: Text(currency),
                      ),
                    )
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCurrency = value!;
                  });
                },
                decoration: InputDecoration(labelText: "Currency"),
              ),
              SizedBox(height: 20),
              Text(
                "Category",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              _buildAnimatedCategory(),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveExpense,
                child: Text("Save Expense"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedCategory() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: categories.map((category) {
        bool isSelected = category == selectedCategory;
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedCategory = category;
            });
          },
          child: AnimatedContainer(
            duration: Duration(milliseconds: 300),
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue : Colors.grey[300],
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              category,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  void _saveExpense() {
    if (_formKey.currentState!.validate()) {
      final expProd = Provider.of<ExpensesProvider>(context, listen: false);
      expProd.addExpenses(
        _titleController.text,
        double.parse(_amountController.text),
        selectedCurrency,
        selectedCategory,
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Expense added successfully!")));
      Navigator.pop(context);
    }
  }
}
