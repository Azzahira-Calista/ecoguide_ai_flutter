import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'repository_providers.dart';

/// Memanggil /health tiap halaman scan dibuka (autoDispose = diulang saat dibuka lagi).
final serverStatusProvider = FutureProvider.autoDispose<bool>((ref) {
  return ref.watch(apiServiceProvider).isHealthy();
});