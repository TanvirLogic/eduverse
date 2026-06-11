import 'package:edtech/features/auth/presentation/pages/password_success_page.dart';
import 'package:edtech/features/auth/presentation/pages/reset_verification_page.dart';
import 'package:edtech/features/auth/presentation/pages/set_new_password_page.dart';
import 'package:edtech/features/auth/presentation/pages/verification_page.dart';
import 'package:edtech/features/courses/browse/presentation/pages/course_details_page.dart';
import 'package:edtech/features/courses/browse/presentation/pages/enrolled_course_page.dart';
import 'package:edtech/features/courses/browse/presentation/pages/payment_success_page.dart';
import 'package:edtech/features/courses/upload/presentation/pages/upload_course_page.dart';
import 'package:edtech/features/courses/manage/presentation/pages/upload_video_page.dart';
import 'package:edtech/features/home/presentation/pages/main_nav_shell.dart';
import 'package:edtech/features/courses/manage/presentation/pages/manage_module_page.dart';
import 'package:edtech/features/hub/presentation/pages/password_and_security_page.dart';
import 'package:edtech/features/notifications/presentation/pages/notifications_page.dart';
import 'package:edtech/features/hub/presentation/pages/payments_and_revenue_page.dart';
import 'package:edtech/features/hub/presentation/pages/ads_create_page.dart';
import 'package:edtech/features/hub/presentation/pages/ads_manager_page.dart';
import 'package:edtech/features/hub/presentation/pages/mentor_dashboard_page.dart';
import 'package:edtech/features/profile/avatar/presentation/pages/full_screen_image_viewer.dart';
import 'package:edtech/features/profile/edit/presentation/profile_editing_page.dart';
import 'package:edtech/features/profile/mentor/presentation/pages/mentor_profile_page.dart';
import 'package:edtech/features/profile/student/presentation/pages/student_profile_page.dart';
import 'package:edtech/features/splash/presentation/screens/splash_page.dart';
import 'package:flutter/material.dart';
import '../../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../../features/auth/presentation/pages/login_page.dart';
import '../../../features/auth/presentation/pages/register_page.dart';

/// All named route constants + onGenerateRoute. Pages use AppRoutes.x, never raw strings.
class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String forgotPassword = '/forgot-password';
  static const String verification = '/verification';
  static const String resetVerification = '/reset-verification';
  static const String passwordSuccess = '/password-success';
  static const String resetPassword = '/reset-password';
  static const String profilePage = '/profile';
  static const String mentorProfilePage = '/mentor-profile';
  static const String editProfilePage = '/edit-profile';
  static const String passwordAndSecurity = '/password-and-security';
  static const String paymentsAndRevenue = '/payments-and-revenue';
  static const String mentorDashboard = '/mentor-dashboard';
  static const String fullScreenImage = '/full-screen-image';
  static const String uploadVideoPage = '/upload-video-page';
  static const String uploadCoursePage ='/upload-course-page';
  static const String courseDetails = '/course-details';
  static const String enrolledCourse = '/enrolled-course';
  static const String paymentSuccess = '/payment-success';
  static const String notifications = '/notifications';
  static const String manageModule = '/manage-module';
  static const String adsManager = '/ads-manager';
  static const String adsCreate = '/ads-create';

  /// Navigates to the correct profile page based on [role] ("STUDENT" or "MENTOR").
  /// Call from any page that needs to show the user's own profile.
  static Future<void> navigateToProfile(BuildContext context, String role) {
    final route = role == 'MENTOR' ? mentorProfilePage : profilePage;
    return Navigator.pushNamed(context, route);
  }

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashPage());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      case forgotPassword:
        return MaterialPageRoute(builder: (_) => const ForgotPasswordPage());
      case verification:
        final args = settings.arguments as Map?;
        final email = (args?['email'] as String?) ?? '';
        return MaterialPageRoute(
          builder: (_) => VerificationPage(email: email),
        );
      case resetVerification:
        return MaterialPageRoute(builder: (_) => const ResetVerificationPage());
      case resetPassword:
        return MaterialPageRoute(builder: (_) => const SetNewPasswordPage());
      case home:
        return MaterialPageRoute(builder: (_) => const MainNavShell());
      case passwordSuccess:
        return MaterialPageRoute(builder: (_) => const PasswordSuccessPage());
      case profilePage:
        return MaterialPageRoute(builder: (_) => const StudentProfilePage());
      case mentorProfilePage:
        return MaterialPageRoute(builder: (_) => const MentorProfilePage());
      case editProfilePage:
        return MaterialPageRoute(builder: (_) => const EditProfilePage());
      case uploadVideoPage:
        return MaterialPageRoute(builder: (_)=> const UploadVideoPage());
      case uploadCoursePage:
        return MaterialPageRoute(builder: (_)=> const UploadCoursePage());
      case courseDetails:
        return MaterialPageRoute(builder: (_) => const CourseDetailsPage());
      case enrolledCourse:
        return MaterialPageRoute(builder: (_) => const EnrolledCoursePage());
      case paymentSuccess:
        return MaterialPageRoute(builder: (_) => const PaymentSuccessPage());
      case passwordAndSecurity:
        return MaterialPageRoute(builder: (_) => const PasswordAndSecurityPage());
      case paymentsAndRevenue:
        return MaterialPageRoute(builder: (_) => const PaymentsAndRevenuePage());
      case mentorDashboard:
        return MaterialPageRoute(builder: (_) => const MentorDashboardPage());
      case notifications:
        return MaterialPageRoute(builder: (_) => const NotificationsPage());
      case manageModule:
        return MaterialPageRoute(builder: (_) => const ManageModulePage());
      case adsManager:
        return MaterialPageRoute(builder: (_) => const AdsManagerPage());
      case adsCreate:
        return MaterialPageRoute(builder: (_) => const AdsCreatePage());
      case fullScreenImage:
        final args = settings.arguments as Map<String, dynamic>;
        final imageUrl = args['imageUrl'] as String;
        final heroTag = args['heroTag'] as String?;
        return MaterialPageRoute(
          builder: (_) =>
              FullScreenImageViewer(imageUrl: imageUrl, heroTag: heroTag),
        );

      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('No route defined for ${settings.name}')),
          ),
        );
    }
  }
}
