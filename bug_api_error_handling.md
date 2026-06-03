# Bug: API Error Handling and User-Facing Messages

## Purpose
Capture backend/API error handling issues in the app and define a cleanup plan so users always see valid, user-friendly messages when anything goes wrong.

## Findings

1. **Global SnackBar handling is the main UI path for backend errors**
   - `lib/global/core/services/toast_service.dart` is used across multiple providers to surface errors.
   - If the global `scaffoldMessengerKey` is not ready, error delivery can be silently dropped.

2. **Raw backend messages are often passed directly to the user**
   - `ToastService.showError(failure.message)` is used throughout the app.
   - This means unprocessed API or exception strings may appear to users.

3. **Specific error cases are suppressed**
   - `EMAIL_NOT_VERIFIED` was being ignored by `ToastService.showError()`.
   - This can lead to missing feedback in cases where email verification is required.

4. **Backend network errors are not fully normalized**
   - `lib/global/core/data/base_remote_data_source.dart` has inconsistent exception handling across `GET`, `POST`, and `PUT`.
   - `BaseRepository.safeCall()` wraps unknown exceptions, but raw error text can still leak.

5. **Session and auth failures need clear handling**
   - `lib/global/core/services/auth_http_client.dart` throws `SessionExpiredFailure` on refresh failures.
   - These errors must translate to a friendly session-expired message in UI.

## Immediate bugs to fix

- [ ] Update `ToastService.showError()` to always display a friendly error message, including `EMAIL_NOT_VERIFIED`.
- [ ] Add a null-safe fallback when `scaffoldMessengerKey.currentState` is unavailable.
- [ ] Expand friendly message mapping for common backend failure patterns:
  - connection issues
  - timeout
  - not found (404)
  - server error (500)
  - unauthorized/forbidden
  - malformed response / format failures
- [ ] Audit provider call sites and confirm all `ToastService.showError()` uses show friendly text, not raw exception strings.
- [ ] Verify login and auth flows still handle `EMAIL_NOT_VERIFIED` navigation correctly without suppressing user feedback.
- [x] Normalize inline error text displays so UI widgets use friendly messages, not raw backend messages.
- [x] Fix backend network error handling in `BaseRemoteDataSource` so GET/PUT errors are converted to `ServerFailure` instead of raw exception leaks.
- [x] Fix token refresh retry logic in `AuthHttpClient` so pending requests do not retry after refresh failure.
- [x] Add a ToastService delivery queue so messages still display if the global Messenger is not immediately available.
- [x] Audit all SnackBar usage and confirm the app only uses `ToastService` for toast delivery.

## Suggested next steps

1. Add unit tests for `ToastService._getFriendlyMessage()` covering:
   - connection errors
   - timeout
   - status codes
   - permission errors
   - email verification errors
   - unknown raw messages

2. Audit all repository and datasource error paths:
   - `lib/global/core/data/base_remote_data_source.dart`
   - `lib/global/core/data/base_repository.dart`
   - `lib/features/auth/data/datasources/auth_remote_data_source.dart`
   - `lib/global/core/services/auth_http_client.dart`

3. Improve UI behavior in providers/pages that show or hide error messages via `errorMessage`.

4. Add documentation in `bug_api_error_handling.md` for any future API error / snackbar-related changes.
