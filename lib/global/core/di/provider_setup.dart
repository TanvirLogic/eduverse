import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../../features/auth/domain/repositories/auth_repository.dart';
import '../../../features/auth/domain/usecases/login_usecase.dart';
import '../../../features/auth/domain/usecases/logout_usecase.dart';
import '../../../features/auth/domain/usecases/forgot_password_usecase.dart';
import '../../../features/auth/domain/usecases/verify_reset_otp_usecase.dart';
import '../../../features/auth/domain/usecases/reset_password_usecase.dart';
import '../../../features/auth/domain/usecases/resend_email_verification_usecase.dart';
import '../../../features/auth/domain/usecases/register_usecase.dart';
import '../../../features/auth/domain/usecases/verify_email_usecase.dart';
import '../../../features/auth/domain/usecases/sign_in_with_google_usecase.dart';
import '../../../features/auth/domain/usecases/refresh_token_usecase.dart';
import '../../../features/profile/avatar/data/datasources/avatar_remote_data_source.dart';
import '../../../features/profile/avatar/data/repositories/avatar_repository_impl.dart';
import '../../../features/profile/avatar/domain/repositories/avatar_repository.dart';
import '../../../features/profile/avatar/domain/usecases/confirm_avatar_upload_usecase.dart';
import '../../../features/profile/avatar/domain/usecases/confirm_cover_upload_usecase.dart';
import '../../../features/profile/avatar/domain/usecases/get_avatar_upload_url_usecase.dart';
import '../../../features/profile/avatar/domain/usecases/get_cover_upload_url_usecase.dart';
import '../../../features/profile/avatar/presentation/providers/avatar_upload_provider.dart';
import '../../../features/profile/avatar/presentation/providers/cover_upload_provider.dart';
import '../../../features/profile/mentor/data/datasources/mentor_remote_data_source.dart';
import '../../../features/profile/mentor/data/repositories/mentor_repository_impl.dart';
import '../../../features/profile/mentor/domain/repositories/mentor_repository.dart';
import '../../../features/profile/mentor/domain/usecases/get_mentor_profile_usecase.dart';
import '../../../features/profile/mentor/domain/usecases/update_mentor_profile_usecase.dart';
import '../../../features/profile/mentor/presentation/providers/mentor_profile_provider.dart';
import '../../../features/profile/student/data/datasources/student_remote_data_source.dart';
import '../../../features/profile/student/data/repositories/student_repository_impl.dart';
import '../../../features/profile/student/domain/repositories/student_repository.dart';
import '../../../features/profile/student/domain/usecases/get_profile_usecase.dart';
import '../../../features/profile/student/domain/usecases/update_profile_usecase.dart';
import '../../../features/profile/student/presentation/providers/student_profile_provider.dart';
import '../../../features/profile/student/presentation/providers/edit_profile_provider.dart';
import '../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../features/auth/presentation/providers/email_verification_provider.dart';
import '../../../features/auth/presentation/providers/password_reset_provider.dart';
import '../../../features/hub/domain/usecases/change_password_usecase.dart';
import '../../../features/hub/presentation/providers/change_password_provider.dart';
import '../../../features/courses/upload/data/datasources/course_upload_data_source.dart';
import '../../../features/courses/browse/data/datasources/courses_remote_data_source.dart';
import '../../../features/courses/upload/data/repositories/course_upload_repository_impl.dart';
import '../../../features/courses/browse/data/repositories/courses_repository_impl.dart';
import '../../../features/courses/upload/domain/repositories/course_upload_repository.dart';
import '../../../features/courses/browse/domain/repositories/courses_repository.dart';
import '../../../features/courses/upload/domain/usecases/create_course_usecase.dart';
import '../../../features/courses/browse/domain/usecases/get_course_details_usecase.dart';
import '../../../features/courses/browse/domain/usecases/get_enrolled_course_usecase.dart';
import '../../../features/courses/upload/domain/usecases/get_upload_urls_usecase.dart';
import '../../../features/courses/browse/presentation/providers/course_detail_provider.dart';
import '../../../features/courses/upload/presentation/providers/course_upload_provider.dart';
import '../../../features/courses/browse/presentation/providers/enrolled_course_provider.dart';
import '../services/app_preferences.dart';
import '../services/auth_http_client.dart';
import '../services/token_service.dart';
import '../theme/theme_provider.dart';
import '../../../features/auth/data/services/google_sign_in_service.dart';

/// Centralized provider setup for Dependency Injection and State Management.
class ProviderSetup {
  static List<SingleChildWidget> get providers => [
    ..._externalDependencies,
    ..._dataSources,
    ..._repositories,
    ..._useCases,
    ..._uiProviders,
  ];

  // ── External Dependencies ─────────────────────────────────────────────
  //
  // Dependency chain:
  //   Provider<http.Client> (raw)   → used by AuthHttpClient wrapper
  //                                 → used by AuthRemoteDataSourceImpl
  //   AuthHttpClient wraps raw client → aliased as http.Client for all
  //                                     other data sources
  static final List<SingleChildWidget> _externalDependencies = [
    // 1. Raw HTTP client — for auth endpoints (no 401 interception)
    Provider<http.Client>(create: (_) => http.Client()),

    Provider<TokenService>(create: (_) => TokenService()),

    // 2. Auth-wrapped HTTP client (401 interceptor) — for all other data
    //    sources.  Auth endpoints are detected and bypassed internally.
    ProxyProvider2<http.Client, TokenService, AuthHttpClient>(
      update: (_, rawClient, tokenService, __) =>
          AuthHttpClient(inner: rawClient, tokenService: tokenService),
    ),

    Provider<GoogleSignInService>(create: (_) => GoogleSignInService()),
  ];

  // ── Data Sources ──────────────────────────────────────────────────────
  //
  // AuthHttpClient uses a whitelist (_noAuthPaths) to skip token injection
  // for public endpoints (login, register, etc.).  All other endpoints
  // automatically receive the Bearer token + 401 interception.
  // Because the override below is registered first, AuthRemoteDataSource
  // also benefits from the whitelist — it can safely call both public and
  // authenticated auth endpoints.
  static final List<SingleChildWidget> _dataSources = [
    // Override http.Client → AuthHttpClient for all data sources
    ProxyProvider<AuthHttpClient, http.Client>(
      update: (_, authClient, __) => authClient,
    ),

    // Auth data source — receives AuthHttpClient (whitelist skips public
    // auth endpoints, Bearer token is injected for authenticated ones
    // like change-password / logout).
    ProxyProvider<http.Client, AuthRemoteDataSource>(
      update: (_, client, __) => AuthRemoteDataSourceImpl(client: client),
    ),

    // Student data source — receives AuthHttpClient (wrapped with 401 interception)
    ProxyProvider<http.Client, StudentRemoteDataSource>(
      update: (_, client, __) => StudentRemoteDataSource(client: client),
    ),

    // Mentor data source — also receives AuthHttpClient
    ProxyProvider<http.Client, MentorRemoteDataSource>(
      update: (_, client, __) => MentorRemoteDataSource(client: client),
    ),

    // Avatar data source — also receives AuthHttpClient
    ProxyProvider<http.Client, AvatarRemoteDataSource>(
      update: (_, client, __) => AvatarRemoteDataSource(client: client),
    ),

    // Courses data source — receives AuthHttpClient
    ProxyProvider<http.Client, CoursesRemoteDataSource>(
      update: (_, client, __) => CoursesRemoteDataSource(client: client),
    ),

    // Course upload data source — receives AuthHttpClient
    ProxyProvider<http.Client, CourseUploadRemoteDataSource>(
      update: (_, client, __) =>
          CourseUploadRemoteDataSource(client: client),
    ),

    ProxyProvider<SharedPreferences, AppPreferences>(
      update: (_, prefs, __) => AppPreferences(prefs),
    ),
  ];

  static final List<SingleChildWidget> _repositories = [
    ProxyProvider<AuthRemoteDataSource, AuthRepository>(
      update: (_, remoteDataSource, __) =>
          AuthRepositoryImpl(remoteDataSource: remoteDataSource),
    ),
    ProxyProvider<StudentRemoteDataSource, StudentRepository>(
      update: (_, remoteDataSource, __) =>
          StudentRepositoryImpl(remoteDataSource: remoteDataSource),
    ),
    ProxyProvider<MentorRemoteDataSource, MentorRepository>(
      update: (_, remoteDataSource, __) =>
          MentorRepositoryImpl(remoteDataSource: remoteDataSource),
    ),
    ProxyProvider<CoursesRemoteDataSource, CoursesRepository>(
      update: (_, remoteDataSource, __) =>
          CoursesRepositoryImpl(remoteDataSource: remoteDataSource),
    ),

    ProxyProvider<CourseUploadRemoteDataSource, CourseUploadRepository>(
      update: (_, remoteDataSource, __) =>
          CourseUploadRepositoryImpl(remoteDataSource: remoteDataSource),
    ),
    ProxyProvider<AvatarRemoteDataSource, AvatarRepository>(
      update: (_, remoteDataSource, __) =>
          AvatarRepositoryImpl(remoteDataSource: remoteDataSource),
    ),
  ];

  static final List<SingleChildWidget> _useCases = [
    ProxyProvider<AuthRepository, LoginUseCase>(
      update: (_, repository, __) => LoginUseCase(repository),
    ),
    ProxyProvider<AuthRepository, RegisterUseCase>(
      update: (_, repository, __) => RegisterUseCase(repository),
    ),
    ProxyProvider<AuthRepository, VerifyEmailUseCase>(
      update: (_, repository, __) => VerifyEmailUseCase(repository),
    ),
    ProxyProvider<AuthRepository, LogoutUseCase>(
      update: (_, repository, __) => LogoutUseCase(repository),
    ),
    ProxyProvider<AuthRepository, ForgotPasswordUseCase>(
      update: (_, repository, __) => ForgotPasswordUseCase(repository),
    ),
    ProxyProvider<AuthRepository, VerifyResetOtpUseCase>(
      update: (_, repository, __) => VerifyResetOtpUseCase(repository),
    ),
    ProxyProvider<AuthRepository, ResetPasswordUseCase>(
      update: (_, repository, __) => ResetPasswordUseCase(repository),
    ),
    ProxyProvider<AuthRepository, ResendEmailVerificationUseCase>(
      update: (_, repository, __) => ResendEmailVerificationUseCase(repository),
    ),
    ProxyProvider<AuthRepository, SignInWithGoogleUseCase>(
      update: (_, repository, __) => SignInWithGoogleUseCase(repository),
    ),
    ProxyProvider<AuthRepository, RefreshTokenUseCase>(
      update: (_, repository, __) => RefreshTokenUseCase(repository),
    ),
    ProxyProvider<AuthRepository, ChangePasswordUseCase>(
      update: (_, repository, __) => ChangePasswordUseCase(repository),
    ),
    ProxyProvider<StudentRepository, GetProfileUseCase>(
      update: (_, repository, __) => GetProfileUseCase(repository),
    ),
    ProxyProvider<StudentRepository, UpdateProfileUseCase>(
      update: (_, repository, __) => UpdateProfileUseCase(repository),
    ),
    ProxyProvider<MentorRepository, GetMentorProfileUseCase>(
      update: (_, repository, __) => GetMentorProfileUseCase(repository),
    ),
    ProxyProvider<MentorRepository, UpdateMentorProfileUseCase>(
      update: (_, repository, __) => UpdateMentorProfileUseCase(repository),
    ),
    // ── Avatar upload use cases ──
    ProxyProvider<AvatarRepository, GetAvatarUploadUrlUseCase>(
      update: (_, repository, __) => GetAvatarUploadUrlUseCase(repository),
    ),
    ProxyProvider<AvatarRepository, ConfirmAvatarUploadUseCase>(
      update: (_, repository, __) => ConfirmAvatarUploadUseCase(repository),
    ),
    ProxyProvider<AvatarRepository, GetCoverUploadUrlUseCase>(
      update: (_, repository, __) => GetCoverUploadUrlUseCase(repository),
    ),
    ProxyProvider<AvatarRepository, ConfirmCoverUploadUseCase>(
      update: (_, repository, __) => ConfirmCoverUploadUseCase(repository),
    ),
    // ── Courses use cases ──
    ProxyProvider<CoursesRepository, GetCourseDetailsUseCase>(
      update: (_, repository, __) => GetCourseDetailsUseCase(repository),
    ),
    ProxyProvider<CoursesRepository, GetEnrolledCourseUseCase>(
      update: (_, repository, __) => GetEnrolledCourseUseCase(repository),
    ),

    // ── Course upload use cases ──
    ProxyProvider<CourseUploadRepository, GetUploadUrlsUseCase>(
      update: (_, repository, __) => GetUploadUrlsUseCase(repository),
    ),
    ProxyProvider<CourseUploadRepository, CreateCourseUseCase>(
      update: (_, repository, __) => CreateCourseUseCase(repository),
    ),
  ];

  static final List<SingleChildWidget> _uiProviders = [
    // ── ThemeProvider: dark mode toggle with SharedPreferences persistence ──
    ChangeNotifierProvider(create: (_) => ThemeProvider()),
    // ── AuthProvider: login, register, logout, Google sign-in, token refresh ──
    ChangeNotifierProvider(
      create: (context) => AuthProvider(
        loginUseCase: Provider.of<LoginUseCase>(context, listen: false),
        registerUseCase: Provider.of<RegisterUseCase>(context, listen: false),
        logoutUseCase: Provider.of<LogoutUseCase>(context, listen: false),
        signInWithGoogleUseCase: Provider.of<SignInWithGoogleUseCase>(
          context,
          listen: false,
        ),
        refreshTokenUseCase: Provider.of<RefreshTokenUseCase>(
          context,
          listen: false,
        ),
        googleSignInService: Provider.of<GoogleSignInService>(
          context,
          listen: false,
        ),
        tokenService: Provider.of<TokenService>(context, listen: false),
        appPreferences: Provider.of<AppPreferences>(context, listen: false),
      ),
    ),
    // ── EmailVerificationProvider: verify email, resend code, timer ──
    ChangeNotifierProvider(
      create: (context) => EmailVerificationProvider(
        verifyEmailUseCase: Provider.of<VerifyEmailUseCase>(
          context,
          listen: false,
        ),
        resendEmailVerificationUseCase:
            Provider.of<ResendEmailVerificationUseCase>(context, listen: false),
        tokenService: Provider.of<TokenService>(context, listen: false),
      ),
    ),
    // ── PasswordResetProvider: forgot password, verify OTP, reset password ──
    ChangeNotifierProvider(
      create: (context) => PasswordResetProvider(
        forgotPasswordUseCase: Provider.of<ForgotPasswordUseCase>(
          context,
          listen: false,
        ),
        verifyResetOtpUseCase: Provider.of<VerifyResetOtpUseCase>(
          context,
          listen: false,
        ),
        resetPasswordUseCase: Provider.of<ResetPasswordUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
    ChangeNotifierProvider(
      create: (context) => StudentProfileProvider(
        getProfileUseCase: Provider.of<GetProfileUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
    // ── MentorProfileProvider: fetch mentor profile data ──
    ChangeNotifierProvider(
      create: (context) => MentorProfileProvider(
        getMentorProfileUseCase: Provider.of<GetMentorProfileUseCase>(
          context,
          listen: false,
        ),
        updateMentorProfileUseCase: Provider.of<UpdateMentorProfileUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
    // ── EditProfileProvider: update name, username, bio, social links, etc. ──
    ChangeNotifierProvider(
      create: (context) => EditProfileProvider(
        updateProfileUseCase: Provider.of<UpdateProfileUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
    // ── AvatarUploadProvider: pick image, upload to S3, confirm ──
    ChangeNotifierProvider(
      create: (context) => AvatarUploadProvider(
        getAvatarUploadUrlUseCase: Provider.of<GetAvatarUploadUrlUseCase>(
          context,
          listen: false,
        ),
        confirmAvatarUploadUseCase: Provider.of<ConfirmAvatarUploadUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
    // ── ChangePasswordProvider: change current password via auth/change-password ──
    ChangeNotifierProvider(
      create: (context) => ChangePasswordProvider(
        changePasswordUseCase: Provider.of<ChangePasswordUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
    // ── CoverUploadProvider: pick cover image, upload to S3, confirm ──
    ChangeNotifierProvider(
      create: (context) => CoverUploadProvider(
        getCoverUploadUrlUseCase: Provider.of<GetCoverUploadUrlUseCase>(
          context,
          listen: false,
        ),
        confirmCoverUploadUseCase: Provider.of<ConfirmCoverUploadUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
    // ── CourseDetailProvider: fetch course details ──
    ChangeNotifierProvider(
      create: (context) => CourseDetailProvider(
        getCourseDetailsUseCase: Provider.of<GetCourseDetailsUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
    // ── EnrolledCourseProvider: fetch enrolled course data ──
    ChangeNotifierProvider(
      create: (context) => EnrolledCourseProvider(
        getEnrolledCourseUseCase: Provider.of<GetEnrolledCourseUseCase>(
          context,
          listen: false,
        ),
      ),
    ),

    // ── CourseUploadProvider: create course with asset upload ──
    ChangeNotifierProvider(
      create: (context) => CourseUploadProvider(
        getUploadUrlsUseCase: Provider.of<GetUploadUrlsUseCase>(
          context,
          listen: false,
        ),
        createCourseUseCase: Provider.of<CreateCourseUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
  ];
}
