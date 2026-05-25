import 'package:flutter/material.dart';

/// Global SnackBar messenger — replaces deprecated fluttertoast.
///
/// Uses a [GlobalKey] wired to MaterialApp.scaffoldMessengerKey so providers
/// (which have no BuildContext) can show floating SnackBars anywhere.
class ToastService {
  static final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
      GlobalKey<ScaffoldMessengerState>();

  static void showSuccess(String message) {
    _showSnackBar(message, Colors.green);
  }

  static void showError(String message) {
    if (message == 'EMAIL_NOT_VERIFIED') {
      return;
    }
    _showSnackBar(_getFriendlyMessage(message), Colors.redAccent);
  }

  static void showInfo(String message) {
    _showSnackBar(message, Colors.blueAccent);
  }

  /// Shows a rounded, floating SnackBar at the bottom via the global key.
  static void _showSnackBar(String message, Color backgroundColor) {
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static String _getFriendlyMessage(String rawMessage) {
    final lowerMessage = rawMessage.toLowerCase();

    if (lowerMessage.contains('connection error') ||
        lowerMessage.contains('socketexception') ||
        lowerMessage.contains('host lookup')) {
      return "Unable to connect. Please check your internet connection.";
    }

    if (lowerMessage.contains('timeout')) {
      return "The server is taking too long to respond. Please try again later.";
    }

    if (lowerMessage.contains('404')) {
      return "Requested resource not found.";
    }

    if (lowerMessage.contains('500') ||
        lowerMessage.contains('internal server error')) {
      return "Server is currently busy. Please try again in a moment.";
    }

    if (lowerMessage.contains('format-exception') ||
        lowerMessage.contains('unexpected character')) {
      return "Something went wrong. Please try again later.";
    }

    if (rawMessage.length > 100 || rawMessage.contains(':')) {
      return "An unexpected error occurred. Please try again.";
    }

    return rawMessage;
  }
}
