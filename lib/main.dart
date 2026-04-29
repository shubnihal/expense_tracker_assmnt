import 'package:assignment_task/providers/expenses_provider.dart';
import 'package:assignment_task/views/app.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ExpensesProvider(),
      child: MaterialApp(home: MyApp()),
    ),
  );
}
