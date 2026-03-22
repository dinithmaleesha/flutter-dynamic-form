import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/form_definition.dart';
import '../services/api_service.dart';

// ── Service singleton ─────────────────────────────────────────────────────────

final apiServiceProvider = Provider<ApiService>((ref) => ApiService());

// ── Form ID list (fetched once on startup) ────────────────────────────────────

final formIdsProvider = FutureProvider<List<String>>((ref) {
  return ref.watch(apiServiceProvider).getFormIds();
});

// ── Currently selected form ID in the dropdown ───────────────────────────────

final selectedFormIdProvider = StateProvider<String?>((ref) => null);

// ── Loaded form definition (null until the user taps "Get") ──────────────────

final loadedFormProvider =
    StateNotifierProvider<LoadedFormNotifier, AsyncValue<FormDefinition?>>(
  (ref) => LoadedFormNotifier(ref.watch(apiServiceProvider)),
);

class LoadedFormNotifier
    extends StateNotifier<AsyncValue<FormDefinition?>> {
  final ApiService _api;

  LoadedFormNotifier(this._api) : super(const AsyncValue.data(null));

  Future<void> load(String id) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _api.getFormById(id));
  }

  void reset() => state = const AsyncValue.data(null);
}

// ── Per-field value storage ───────────────────────────────────────────────────

final formValuesProvider =
    StateNotifierProvider<FormValuesNotifier, Map<String, dynamic>>(
  (ref) => FormValuesNotifier(),
);

class FormValuesNotifier extends StateNotifier<Map<String, dynamic>> {
  FormValuesNotifier() : super({});

  void setValue(String fieldId, dynamic value) {
    state = {...state, fieldId: value};
  }

  void reset() => state = {};
}
