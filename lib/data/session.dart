import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True while a club admin is signed in. The sign-in result sets it and
/// logging out clears it. The router reads it to guard the `/admin` routes.
final isAdminProvider = NotifierProvider<IsAdmin, bool>(IsAdmin.new);

class IsAdmin extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool value) => state = value;
}

final feedbackPromptedProvider =
    NotifierProvider<FeedbackPromptedEvents, Set<String>>(
      FeedbackPromptedEvents.new,
    );

class FeedbackPromptedEvents extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};

  bool markPrompted(String eventId) {
    if (state.contains(eventId)) return false;
    state = {...state, eventId};
    return true;
  }
}
