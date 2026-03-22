import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/form_definition.dart';
import '../../providers/forms_provider.dart';
import '../../utils/validator.dart';

class CheckboxFieldWidget extends ConsumerWidget {
  final FormFieldModel field;

  const CheckboxFieldWidget({super.key, required this.field});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return FormField<bool>(
      initialValue: false,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: (v) => validate(v ?? false, field.validations, field.type),
      onSaved: (v) =>
          ref.read(formValuesProvider.notifier).setValue(field.id, v ?? false),
      builder: (state) {
        final hasError = state.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Checkbox tile ──────────────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasError
                      ? colorScheme.error
                      : colorScheme.outlineVariant,
                  width: hasError ? 1.5 : 1,
                ),
              ),
              child: CheckboxListTile(
                value: state.value ?? false,
                onChanged: (v) => state.didChange(v),
                title: Text(
                  field.label,
                  style: textTheme.bodyMedium,
                ),
                controlAffinity: ListTileControlAffinity.leading,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            // ── Error text ─────────────────────────────────────────────────
            if (hasError)
              Padding(
                padding: const EdgeInsets.only(left: 12, top: 6),
                child: Text(
                  state.errorText!,
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
