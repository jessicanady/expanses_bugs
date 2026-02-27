import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:expenses_app/Models/expanses.dart';

class NewExpanses extends StatefulWidget {
  const NewExpanses({super.key, required this.onAddExpanses});

  final void Function(Expansesmodel) onAddExpanses;

  @override
  State<NewExpanses> createState() => _NewExpansesState();
}

class _NewExpansesState extends State<NewExpanses> {
  final _titlecontroller = TextEditingController();
  final _amountcontroller = TextEditingController();
  final formatter = DateFormat.yMd();

  Category _selectedCategory = Category.travel;
  DateTime? _selectedDate;

  @override
  void dispose() {
    _titlecontroller.dispose();
    _amountcontroller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          // Title
          TextField(
            controller: _titlecontroller,
            maxLength: 50,
            decoration: const InputDecoration(labelText: 'Title'),
          ),

          // Amount + Date
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _amountcontroller,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '\$',
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _selectedDate == null
                            ? 'No Date Selected'
                            : formatter.format(_selectedDate!),
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        final now = DateTime.now();
                        final firstDate =
                            DateTime(now.year - 1, now.month, now.day);

                        final pickedDate = await showDatePicker(
                          context: context,
                          initialDate: now,
                          firstDate: firstDate,
                          lastDate: now,
                        );

                        if (pickedDate == null) {
                          return;
                        }

                        setState(() {
                          _selectedDate = pickedDate;
                        });
                      },
                      icon: const Icon(Icons.calendar_month),
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Category + Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DropdownButton<Category>(
                value: _selectedCategory,
                items: Category.values.map((category) {
                  return DropdownMenuItem<Category>(
                    value: category,
                    child: Text(category.name.toUpperCase()),
                  );
                }).toList(),
                onChanged: (newValue) {
                  if (newValue == null) return;
                  setState(() {
                    _selectedCategory = newValue;
                  });
                },
              ),

              Row(
                children: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      final double? enteredAmount =
                          double.tryParse(_amountcontroller.text);

                      final bool amountIsValid =
                          enteredAmount != null && enteredAmount > 0;

                      if (_titlecontroller.text.trim().isEmpty ||
                          !amountIsValid ||
                          _selectedDate == null) {
                        return;
                      }

                      widget.onAddExpanses(
                        Expansesmodel(
                          title: _titlecontroller.text.trim(),
                          amount: enteredAmount,
                          date: _selectedDate!,
                          category: _selectedCategory,
                        ),
                      );

                      Navigator.pop(context);
                    },
                    child: const Text('Save Expanses'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}