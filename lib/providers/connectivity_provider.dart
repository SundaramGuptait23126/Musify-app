import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final connectivityProvider = StreamProvider<List<ConnectivityResult>>((ref) {
  return Connectivity().onConnectivityChanged;
});

final isConnectedProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider).asData?.value;
  if (connectivity == null) return true; // Default to true while loading
  
  // connectivity is a list in 6.x
  return connectivity.any((result) => result != ConnectivityResult.none);
});
