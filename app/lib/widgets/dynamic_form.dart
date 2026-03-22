import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/form_definition.dart';
import '../providers/forms_provider.dart';
import 'fields/checkbox_field_widget.dart';
import 'fields/date_field_widget.dart';
import 'fields/dropdown_field_widget.dart';
import 'fields/number_field_widget.dart';
import 'fields/radio_field_widget.dart';
import 'fields/text_field_widget.dart';

class DynamicForm extends ConsumerStatefulWidget {
  final FormDefinition form;

  const DynamicForm({super.key, required this.form});

  @override
  ConsumerState<DynamicForm> createState() => _DynamicFormState();
}

class _DynamicFormState extends ConsumerState<DynamicForm> {
  final _formKey = GlobalKey<FormState>();

  void _submit() {
    // validate() triggers all FormField validators and shows inline errors
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // save() fires all onSaved callbacks → populates formValuesProvider
    _formKey.currentState!.save();

    final values = ref.read(formValuesProvider);
    _showSuccessDialog(values);
  }

  void _showSuccessDialog(Map<String, dynamic> values) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ── Header ──────────────────────────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green.shade600,
                  size: 40,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Submitted!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.form.title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 8),

              // ── Field values ─────────────────────────────────────────────
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: SingleChildScrollView(
                  child: Column(
                    children: widget.form.fields.map((field) {
                      final raw = values[field.id];
                      final display = raw == null || raw.toString().isEmpty
                          ? '—'
                          : raw.toString();

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                field.label,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 3,
                              child: Text(
                                display,
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w500),
                                textAlign: TextAlign.end,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),

              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Form title ─────────────────────────────────────────────────────
          Row(
            children: [
              Container(
                width: 4,
                height: 28,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.form.title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Padding(
            padding: const EdgeInsets.only(left: 16),
            child: Text(
              '${widget.form.fields.length} fields',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          const SizedBox(height: 24),

          // ── Fields ─────────────────────────────────────────────────────────
          ...widget.form.fields.map(
            (field) => Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: _buildField(field),
            ),
          ),

          const SizedBox(height: 8),

          // ── Submit button ──────────────────────────────────────────────────
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.send_rounded),
            label: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: Text('Submit Form', style: TextStyle(fontSize: 16)),
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildField(FormFieldModel field) {
    return switch (field.type) {
      FieldType.text => TextFieldWidget(field: field),
      FieldType.number => NumberFieldWidget(field: field),
      FieldType.dropdown => DropdownFieldWidget(field: field),
      FieldType.checkbox => CheckboxFieldWidget(field: field),
      FieldType.radio => RadioFieldWidget(field: field),
      FieldType.date => DateFieldWidget(field: field),
    };
  }
}
