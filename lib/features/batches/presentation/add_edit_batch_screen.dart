import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/smooth_circular_loader.dart';
import '../application/batch_provider.dart';
import '../domain/batch_model.dart';

class AddEditBatchScreen extends ConsumerStatefulWidget {
  final Batch? batch;

  const AddEditBatchScreen({super.key, this.batch});

  @override
  ConsumerState<AddEditBatchScreen> createState() => _AddEditBatchScreenState();
}

class _AddEditBatchScreenState extends ConsumerState<AddEditBatchScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _locationController;
  late TextEditingController _initialBirdsController;
  late String _status;
  DateTime _startDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.batch?.name ?? '');
    _locationController = TextEditingController(text: widget.batch?.location ?? '');
    _initialBirdsController = TextEditingController(text: widget.batch?.initialBirdCount.toString() ?? '');
    _status = widget.batch?.status ?? 'Active';
    if (widget.batch != null) {
      _startDate = widget.batch!.startDate;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _initialBirdsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _startDate) {
      setState(() {
        _startDate = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final newBatch = Batch(
      id: widget.batch?.id ?? '', // ID generated in backend/repo
      name: _nameController.text.trim(),
      startDate: _startDate,
      initialBirdCount: int.parse(_initialBirdsController.text.trim()),
      currentBirdCount: widget.batch?.currentBirdCount ?? int.parse(_initialBirdsController.text.trim()),
      status: _status,
      location: _locationController.text.trim(),
      ageInDays: widget.batch?.ageInDays ?? DateTime.now().difference(_startDate).inDays,
      totalEggs: widget.batch?.totalEggs ?? 0,
      totalFeedKg: widget.batch?.totalFeedKg ?? 0.0,
      mortality: widget.batch?.mortality ?? 0,
    );

    try {
      if (widget.batch == null) {
        await ref.read(batchNotifierProvider.notifier).addBatch(newBatch);
      } else {
        await ref.read(batchNotifierProvider.notifier).updateBatch(newBatch);
      }
      
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.batch == null ? 'Batch added' : 'Batch updated')),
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
    final isEditing = widget.batch != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Batch' : 'Add Batch'),
      ),
      body: _isLoading
          ? const SmoothCircularLoader(label: 'Saving batch...')
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingM),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Batch Name *'),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    TextFormField(
                      controller: _locationController,
                      decoration: const InputDecoration(labelText: 'Location (Shed) *'),
                      validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    TextFormField(
                      controller: _initialBirdsController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Initial Bird Count *'),
                      validator: (val) {
                        if (val == null || val.isEmpty) return 'Required';
                        if (int.tryParse(val) == null) return 'Must be a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    DropdownButtonFormField<String>(
                      value: _status,
                      decoration: const InputDecoration(labelText: 'Status'),
                      items: ['Active', 'Completed'].map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                      onChanged: (val) => setState(() => _status = val!),
                    ),
                    const SizedBox(height: AppTheme.spacingM),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Start Date'),
                      subtitle: Text(DateFormat.yMMMd().format(_startDate)),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: _pickDate,
                    ),
                    const SizedBox(height: AppTheme.spacingXl),
                    ElevatedButton(
                      onPressed: _submit,
                      child: Text(isEditing ? 'Update Batch' : 'Add Batch'),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
