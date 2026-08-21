import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../application/feed_provider.dart';
import '../domain/feed_model.dart';
import '../../batches/application/batch_provider.dart';

class AddEditFeedScreen extends ConsumerStatefulWidget {
  final FeedEntry? entry;

  const AddEditFeedScreen({super.key, this.entry});

  @override
  ConsumerState<AddEditFeedScreen> createState() => _AddEditFeedScreenState();
}

class _AddEditFeedScreenState extends ConsumerState<AddEditFeedScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedBatchName;
  late TextEditingController _weightController;
  late TextEditingController _costController;
  late TextEditingController _typeController;
  late TextEditingController _supplierController;
  DateTime _date = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedBatchName = widget.entry?.batchName;
    _weightController = TextEditingController(text: widget.entry?.feedWeight.toString() ?? '');
    _costController = TextEditingController(text: widget.entry?.feedCost.toString() ?? '');
    _typeController = TextEditingController(text: widget.entry?.feedType ?? '');
    _supplierController = TextEditingController(text: widget.entry?.supplier ?? '');
    if (widget.entry != null) {
      _date = widget.entry!.date;
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _costController.dispose();
    _typeController.dispose();
    _supplierController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _date) {
      setState(() {
        _date = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedBatchName == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a batch')));
      return;
    }

    setState(() => _isLoading = true);

    final newEntry = FeedEntry(
      id: widget.entry?.id ?? '', // ID generated in backend
      batchName: _selectedBatchName!,
      date: _date,
      feedWeight: double.parse(_weightController.text.trim()),
      feedCost: double.parse(_costController.text.trim()),
      feedType: _typeController.text.trim(),
      supplier: _supplierController.text.trim(),
      enteredBy: 'Admin',
    );

    try {
      if (widget.entry == null) {
        await ref.read(feedNotifierProvider.notifier).addFeedEntry(newEntry);
      } else {
        await ref.read(feedNotifierProvider.notifier).updateFeedEntry(newEntry);
      }
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.entry == null ? 'Entry added' : 'Entry updated')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.entry != null;
    final batchesState = ref.watch(batchNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Feed Entry' : 'Add Feed Entry'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    batchesState.when(
                      data: (batches) {
                        final activeBatches = batches.where((b) => b.status == 'Active').toList();
                        if (activeBatches.isEmpty && !isEditing) {
                           return const Text('No active batches found. Please create a batch first.', style: TextStyle(color: Colors.red));
                        }
                        
                        // Ensure selected batch is in list if editing
                        if (isEditing && !activeBatches.any((b) => b.name == _selectedBatchName)) {
                          _selectedBatchName = null; 
                        }

                        return DropdownButtonFormField<String>(
                          value: _selectedBatchName,
                          decoration: const InputDecoration(labelText: 'Select Batch *'),
                          items: activeBatches.map((b) => DropdownMenuItem(value: b.name, child: Text(b.name))).toList(),
                          onChanged: (val) => setState(() => _selectedBatchName = val),
                          validator: (val) => val == null ? 'Required' : null,
                        );
                      },
                      loading: () => const CircularProgressIndicator(),
                      error: (err, _) => Text('Error loading batches: $err'),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Entry Date'),
                      subtitle: Text(DateFormat.yMMMd().format(_date)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    TextFormField(
                      controller: _weightController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Feed Consumed (kg) *'),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (double.tryParse(val) == null) return 'Must be a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    TextFormField(
                      controller: _costController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Total Cost *'),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (double.tryParse(val) == null) return 'Must be a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    TextFormField(
                      controller: _typeController,
                      decoration: const InputDecoration(labelText: 'Feed Type (Optional)'),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    TextFormField(
                      controller: _supplierController,
                      decoration: const InputDecoration(labelText: 'Supplier (Optional)'),
                    ),
                    const SizedBox(height: AppTheme.spacingXl),
                    ElevatedButton(
                      onPressed: _submit,
                      child: Text(isEditing ? 'Update Entry' : 'Add Entry'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
