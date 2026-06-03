# Eduverse — Full Project Review

Generated: June 4, 2026

## Summary

- Workspace root: /home/liza/Desktop/Flutter/eduverse
- Dart files scanned (lib): 139
- Assets scanned: 57
- Platform folders: `android/` (23 items), `ios/` (40 items), `web/` (7 items)

This document summarizes the repository layout, key findings, and recommended actions to make the project scalable, maintainable, and production-ready.

---

## Top-level important files & folders

- [lib/main.dart](lib/main.dart#L1) — app entry
- [pubspec.yaml](pubspec.yaml#L1) — dependencies & metadata
- [android/](android) — Android platform sources and manifests
- [ios/](ios) — iOS platform sources and assets
- [web/](web) — web assets and index.html
- [assets/](assets) — images and prompt files
- [README.md](README.md#L1)

---

## Selected `lib/` files (scanned list)
The list below was generated from a repository scan and includes feature and core files to help prioritize work.

- lib/main.dart
- lib/features/courses/data/datasources/courses_remote_data_source.dart
- lib/features/courses/data/models/course_model.dart
- lib/features/home/presentation/widgets/post_options_overlay.dart
- lib/features/courses/data/repositories/courses_repository_impl.dart
- lib/features/home/presentation/pages/main_nav_shell.dart
- lib/features/notifications/presentation/pages/notifications_page.dart
- lib/features/social/presentation/pages/social_page.dart
- lib/features/splash/presentation/screens/splash_page.dart
- lib/features/hub/domain/usecases/change_password_usecase.dart
- lib/features/courses/domain/repositories/courses_repository.dart
- lib/features/hub/presentation/widgets/mentor_greeting_section.dart
- lib/features/hub/presentation/widgets/mentor_balance_banner.dart
- lib/features/hub/presentation/widgets/mentor_metrics_grid.dart
- lib/features/hub/presentation/widgets/mentor_course_accordion.dart
- lib/features/profile/student/data/datasources/student_remote_data_source.dart
- lib/features/courses/domain/usecases/get_enrolled_course_usecase.dart
- lib/features/courses/domain/usecases/get_course_details_usecase.dart
- lib/features/courses/presentation/widgets/lesson_row_tile.dart
- lib/features/courses/presentation/widgets/instructor_profile_card.dart
- lib/features/courses/presentation/widgets/course_expandable_container.dart
- lib/features/courses/presentation/widgets/course_stats_row.dart
- lib/features/courses/presentation/widgets/upload_zone.dart
- lib/features/courses/presentation/widgets/course_reviews_tab_view.dart
- lib/features/hub/presentation/providers/change_password_provider.dart
- lib/features/profile/student/data/models/user_profile_model.dart
- lib/features/courses/presentation/providers/enrolled_course_provider.dart
- lib/features/courses/presentation/providers/course_detail_provider.dart
- lib/features/courses/domain/entities/lesson_entity.dart
- lib/features/courses/domain/entities/review_entity.dart
- lib/features/courses/domain/entities/course_entity.dart
- lib/features/courses/domain/entities/module_entity.dart
- lib/features/hub/presentation/pages/payments_and_revenue_page.dart
- lib/features/hub/presentation/pages/password_and_security_page.dart
- lib/features/hub/presentation/pages/ads_manager_page.dart
- lib/features/hub/presentation/pages/mentor_dashboard_page.dart
- lib/features/hub/presentation/pages/ads_create_page.dart
- lib/features/hub/presentation/pages/hub_page.dart
- lib/features/profile/student/data/repositories/student_repository_impl.dart
- lib/features/courses/presentation/pages/payment_success_page.dart
- lib/features/courses/presentation/pages/enrolled_course_page.dart
- lib/features/courses/presentation/pages/upload_video_page.dart
- lib/features/courses/presentation/pages/courses_page.dart
- lib/features/courses/presentation/pages/course_details_page.dart
- lib/features/courses/presentation/pages/upload_course_page.dart
- lib/features/courses/presentation/pages/manage_module_page.dart
- lib/features/profile/student/domain/repositories/student_repository.dart
- lib/features/profile/student/domain/usecases/get_profile_usecase.dart
- lib/features/profile/student/domain/usecases/update_profile_usecase.dart
- lib/features/auth/data/datasources/auth_endpoints.dart
- lib/features/auth/data/datasources/auth_remote_data_source.dart
- lib/features/profile/student/domain/entities/user_profile_entity.dart
- lib/features/auth/data/models/user_model.dart
- lib/features/auth/data/repositories/auth_repository_impl.dart
- lib/features/auth/data/mappers/update_profile_params_mapper.dart
- lib/features/auth/data/mappers/register_params_mapper.dart
- lib/features/profile/student/presentation/widgets/completed_courses_list.dart
- lib/features/profile/student/presentation/widgets/profile_app_bar.dart
- lib/features/profile/student/presentation/widgets/social_links_row.dart
- lib/features/profile/student/presentation/widgets/skill_badges_row.dart
- lib/features/profile/student/presentation/widgets/section_header.dart
- lib/features/profile/student/presentation/widgets/video_list_section.dart
- lib/features/profile/student/presentation/widgets/profile_header_card.dart
- lib/features/profile/student/presentation/widgets/video_player_screen.dart
- lib/features/auth/data/services/google_sign_in_service.dart
- lib/features/profile/student/presentation/providers/edit_profile_provider.dart
- lib/features/profile/student/presentation/providers/student_profile_provider.dart
- lib/features/profile/student/presentation/pages/student_profile_page.dart
- lib/features/profile/mentor/data/datasources/mentor_remote_data_source.dart
- lib/features/auth/domain/repositories/auth_repository.dart
- lib/features/profile/mentor/data/repositories/mentor_repository_impl.dart
- lib/features/auth/domain/usecases/forgot_password_usecase.dart
- lib/features/auth/domain/usecases/sign_in_with_google_usecase.dart
- lib/features/auth/domain/usecases/resend_email_verification_usecase.dart
- lib/features/auth/domain/usecases/logout_usecase.dart
- lib/features/auth/domain/usecases/register_usecase.dart
- lib/features/auth/domain/usecases/verify_reset_otp_usecase.dart
- lib/features/auth/domain/usecases/reset_password_usecase.dart
- lib/features/auth/domain/usecases/verify_email_usecase.dart
- lib/features/auth/domain/usecases/login_usecase.dart
- lib/features/auth/domain/usecases/refresh_token_usecase.dart
- lib/features/profile/avatar/data/datasources/avatar_remote_data_source.dart
- lib/features/profile/edit/presentation/profile_editing_page.dart
- lib/features/profile/mentor/domain/repositories/mentor_repository.dart
- lib/features/auth/domain/entities/user_entity.dart
- lib/features/profile/avatar/data/models/avatar_upload_url_model.dart
- lib/features/profile/edit/presentation/widgets/social_link_form_block_ui.dart
- lib/features/profile/mentor/domain/usecases/get_mentor_profile_usecase.dart
- lib/features/profile/mentor/domain/usecases/update_mentor_profile_usecase.dart
- lib/features/profile/avatar/data/repositories/avatar_repository_impl.dart
- lib/features/auth/presentation/widgets/custom_text_field.dart
- lib/features/profile/mentor/presentation/pages/mentor_profile_page.dart
- lib/features/profile/mentor/presentation/widgets/mentor_identity_header.dart
- lib/features/profile/mentor/presentation/widgets/mentor_hero_banner.dart
- lib/features/profile/mentor/presentation/widgets/mentor_metrics_bar.dart
- lib/features/profile/avatar/domain/repositories/avatar_repository.dart
- lib/features/profile/avatar/presentation/widgets/avatar_options_bottom_sheet.dart
- lib/features/profile/avatar/presentation/widgets/cover_reposition_screen.dart
- lib/features/profile/avatar/presentation/widgets/custom_crop_screen.dart
- lib/features/auth/presentation/providers/auth_provider.dart
- lib/features/auth/presentation/pages/forgot_password_page.dart
- lib/global/core/error/failures.dart
- lib/features/auth/presentation/providers/password_reset_provider.dart
- lib/global/core/data/base_remote_data_source.dart
- lib/features/auth/presentation/pages/reset_verification_page.dart
- lib/features/auth/presentation/providers/email_verification_provider.dart
- lib/global/core/data/base_repository.dart
- lib/features/auth/presentation/pages/register_page.dart
- lib/features/auth/presentation/pages/password_success_page.dart
- lib/features/auth/presentation/pages/verification_page.dart
- lib/features/auth/presentation/pages/set_new_password_page.dart
- lib/features/auth/presentation/pages/login_page.dart
- lib/global/core/config/app_config.dart
- lib/features/profile/mentor/presentation/providers/mentor_profile_provider.dart
- lib/features/profile/avatar/presentation/providers/cover_upload_provider.dart
- lib/features/profile/avatar/presentation/providers/avatar_upload_provider.dart
- lib/global/core/services/secure_storage.dart
- lib/global/core/services/app_preferences.dart
- lib/global/core/di/provider_setup.dart
- lib/global/core/theme/theme_provider.dart
- lib/features/profile/avatar/domain/usecases/confirm_avatar_upload_usecase.dart
- lib/features/profile/avatar/domain/usecases/get_avatar_upload_url_usecase.dart
- lib/features/profile/avatar/domain/usecases/confirm_cover_upload_usecase.dart
- lib/features/profile/avatar/domain/usecases/get_cover_upload_url_usecase.dart
- lib/global/core/usecase/usecase.dart
- lib/global/core/services/toast_service.dart
- lib/global/core/services/token_service.dart
- lib/features/profile/avatar/presentation/pages/full_screen_image_viewer.dart
- lib/global/core/routes/app_routes.dart
- lib/global/core/theme/app_theme.dart
- lib/global/core/services/auth_http_client.dart
- lib/global/core/widgets/app_back_button.dart
- lib/global/core/widgets/shimmer_widget.dart
- lib/global/core/services/logger_service.dart
- lib/global/core/widgets/dashed_border.dart
- lib/global/core/constants/images/images.dart
- lib/global/core/widgets/auth_button.dart
- lib/global/core/services/notification_service.dart
- lib/global/core/constants/text/text_color.dart

---

## Assets (scanned)

- assets/images/github.svg
- assets/images/linkedin.svg
- assets/images/password_success.png
- assets/images/twiter.svg
- assets/images/facebook.svg
- assets/images/instagram.svg
- assets/images/camera.svg
- assets/images/Google.png
- assets/images/eduverse_logo.png
- assets/images/video_icon.svg
- assets/images/edit_profile.svg
- assets/images/social_icons/fb.svg
- assets/images/social_icons/yt.svg
- assets/images/social_icons/ig.svg
- assets/images/social_icons/git.svg
- assets/images/social_icons/lnd.svg
- assets/images/social_icons/website.svg
- assets/images/social_icons/tt.svg
- assets/images/book_icon.svg
- assets/images/Vector.svg
- assets/images/location.svg
- assets/images/eduverse.png
- assets/prompts/prompt.txt
- assets/pompts/prompt.txt
- assets/images/course_icons/post_video_icon.png
- assets/images/course_icons/tt.svg
- assets/images/course_icons/dark_mode.svg
- assets/images/course_icons/profile_details.svg
- assets/images/course_icons/mail.png
- assets/images/website.svg
- assets/images/course_icons/courses_icon.svg
- assets/images/course_icons/notification.svg
- assets/images/course_icons/upload_course_icon.png
- assets/images/course_icons/mentor_dashboard.svg
- assets/images/course_icons/fb.svg
- assets/images/course_icons/transaction.svg
- assets/images/course_icons/yt.svg
- assets/images/course_icons/password_security.svg
- assets/images/course_icons/ig.svg
- assets/images/course_icons/book_nocolor.svg
- assets/images/course_icons/language_icon.svg
- assets/images/course_icons/post_icon.svg
- assets/images/course_icons/upload_icon.svg
- assets/images/course_icons/dollar_icon.svg
- assets/images/course_icons/git.svg
- assets/images/course_icons/hub_icon.svg
- assets/images/course_icons/ad_account.svg
- assets/images/course_icons/notification_icon.svg
- assets/images/course_icons/lnd.svg
- assets/images/course_icons/website.svg
- assets/images/course_icons/social_icon.svg
- assets/images/profile_icons/upload_video.png
- assets/images/profile_icons/user.png
- assets/images/profile_icons/upload_course.png
- assets/images/profile_icons/blue_tick.png
- assets/images/youtube.svg
- assets/images/blue_tick.png

---

## Key findings

1. Dead and duplicate asset folders (`assets/pompts/` vs `assets/prompts/`) and unused images exist.
2. Several providers include mock fallback data that may surface to end-users (courses providers highlighted).
3. Hardcoded secrets and base URLs in `lib/global/core/config/app_config.dart`.
4. Duplicate/near-duplicate pages increase maintenance cost (`course_details_page.dart` / `enrolled_course_page.dart`).
5. Domain models and enums are defined in UI files; they should be moved to domain entities.
6. Hardcoded UI values and colors across many files — broken theming and dark-mode inconsistency.
7. Very limited test coverage; CI pipeline not present in repo root.

---

## Recommendations (short-term)

- Remove dead files and folders (see P0 targets in `new_job.md`).
- Replace mock fallback code: providers must expose error states and keep UI reactive.
- Move configs and secrets to environment-managed configuration and update `provider_setup.dart` to register environment-specific clients.
- Extract shared UI into reusable widgets and enforce single source-of-truth for domain entities in `lib/*/domain/entities/`.
- Add linting and a minimal CI workflow that runs `flutter format`, `flutter analyze`, and `flutter test` on PRs.

## Recommendations (medium-term)

- Set up integration tests for core flows (Auth, Profile, Courses), and a staging backend to validate integration.
- Add performance audit: optimize images, enable caching, and lazy-load heavy lists.
- Introduce observability: add Sentry or Crashlytics integration and centralize logging via `logger_service`.

---

## Next steps I can take for you

1. Apply the P0 deletions and replace mock fallbacks in the identified providers.
2. Implement environment config via `--dart-define` and update `app_config.dart`.
3. Create a base `CourseContentView` and move models to `domain/entities/`.

Tell me which step you'd like me to run first and I will implement it.
