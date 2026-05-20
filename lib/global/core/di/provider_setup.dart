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
import '../services/app_preferences.dart';
import '../services/token_service.dart';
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

  static final List<SingleChildWidget> _externalDependencies = [
    Provider<http.Client>(create: (_) => http.Client()),
    Provider<TokenService>(create: (_) => TokenService()),
    Provider<GoogleSignInService>(create: (_) => GoogleSignInService()),
  ];

  static final List<SingleChildWidget> _dataSources = [
    ProxyProvider<http.Client, AuthRemoteDataSource>(
      update: (_, client, __) => AuthRemoteDataSourceImpl(client: client),
    ),
    ProxyProvider2<http.Client, TokenService, StudentRemoteDataSource>(
      update: (_, client, tokenService, __) =>
          StudentRemoteDataSource(client: client, tokenService: tokenService),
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
    ProxyProvider<StudentRepository, GetProfileUseCase>(
      update: (_, repository, __) => GetProfileUseCase(repository),
    ),
    ProxyProvider<StudentRepository, UpdateProfileUseCase>(
      update: (_, repository, __) => UpdateProfileUseCase(repository),
    ),
  ];

  static final List<SingleChildWidget> _uiProviders = [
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
    // ── EditProfileProvider: update name, username, bio, social links, etc. ──
    ChangeNotifierProvider(
      create: (context) => EditProfileProvider(
        updateProfileUseCase: Provider.of<UpdateProfileUseCase>(
          context,
          listen: false,
        ),
      ),
    ),
  ];
}
