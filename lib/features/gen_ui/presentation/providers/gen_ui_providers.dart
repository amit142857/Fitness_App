import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/mock_gen_ui_service.dart';
import '../../domain/models/gen_ui_layout_response.dart';
import '../../domain/repositories/gen_ui_repository.dart';

/// Dependency injection point for the GenUI backend.
///
/// Swap [MockGenUiService] with a configured `RemoteGenUiService` when ready
/// to connect Gemini, Firebase AI Logic, or OpenAI.
final genUiRepositoryProvider = Provider<GenUiRepository>((ref) {
  return MockGenUiService();
});

/// Adaptive theme mode controller supporting system, light, and dark modes.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void toggle(Brightness currentBrightness) {
    state = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

/// Immutable state for the GenUI dashboard screen.
class GenUiDashboardState {
  const GenUiDashboardState({
    this.activeLayout,
    this.recentPlans = const [],
    this.isLoading = false,
    this.errorMessage,
    this.lastPrompt,
  });

  final GenUiLayoutResponse? activeLayout;
  final List<GenUiLayoutResponse> recentPlans;
  final bool isLoading;
  final String? errorMessage;
  final String? lastPrompt;

  GenUiDashboardState copyWith({
    GenUiLayoutResponse? activeLayout,
    bool clearActiveLayout = false,
    List<GenUiLayoutResponse>? recentPlans,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    String? lastPrompt,
  }) {
    return GenUiDashboardState(
      activeLayout:
          clearActiveLayout ? null : (activeLayout ?? this.activeLayout),
      recentPlans: recentPlans ?? this.recentPlans,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastPrompt: lastPrompt ?? this.lastPrompt,
    );
  }
}

/// Manages prompt submission, dynamic layout generation, and in-memory history.
class GenUiDashboardNotifier extends Notifier<GenUiDashboardState> {
  @override
  GenUiDashboardState build() => const GenUiDashboardState();

  Future<void> submitPrompt(String rawPrompt) async {
    final prompt = rawPrompt.trim();
    if (prompt.isEmpty || state.isLoading) return;

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      lastPrompt: prompt,
    );

    try {
      final repo = ref.read(genUiRepositoryProvider);
      final layout = await repo.generateLayout(prompt);

      final updatedHistory = [
        layout,
        ...state.recentPlans.where((p) => p.id != layout.id),
      ].take(12).toList(growable: false);

      state = state.copyWith(
        activeLayout: layout,
        recentPlans: updatedHistory,
        isLoading: false,
        clearError: true,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: error.toString(),
      );
    }
  }

  void togglePin(String planId) {
    final updatedPlans = state.recentPlans.map((plan) {
      if (plan.id == planId) {
        return plan.copyWith(isPinned: !plan.isPinned);
      }
      return plan;
    }).toList(growable: false);

    // Keep pinned plans sorted first.
    updatedPlans.sort((a, b) {
      if (a.isPinned != b.isPinned) {
        return a.isPinned ? -1 : 1;
      }
      return b.createdAt.compareTo(a.createdAt);
    });

    final updatedActive = state.activeLayout?.id == planId
        ? state.activeLayout!.copyWith(isPinned: !state.activeLayout!.isPinned)
        : state.activeLayout;

    state = state.copyWith(
      activeLayout: updatedActive,
      recentPlans: updatedPlans,
    );
  }

  void selectPlan(GenUiLayoutResponse plan) {
    state = state.copyWith(
      activeLayout: plan,
      clearError: true,
      isLoading: false,
    );
  }

  void clearActive() {
    state = state.copyWith(clearActiveLayout: true, clearError: true);
  }
}

final genUiDashboardProvider =
    NotifierProvider<GenUiDashboardNotifier, GenUiDashboardState>(
  GenUiDashboardNotifier.new,
);
