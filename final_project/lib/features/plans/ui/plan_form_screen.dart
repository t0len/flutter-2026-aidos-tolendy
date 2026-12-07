import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/ui/error_message.dart';
import '../../../core/ui/formatters.dart';
import '../model/plan.dart';
import '../model/plan_priority.dart';
import '../state/plans_notifier.dart';
import 'discard_dialog.dart';
import 'plan_validators.dart';

class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({super.key, required this.initial});

  final Plan initial;

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _quantity;
  late final TextEditingController _note;
  late final TextEditingController _date;
  late PlanPriority _priority;
  late DateTime? _dueDate;
  late bool _bought;
  bool _saving = false;

  bool get _isNew => widget.initial.id.isEmpty;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    _quantity = TextEditingController(text: '${p.quantity}');
    _note = TextEditingController(text: p.note ?? '');
    _priority = p.priority;
    _dueDate = _isNew ? null : p.dueDate;
    _date = TextEditingController(
      text: _dueDate == null ? '' : formatDate(p.dueDate),
    );
    _bought = p.bought;
  }

  @override
  void dispose() {
    _quantity.dispose();
    _note.dispose();
    _date.dispose();
    super.dispose();
  }

  bool get _dirty {
    final p = widget.initial;
    return _quantity.text != '${p.quantity}' ||
        _note.text != (p.note ?? '') ||
        _priority != p.priority ||
        _bought != p.bought ||
        (_dueDate != null && _dueDate != p.dueDate);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2),
    );
    if (picked == null) return;
    setState(() {
      _dueDate = picked;
      _date.text = formatDate(picked);
    });
  }

  Future<void> _save() async {
    // `!` is safe: the key is attached to the Form in build.
    if (_saving || !_formKey.currentState!.validate()) return;
    final note = _note.text.trim();
    final plan = widget.initial.copyWith(
      quantity: int.parse(_quantity.text.trim()),
      priority: _priority,
      dueDate: _dueDate,
      bought: _bought,
      note: note.isEmpty ? null : note,
    );
    setState(() => _saving = true);
    try {
      final saved = await context.read<PlansNotifier>().save(plan);
      if (!mounted) return;
      Navigator.of(context).pop(saved);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
  }

  Future<void> _onPop(bool didPop, Object? result) async {
    if (didPop) return;
    if (await confirmDiscard(context) && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: _onPop,
      child: Scaffold(
        appBar: AppBar(title: Text(_isNew ? 'Add to my plan' : 'Edit plan')),
        body: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          onChanged: () => setState(() {}),
          child: ListView(
            padding: const EdgeInsets.all(16),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            children: [
              Text(
                widget.initial.productTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ..._fields(),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('plan-save'),
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _fields() => [
    TextFormField(
      key: const Key('plan-quantity'),
      controller: _quantity,
      decoration: const InputDecoration(labelText: 'Quantity'),
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      validator: validateQuantity,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
    const SizedBox(height: 12),
    DropdownButtonFormField<PlanPriority>(
      initialValue: _priority,
      decoration: const InputDecoration(labelText: 'Priority'),
      items: [
        for (final p in PlanPriority.values)
          DropdownMenuItem(value: p, child: Text(p.label)),
      ],
      onChanged: (p) => setState(() => _priority = p ?? _priority),
    ),
    const SizedBox(height: 12),
    TextFormField(
      key: const Key('plan-date'),
      controller: _date,
      readOnly: true,
      decoration: const InputDecoration(
        labelText: 'Buy by',
        suffixIcon: Icon(Icons.calendar_today),
      ),
      onTap: _pickDate,
      validator: (_) =>
          validateDueDate(_dueDate, isNew: _isNew, now: DateTime.now()),
    ),
    const SizedBox(height: 12),
    TextFormField(
      controller: _note,
      decoration: const InputDecoration(labelText: 'Note (optional)'),
      maxLines: 3,
      textInputAction: TextInputAction.done,
      validator: validateNote,
      onTapOutside: (_) => FocusScope.of(context).unfocus(),
    ),
    if (!_isNew)
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Already bought'),
        value: _bought,
        onChanged: (v) => setState(() => _bought = v),
      ),
  ];
}
