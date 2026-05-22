import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:edtech/features/profile/student/domain/entities/user_profile_entity.dart';
import 'package:edtech/features/profile/student/domain/repositories/student_repository.dart';
import 'package:edtech/features/profile/student/domain/usecases/get_profile_usecase.dart';
import 'package:edtech/features/profile/student/domain/usecases/update_profile_usecase.dart';
import 'package:edtech/features/profile/student/presentation/pages/profile_page.dart';
import 'package:edtech/features/profile/student/presentation/providers/student_profile_provider.dart';
import 'package:edtech/features/profile/avatar/presentation/providers/avatar_upload_provider.dart';
import 'package:edtech/features/profile/avatar/domain/repositories/avatar_repository.dart';
import 'package:edtech/features/profile/avatar/domain/usecases/get_avatar_upload_url_usecase.dart';
import 'package:edtech/features/profile/avatar/domain/usecases/confirm_avatar_upload_usecase.dart';
import 'package:edtech/global/core/error/failures.dart';
import 'package:edtech/global/core/usecase/usecase.dart';

// ── Test data ──

/// Profile entity with an empty [avatarUrl] so tests avoid
/// [NetworkImageLoadException] from real HTTP requests.
const _testProfile = UserProfileEntity(
  id: 1,
  name: 'Arif Hossain',
  username: 'arif_hossain',
  email: 'arif@example.com',
  role: 'STUDENT',
  bio: 'A passionate UI/UX Designer.',
  avatarUrl: '',
  socialLinks: [
    SocialLink(platform: 'github', url: 'https://github.com/arif'),
    SocialLink(platform: 'linkedin', url: 'https://linkedin.com/in/arif'),
  ],
  socialPlatforms: ['github', 'linkedin', 'twitter'],
  videos: [],
  courses: [],
);

// ── Controlled use case (never auto-completes) ──

/// A [GetProfileUseCase] that returns a [Future] that never completes
/// until a test explicitly calls [completeWithSuccess] or
/// [completeWithFailure].  This gives tests full control over the
/// provider's state without worrying about async transitions.
class _ControlledGetProfileUseCase implements GetProfileUseCase {
  @override
  final StudentRepository repository;
  _ControlledGetProfileUseCase(this.repository);

  final Completer<Either<Failure, UserProfileEntity>> _completer =
      Completer<Either<Failure, UserProfileEntity>>();

  /// Makes the use case return a successful result.
  void completeWithSuccess(UserProfileEntity profile) {
    if (!_completer.isCompleted) {
      _completer.complete(Right(profile));
    }
  }

  /// Makes the use case return a failure.
  void completeWithFailure(String message) {
    if (!_completer.isCompleted) {
      _completer.complete(Left(ServerFailure(message)));
    }
  }

  @override
  Future<Either<Failure, UserProfileEntity>> call(NoParams params) {
    return _completer.future;
  }
}

// ── Stub repository ──

class _StubRepository implements StudentRepository {
  @override
  Future<Either<Failure, UserProfileEntity>> getProfile() async {
    return Right(_testProfile);
  }

  @override
  Future<Either<Failure, UserProfileEntity>> updateProfile(
    UpdateProfileParams params,
  ) async {
    return Right(_testProfile);
  }
}

// ── Stub use cases for AvatarUploadProvider ──

class _StubGetAvatarUploadUrlUseCase implements GetAvatarUploadUrlUseCase {
  @override
  final AvatarRepository repository;

  _StubGetAvatarUploadUrlUseCase()
      : repository = _StubAvatarRepository();

  @override
  Future<Either<Failure, Map<String, dynamic>>> call(
    GetAvatarUploadUrlParams params,
  ) async {
    return Right({'uploadUrl': '', 'fileUrl': ''});
  }
}

class _StubConfirmAvatarUploadUseCase implements ConfirmAvatarUploadUseCase {
  @override
  final AvatarRepository repository;

  _StubConfirmAvatarUploadUseCase()
      : repository = _StubAvatarRepository();

  @override
  Future<Either<Failure, void>> call(ConfirmAvatarUploadParams params) async {
    return Right(null);
  }
}

class _StubAvatarRepository implements AvatarRepository {
  @override
  Future<Either<Failure, Map<String, dynamic>>> getUploadUrl({
    required String filename,
    required String contentType,
  }) async {
    return Right({'uploadUrl': '', 'fileUrl': ''});
  }

  @override
  Future<Either<Failure, void>> confirmUpload({required String fileUrl}) async {
    return Right(null);
  }

  @override
  Future<Either<Failure, Map<String, dynamic>>> getCoverUploadUrl({
    required String filename,
    required String contentType,
  }) async {
    return Right({'uploadUrl': '', 'fileUrl': ''});
  }

  @override
  Future<Either<Failure, void>> confirmCoverUpload({
    required String fileUrl,
  }) async {
    return Right(null);
  }
}

// ── Tests ──

void main() {
  group('StudentProfilePage', () {
    /// Pumps [StudentProfilePage] backed by a [_ControlledGetProfileUseCase].
    /// Also provides a stub [AvatarUploadProvider] so the page renders.
    Future<
      ({StudentProfileProvider provider, _ControlledGetProfileUseCase useCase})
    >
    pumpPage(WidgetTester tester) async {
      final useCase = _ControlledGetProfileUseCase(_StubRepository());
      final provider = StudentProfileProvider(getProfileUseCase: useCase);
      final avatarProvider = AvatarUploadProvider(
        getAvatarUploadUrlUseCase: _StubGetAvatarUploadUrlUseCase(),
        confirmAvatarUploadUseCase: _StubConfirmAvatarUploadUseCase(),
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<StudentProfileProvider>.value(
              value: provider,
            ),
            ChangeNotifierProvider<AvatarUploadProvider>.value(
              value: avatarProvider,
            ),
          ],
          child: const MaterialApp(home: StudentProfilePage()),
        ),
      );

      return (provider: provider, useCase: useCase);
    }

    testWidgets('shows loading spinner when provider is loading', (
      WidgetTester tester,
    ) async {
      final record = await pumpPage(tester);
      final provider = record.provider;

      provider.setLoading();
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows error state with retry button', (
      WidgetTester tester,
    ) async {
      final record = await pumpPage(tester);
      final provider = record.provider;

      provider.setError('Network error');
      await tester.pump();

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.text('Network error'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('retry button triggers fetchProfile', (
      WidgetTester tester,
    ) async {
      final record = await pumpPage(tester);
      final provider = record.provider;

      provider.setError('Network error');
      await tester.pump();

      await tester.tap(find.text('Retry'));
      await tester.pump();

      // fetchProfile called, sets isLoading, controlled use case keeps it
      // waiting so spinner stays.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('renders profile content when data is available', (
      WidgetTester tester,
    ) async {
      final record = await pumpPage(tester);
      final provider = record.provider;

      provider.setProfile(_testProfile);
      await tester.pump();

      expect(find.text('@arif_hossain'), findsOneWidget);
      expect(find.text('A passionate UI/UX Designer.'), findsWidgets);
    });

    testWidgets('renders section headers', (WidgetTester tester) async {
      final record = await pumpPage(tester);
      final provider = record.provider;

      provider.setProfile(_testProfile);
      await tester.pump();

      expect(find.text('Skill Badges'), findsOneWidget);
      expect(find.text('Social Links'), findsOneWidget);

      // "Completed Courses" is below the fold — scroll down to it.
      await tester.scrollUntilVisible(
        find.text('Completed Courses'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Completed Courses'), findsOneWidget);
    });

    testWidgets('fetchProfile is called on initialisation', (
      WidgetTester tester,
    ) async {
      final record = await pumpPage(tester);
      final useCase = record.useCase;

      useCase.completeWithSuccess(_testProfile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.text('Arif Hossain'), findsWidgets);
    });

    testWidgets('shows error when fetchProfile fails', (
      WidgetTester tester,
    ) async {
      final record = await pumpPage(tester);
      final useCase = record.useCase;

      useCase.completeWithFailure('Server error');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.text('Server error'), findsOneWidget);
    });
  });
}
