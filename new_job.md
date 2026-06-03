## Eduverse — Scalable Project Roadmap (updated)

Generated: June 4, 2026
Snapshot: `lib/` Dart files: 139 | `assets/` items: 57 | Platform files (android/ios/web): present

---

## Executive summary

Eduverse is organized into clear feature modules, but the current codebase still carries multiple risks for production readiness:
- runtime mock fallbacks are active in core providers,
- environment configuration remains hardcoded,
- duplicate/typo asset folders exist,
- and shared domain models are scattered across feature layers.

This roadmap focuses on immediate stability (P0), architectural cleanup (P1), and developer ergonomics (P2), while preserving the current app behavior and backend integration path.

---

## Prioritized cleanup roadmap

P0 — Critical stabilization
- 1. Remove runtime mock fallbacks from shipped providers. Convert `CourseDetailProvider` and `EnrolledCourseProvider` to explicit states and surface backend errors rather than replacing them with fake demo data.
- 2. Clean duplicated asset folders and broken references: `assets/pompts/` vs `assets/prompts/`, plus any unused prompt or image assets.
- 3. Centralize environment configuration without hardcoding app secrets in source. Refactor `lib/global/core/config/app_config.dart` to support environment injection (`flutter_dotenv`, `--dart-define`, or build flavor overrides).
- 4. Harden network plumbing: audit `lib/global/core/data/base_remote_data_source.dart` and `lib/global/core/services/auth_http_client.dart` to ensure failures are mapped consistently and errors are returned to UI state.
- 5. Add a small CI gate: `flutter format`, `flutter analyze`, and a smoke test run for the app entrypoint.

P1 — Architectural cleanup
- 6. Consolidate shared domain models and mappers into a common layer. Move repeated entities such as `CourseEntity`, `LessonEntity`, `ModuleEntity`, and any shared response mappers into a shared or core package rather than feature-only folders.
- 7. Reduce UI duplication by extracting shared course view widgets used across `course_details_page.dart`, `enrolled_course_page.dart`, and profile course lists.
- 8. Standardize feature boundaries and DI registration through `lib/global/core/di/provider_setup.dart`. Ensure providers are registered once and only imported through the same entrypoint.
- 9. Clean feature-specific service bindings such as `lib/features/auth/data/services/google_sign_in_service.dart` and keep platform-specific credentials configurable via `AppConfig`.
- 10. Migrate cross-feature helper classes into more appropriate packages, e.g. move any `AdsType`, `UpdateProfileParamsMapper`, or shared profile model helpers into domain/shared layers.

P2 — Quality, theming, and tests
- 11. Remove hardcoded color values and typography constants from feature widgets. Prefer `AppTheme`, theme extensions, and centralized tokens.
- 12. Add targeted unit tests for Auth flows, Profile states, Courses state transitions, and core networking services. Start with `CourseDetailProvider`, `AuthProvider`, `StudentProfileProvider`, and `BaseRemoteDataSource` error handling.
- 13. Add coverage for role-based UI behavior in profile screens: mentor vs student button text/action flows.
- 14. Document app architecture decisions in `README.md`, `PROJECT_REVIEW.md`, and `new_job.md` to keep implementation intent synchronized with the code.

P3 — Long-term polish and reliability
- 15. Add asset optimization and caching for large image assets.
- 16. Add structured logging and optional crash/error reporting hooks.
- 17. Add PR pipeline steps for `format`, `analyze`, `test`, and a release build.
- 18. Add repeatable environment profiles for dev/staging/prod with separate config values.

---

## Immediate file-level cleanup targets

P0 direct edits
- `lib/features/courses/presentation/providers/course_detail_provider.dart` — remove `_mockCourse()` fallback and make error state explicit
- `lib/features/courses/presentation/providers/enrolled_course_provider.dart` — remove `_mockEnrolledCourse()` fallback and make error state explicit
- `lib/global/core/config/app_config.dart` — refactor to support configuration injection instead of hardcoded secrets
- `lib/global/core/data/base_remote_data_source.dart` — ensure `AppConfig.baseUrl` is only used from injected configuration and map failures consistently
- `lib/features/auth/data/services/google_sign_in_service.dart` — preserve current behavior but make `clientId`/`serverClientId` configurable via AppConfig and environment
- `assets/pompts/` and `assets/prompts/` — remove duplicate/typo folder; keep only one canonical prompt template location
- `assets/images/Vector.svg` — verify and delete if unused
- `test/helpers/pump_app.dart` and `test/helpers/fake_profile_provider.dart` — delete obsolete test scaffolding if not referenced

P1 refactor hotspots
- `lib/global/core/di/provider_setup.dart` — audit provider registration and remove duplicate or feature-local setups
- `lib/global/core/routes/app_routes.dart` — verify route names and feature imports, especially profile and course navigation
- `lib/features/profile/mentor/presentation/pages/mentor_profile_page.dart` — preserve UI consistency and role-based behavior
- `lib/features/profile/student/presentation/widgets/completed_courses_list.dart` — support both student and mentor action buttons clearly
- `lib/features/courses/presentation/pages/course_details_page.dart` and `enrolled_course_page.dart` — extract shared sections into reusable widgets
- `lib/features/auth/data/mappers/update_profile_params_mapper.dart` — ensure mapping logic is decoupled from presentation models

P2 hygiene tasks
- `lib/global/core/theme/app_theme.dart` — audit for missing theme tokens and add missing color/text styles
- `lib/global/core/theme/theme_provider.dart` — ensure theme mode/state is centralized and consistent across the app
- `lib/global/core/constants/images/images.dart` — deduplicate image constants and remove dead references
- `lib/features/profile/edit/presentation/profile_editing_page.dart` — convert hardcoded colors/text into theme usage
- `lib/features/hub/presentation/pages/hub_page.dart` — audit raw colors and unify with global theme
- `lib/features/notifications/presentation/*` — add stateful error/empty states rather than silent stub behavior

---

## Project structure notes

Current feature modules:
- `lib/features/auth`
- `lib/features/courses`
- `lib/features/home`
- `lib/features/hub`
- `lib/features/notifications`
- `lib/features/posts`
- `lib/features/profile`
- `lib/features/social`
- `lib/features/splash`

Core layers:
- `lib/global/core/config`
- `lib/global/core/data`
- `lib/global/core/routes`
- `lib/global/core/theme`
- `lib/global/core/services`
- `lib/global/core/widgets`

This cleanup should preserve the existing architecture while tightening cross-feature boundaries and removing runtime fallback paths.

---

## Recommended next moves

1. Start with `lib/global/core/config/app_config.dart` and `lib/global/core/data/base_remote_data_source.dart` to establish a clean backend config strategy.
2. Remove the mock fallback behavior in course providers and validate UI failure flows.
3. Delete duplicate assets and unused helpers.
4. Add a small test suite covering provider states and AppConfig-based networking.
5. Then move into shared domain extraction and theming cleanup.

