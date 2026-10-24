import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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
