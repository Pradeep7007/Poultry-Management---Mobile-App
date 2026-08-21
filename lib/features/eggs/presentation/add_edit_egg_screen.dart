import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../application/egg_provider.dart';
import '../domain/egg_model.dart';
import '../../batches/application/batch_provider.dart';
import '../../batches/domain/batch_model.dart';
import '../../dashboard/application/statistics_provider.dart';

class AddEditEggScreen extends ConsumerStatefulWidget {
  final EggEntry? entry;

  const AddEditEggScreen({super.key, this.entry});

  @override
  ConsumerState<AddEditEggScreen> createState() => _AddEditEggScreenState();
}

class _AddEditEggScreenState extends ConsumerState<AddEditEggScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedBatchName;
  late TextEditingController _producedController;
  late TextEditingController _soldController;
  late TextEditingController _damagedController;
  late TextEditingController _priceController;
  DateTime _date = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _selectedBatchName = widget.entry?.batchName;
    _producedController = TextEditingController(text: widget.entry?.eggsProduced.toString() ?? '');
    _soldController = TextEditingController(text: widget.entry?.eggsSold.toString() ?? '0');
    _damagedController = TextEditingController(text: widget.entry?.damagedEggs.toString() ?? '0');
    _priceController = TextEditingController(text: widget.entry?.eggPrice.toString() ?? '');
    if (widget.entry != null) {
      _date = widget.entry!.date;
    }
  }

  @override
  void dispose() {
    _producedController.dispose();
    _soldController.dispose();
    _damagedController.dispose();
    _priceController.dispose();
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
    
    // FORM VALIDATION LOGIC FOR AVAILABLE STOCK (CRITICAL LOGIC)
    try {
      final stats = ref.read(statisticsProvider);
      int eggsProducedToday = int.parse(_producedController.text.trim());
      int eggsSoldToday = int.parse(_soldController.text.trim());
      int damagedEggsToday = int.parse(_damagedController.text.trim());
      
      // Calculate available stock excluding current entry if editing
      int currentStock = stats.availableEggStock;
      if (widget.entry != null) {
         currentStock = currentStock - widget.entry!.eggsProduced + widget.entry!.eggsSold + widget.entry!.damagedEggs;
      }

      int newStockAfterSale = currentStock + eggsProducedToday;
      if ((eggsSoldToday + damagedEggsToday) > newStockAfterSale) {
        throw Exception('Eggs sold and damaged cannot exceed eggs produced today plus available stock ($currentStock).');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      setState(() => _isLoading = false);
      return;
    }

    final newEntry = EggEntry(
      id: widget.entry?.id ?? '', // ID generated in backend
      batchName: _selectedBatchName!,
      date: _date,
      eggsProduced: int.parse(_producedController.text.trim()),
      eggsSold: int.parse(_soldController.text.trim()),
      damagedEggs: int.parse(_damagedController.text.trim()),
      eggPrice: double.parse(_priceController.text.trim()),
      profitPerEgg: widget.entry?.profitPerEgg ?? 0.0, // simplified for now
      enteredBy: 'Admin',
    );

    try {
      if (widget.entry == null) {
        await ref.read(eggNotifierProvider.notifier).addEggEntry(newEntry);
      } else {
        await ref.read(eggNotifierProvider.notifier).updateEggEntry(newEntry);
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
        title: Text(isEditing ? 'Edit Egg Entry' : 'Add Egg Entry'),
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
                          _selectedBatchName = null; // or fetch it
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
                      controller: _producedController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Eggs Produced *'),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (int.tryParse(val) == null) return 'Must be a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    TextFormField(
                      controller: _soldController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Eggs Sold'),
                      validator: (val) {
                        if (val != null && val.isNotEmpty && int.tryParse(val) == null) return 'Must be a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    TextFormField(
                      controller: _damagedController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Damaged Eggs'),
                      validator: (val) {
                        if (val != null && val.isNotEmpty && int.tryParse(val) == null) return 'Must be a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    TextFormField(
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Egg Price (per egg) *'),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (double.tryParse(val) == null) return 'Must be a valid number';
                        return null;
                      },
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
