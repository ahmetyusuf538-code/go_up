import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../onboarding/domain/models/user_profile.dart';
import '../../../onboarding/domain/repositories/user_profile_repository.dart';
import '../../../onboarding/data/repositories/user_profile_repository_impl.dart';

final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  try {
    final repo = ref.watch(userProfileRepoProvider);
    return await repo.getUserProfile();
  } catch (_) {
    return null;
  }
});

final userProfileRepoProvider = Provider<UserProfileRepository>((ref) {
  return UserProfileRepositoryImpl();
});
