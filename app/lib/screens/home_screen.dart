import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/forms_provider.dart';
import '../widgets/dynamic_form.dart';
import '../widgets/form_skeleton.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final formIds = ref.watch(formIdsProvider);

    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text(
          'Dynamic Form',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5),
        ),
        centerTitle: true,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(
              Icons.dynamic_form_rounded,
              color: colorScheme.onPrimary.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Form selector card ─────────────────────────────────────
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: formIds.when(
                      loading: () => const _SelectorSkeleton(),
                      error:
                          (e, _) => _ErrorView(
                            message: e.toString(),
                            onRetry: () => ref.invalidate(formIdsProvider),
                          ),
                      data: (ids) => _FormSelector(formIds: ids),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Form render area (animated transition) ─────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder:
                      (child, animation) => FadeTransition(
                        opacity: animation,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.04),
                            end: Offset.zero,
                          ).animate(animation),
                          child: child,
                        ),
                      ),
                  child: _FormArea(key: const ValueKey('form-area')),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Form selector ──────────────────────────────────────────────────────────────

class _FormSelector extends ConsumerWidget {
  final List<String> formIds;

  const _FormSelector({required this.formIds});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedId = ref.watch(selectedFormIdProvider);
    final isLoading = ref.watch(loadedFormProvider).isLoading;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.list_alt_rounded, size: 20, color: colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'Choose a form to preview',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: selectedId,
                decoration: const InputDecoration(
                  labelText: 'Form name',
                  prefixIcon: Icon(Icons.description_rounded),
                ),
                items:
                    formIds
                        .map(
                          (id) => DropdownMenuItem(
                            value: id,
                            child: Text(id, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                onChanged: (value) {
                  ref.read(selectedFormIdProvider.notifier).state = value;
                },
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              height: 56,
              child: FilledButton(
                onPressed:
                    (selectedId == null || isLoading)
                        ? null
                        : () {
                          ref.read(formValuesProvider.notifier).reset();
                          ref
                              .read(loadedFormProvider.notifier)
                              .load(selectedId);
                        },
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                ),
                child:
                    isLoading
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                        : const Text(
                          'Get',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ── Form render area ───────────────────────────────────────────────────────────

class _FormArea extends ConsumerWidget {
  const _FormArea({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formAsync = ref.watch(loadedFormProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: formAsync.when(
        loading: () => const FormSkeleton(key: ValueKey('skeleton')),
        error:
            (e, _) =>
                _ErrorView(key: const ValueKey('error'), message: e.toString()),
        data: (form) {
          if (form == null)
            return const SizedBox.shrink(key: ValueKey('empty'));

          return Card(
            key: ValueKey(form.id),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: DynamicForm(key: ValueKey(form.id), form: form),
            ),
          );
        },
      ),
    );
  }
}

// ── Skeleton while form ID list is loading ─────────────────────────────────────

class _SelectorSkeleton extends StatefulWidget {
  const _SelectorSkeleton();

  @override
  State<_SelectorSkeleton> createState() => _SelectorSkeletonState();
}

class _SelectorSkeletonState extends State<_SelectorSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    )..repeat(reverse: true);
    _opacity = Tween<double>(
      begin: 0.35,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _box(height: 16, width: 160),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _box(height: 56)),
              const SizedBox(width: 12),
              _box(height: 56, width: 72),
            ],
          ),
        ],
      ),
    );
  }

  Widget _box({required double height, double? width}) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(10),
      ),
    );
  }
}

// ── Shared error view ──────────────────────────────────────────────────────────

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const _ErrorView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.wifi_off_rounded, size: 48, color: colorScheme.error),
          const SizedBox(height: 12),
          Text(
            'Could not connect to the backend',
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(color: colorScheme.error),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ],
      ),
    );
  }
}
