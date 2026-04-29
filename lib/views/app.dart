import 'package:assignment_task/providers/expenses_provider.dart';
import 'package:assignment_task/views/add_expenses_view.dart';
import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    var provider = Provider.of<ExpensesProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Offline First Expense Tracker"),
        // actions: [Text("Total: ${provider.totalAmount.toStringAsFixed(2)}")],
      ),
      body: ListView.builder(
        itemCount: provider.exp.length,
        itemBuilder: (context, index) {
          var item = provider.exp[index];
          return Dismissible(
            background: Container(
              color: Colors.red,
              child: Icon(Icons.delete, color: Colors.white),
            ),
            key: Key(item['id'].toString()),
            onDismissed: (direction) {
              provider.deleteExpense(item['id']);
            },
            child: ListTile(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddExpensesView(expense: item),
                  ),
                );
              },
              title: Text("${item['title']}"),
              subtitle: Text("${item['amount']} ${item['currency']}"),
              trailing: Icon(
                item['sync_status'] == 0 ? Icons.cloud_done : Icons.cloud_off,
                color: item['sync_status'] == 0 ? Colors.green : Colors.red,
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddExpensesView()),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
