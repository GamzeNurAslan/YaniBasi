import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum SessionStatus { loading, signedOut, signedIn }

final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  return ref.watch(supabaseClientProvider).auth.onAuthStateChange;
});

final currentUserIdProvider = Provider<String?>((ref) {
  final session = ref.watch(authStateProvider).value?.session;

  return session?.user.id ??
      ref.watch(supabaseClientProvider).auth.currentUser?.id;
});

final sessionStatusProvider = Provider<SessionStatus>((ref) {
  final auth = ref.watch(authStateProvider);

  if (auth.isLoading && !auth.hasValue) {
    return SessionStatus.loading;
  }

  return ref.watch(currentUserIdProvider) == null
      ? SessionStatus.signedOut
      : SessionStatus.signedIn;
});
