import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}


class _SearchPageState extends State<SearchPage> {
  final List<bool> _isExpanded = [true, false];
  final Map<String, bool> _filters = {
    'No Kids Zone': false,
    'Pet-Friendly': false,
    'Free breakfast': false,
  };
  DateTime? _checkInDate;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Hotels'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                ExpansionPanelList(
                  expansionCallback: (int index, bool isExpanded) {
                    setState(() {
                      _isExpanded[index] = !isExpanded;
                    });
                  },
                  children: [
                    _buildFilterPanel(),
                    _buildDatePanel(),
                  ],
                ),
              ],
            ),
          ),
          _buildSearchButton(),
        ],
      ),
    );
  }

  ExpansionPanel _buildFilterPanel() {
    return ExpansionPanel(
      headerBuilder: (context, isExpanded) => const ListTile(title: Text('Filter')),
      body: Column(
        children: _filters.keys.map((String key) {
          return CheckboxListTile(
            title: Text(key),
            value: _filters[key],
            onChanged: (bool? value) {
              setState(() {
                _filters[key] = value!;
              });
            },
          );
        }).toList(),
      ),
      isExpanded: _isExpanded[0],
      canTapOnHeader: true,
    );
  }

  ExpansionPanel _buildDatePanel() {
    return ExpansionPanel(
      headerBuilder: (context, isExpanded) => const ListTile(title: Text('Date')),
      body: ListTile(
        leading: const Icon(Icons.calendar_today),
        title: const Text('Check-in Date'),
        subtitle: Text(_checkInDate == null
            ? 'Select a date'
            : DateFormat('yyyy-MM-dd').format(_checkInDate!)),
        onTap: _selectDate,
      ),
      isExpanded: _isExpanded[0],
      canTapOnHeader: true,
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _checkInDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null && picked != _checkInDate) {
      setState(() {
        _checkInDate = picked;
      });
    }
  }

  Widget _buildSearchButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 24.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 50),
        ),
        onPressed: _showSelectionsDialog,
        child: const Text('Search'),
      ),
    );
  }
  
  void _showSelectionsDialog() {
    final selectedFilters = _filters.entries
        .where((entry) => entry.value)
        .map((entry) => entry.key)
        .toList();

    String content = '■ Selected Filters:\n';
    content += selectedFilters.isNotEmpty ? '  - ${selectedFilters.join('\n  - ')}' : '  None';
    content += '\n\n■ Check-in Date:\n';
    content += _checkInDate != null ? '  ${DateFormat('yyyy-MM-dd').format(_checkInDate!)}' : '  Not selected';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Your Selections'),
        content: Text(content),
        actions: [
          TextButton(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}