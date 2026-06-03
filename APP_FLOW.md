# Eduverse — App Flow & UI Overview

Generated: June 4, 2026

## Purpose

This document describes the main user flows, UI screens, and the primary files that implement them. Use it as a quick map when navigating the codebase or planning refactors.

---

## App entry & routing

- App entry: [lib/main.dart](lib/main.dart#L1) — sets up providers, theme, and calls `provider_setup`.
- DI and registration: [lib/global/core/di/provider_setup.dart](lib/global/core/di/provider_setup.dart#L1)
- Routes: [lib/global/core/routes/app_routes.dart](lib/global/core/routes/app_routes.dart#L1) — central route names and navigation wiring.

Main shell:
- `MainNavShell` — [lib/features/home/presentation/pages/main_nav_shell.dart](lib/features/home/presentation/pages/main_nav_shell.dart#L1) (bottom nav + top-level routing)

---

## Auth flow

1. Launch → Splash
   - [lib/features/splash/presentation/screens/splash_page.dart](lib/features/splash/presentation/screens/splash_page.dart#L1)
2. Auth screens: Login / Register / Password Reset
   - Login: [lib/features/auth/presentation/pages/login_page.dart](lib/features/auth/presentation/pages/login_page.dart#L1)
   - Register: [lib/features/auth/presentation/pages/register_page.dart](lib/features/auth/presentation/pages/register_page.dart#L1)
   - Forgot / Reset: [lib/features/auth/presentation/pages/forgot_password_page.dart](lib/features/auth/presentation/pages/forgot_password_page.dart#L1)
3. Auth providers & services
   - Provider: [lib/features/auth/presentation/providers/auth_provider.dart](lib/features/auth/presentation/providers/auth_provider.dart#L1)
   - Remote data source: [lib/features/auth/data/datasources/auth_remote_data_source.dart](lib/features/auth/data/datasources/auth_remote_data_source.dart#L1)
   - Repository: [lib/features/auth/data/repositories/auth_repository_impl.dart](lib/features/auth/data/repositories/auth_repository_impl.dart#L1)

---

## Main navigation tabs (examples)

- Home / Feed
  - Social page: [lib/features/social/presentation/pages/social_page.dart](lib/features/social/presentation/pages/social_page.dart#L1)
- Courses
  - Courses list: [lib/features/courses/presentation/pages/courses_page.dart](lib/features/courses/presentation/pages/courses_page.dart#L1)
  - Course details: [lib/features/courses/presentation/pages/course_details_page.dart](lib/features/courses/presentation/pages/course_details_page.dart#L1)
  - Enrolled course: [lib/features/courses/presentation/pages/enrolled_course_page.dart](lib/features/courses/presentation/pages/enrolled_course_page.dart#L1)
- Hub (mentor tools)
  - Hub page: [lib/features/hub/presentation/pages/hub_page.dart](lib/features/hub/presentation/pages/hub_page.dart#L1)
  - Mentor dashboard: [lib/features/hub/presentation/pages/mentor_dashboard_page.dart](lib/features/hub/presentation/pages/mentor_dashboard_page.dart#L1)
- Profile
  - Student profile: [lib/features/profile/student/presentation/pages/student_profile_page.dart](lib/features/profile/student/presentation/pages/student_profile_page.dart#L1)
  - Profile editing: [lib/features/profile/edit/presentation/profile_editing_page.dart](lib/features/profile/edit/presentation/profile_editing_page.dart#L1)

---

## Courses flow (detailed)

1. Courses list
   - Screen: [lib/features/courses/presentation/pages/courses_page.dart](lib/features/courses/presentation/pages/courses_page.dart#L1)
   - Data: repository [lib/features/courses/data/repositories/courses_repository_impl.dart](lib/features/courses/data/repositories/courses_repository_impl.dart#L1)
2. Course details
   - Screen: [lib/features/courses/presentation/pages/course_details_page.dart](lib/features/courses/presentation/pages/course_details_page.dart#L1)
   - Provider: [lib/features/courses/presentation/providers/course_detail_provider.dart](lib/features/courses/presentation/providers/course_detail_provider.dart#L1)
   - Widgets: `CourseExpandableContainer`, `LessonRowTile`, `InstructorProfileCard`
     - [lib/features/courses/presentation/widgets/course_expandable_container.dart](lib/features/courses/presentation/widgets/course_expandable_container.dart#L1)
     - [lib/features/courses/presentation/widgets/lesson_row_tile.dart](lib/features/courses/presentation/widgets/lesson_row_tile.dart#L1)
     - [lib/features/courses/presentation/widgets/instructor_profile_card.dart](lib/features/courses/presentation/widgets/instructor_profile_card.dart#L1)
3. Enroll / Payment
   - Enroll screen: integrated in details or via [lib/features/courses/presentation/pages/payment_success_page.dart](lib/features/courses/presentation/pages/payment_success_page.dart#L1)

---

## Profile & Avatar flow

- View profile: [lib/features/profile/student/presentation/pages/student_profile_page.dart](lib/features/profile/student/presentation/pages/student_profile_page.dart#L1)
- Edit profile: [lib/features/profile/edit/presentation/profile_editing_page.dart](lib/features/profile/edit/presentation/profile_editing_page.dart#L1)
- Avatar upload pipeline:
  - Get upload URL: `avatar` usecase — [lib/features/profile/avatar/domain/usecases/get_avatar_upload_url_usecase.dart](lib/features/profile/avatar/domain/usecases/get_avatar_upload_url_usecase.dart#L1)
  - Confirm upload: [lib/features/profile/avatar/domain/usecases/confirm_avatar_upload_usecase.dart](lib/features/profile/avatar/domain/usecases/confirm_avatar_upload_usecase.dart#L1)
  - UI: [lib/features/profile/avatar/presentation/widgets/avatar_options_bottom_sheet.dart](lib/features/profile/avatar/presentation/widgets/avatar_options_bottom_sheet.dart#L1)

---

## Hub / Mentor features

- Hub landing: [lib/features/hub/presentation/pages/hub_page.dart](lib/features/hub/presentation/pages/hub_page.dart#L1)
- Ads manager & creation: [lib/features/hub/presentation/pages/ads_manager_page.dart](lib/features/hub/presentation/pages/ads_manager_page.dart#L1), [lib/features/hub/presentation/pages/ads_create_page.dart](lib/features/hub/presentation/pages/ads_create_page.dart#L1)
- Payments & revenue: [lib/features/hub/presentation/pages/payments_and_revenue_page.dart](lib/features/hub/presentation/pages/payments_and_revenue_page.dart#L1)

---

## Notifications & Settings

- Notifications: [lib/features/notifications/presentation/pages/notifications_page.dart](lib/features/notifications/presentation/pages/notifications_page.dart#L1)
- Password & security: [lib/features/hub/presentation/pages/password_and_security_page.dart](lib/features/hub/presentation/pages/password_and_security_page.dart#L1)

---

## Core services & utilities

- HTTP client and auth handling: [lib/global/core/services/auth_http_client.dart](lib/global/core/services/auth_http_client.dart#L1)
- Token and secure storage: [lib/global/core/services/token_service.dart](lib/global/core/services/token_service.dart#L1), [lib/global/core/services/secure_storage.dart](lib/global/core/services/secure_storage.dart#L1)
- Logger and notifications: [lib/global/core/services/logger_service.dart](lib/global/core/services/logger_service.dart#L1), [lib/global/core/services/notification_service.dart](lib/global/core/services/notification_service.dart#L1)
- Theme & design tokens: [lib/global/core/theme/app_theme.dart](lib/global/core/theme/app_theme.dart#L1), [lib/global/core/theme/theme_provider.dart](lib/global/core/theme/theme_provider.dart#L1)

---

## Notes & suggestions for the flow

- Convert screens that currently render static/mock content to read from providers/usecases so the flows are deterministic and testable.
- Add explicit loading/error states for each screen that depends on remote data (Auth, Courses, Profile, Hub).
- Centralize navigation route names in `app_routes.dart` and avoid constructing routes inline.
- For scalability, implement pagination/lazy loading in `Courses` and `Notifications` lists.

---

If you want, I can: add a Mermaid diagram of the main flow to this file, or convert each flow into a checklist of refactor tasks. Which do you prefer next? 
