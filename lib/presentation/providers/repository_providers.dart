import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/datasources/shared_prefs_service.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/run_repository_impl.dart';
import '../../data/repositories/profile_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/run_repository.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/services/run_evaluation_service.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in ProviderScope');
});

final sharedPrefsServiceProvider = Provider<SharedPrefsService>((ref) {
  return SharedPrefsService(ref.watch(sharedPreferencesProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(sharedPrefsServiceProvider));
});

final runRepositoryProvider = Provider<RunRepository>((ref) {
  return RunRepositoryImpl(ref.watch(sharedPrefsServiceProvider));
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepositoryImpl(ref.watch(sharedPrefsServiceProvider));
});

final runEvaluationServiceProvider = Provider<RunEvaluationService>((ref) {
  return RunEvaluationService(ref.watch(profileRepositoryProvider));
});
