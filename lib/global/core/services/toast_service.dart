import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

class ToastService {
  static void showSuccess(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.green,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  static void showError(String message) {
    // If the message is a specific business error, show it as is
    if (message == 'EMAIL_NOT_VERIFIED') {
      return; // Handled by UI logic
    }

    // Standardize user-friendly messages for common developer-style errors
    String userFriendlyMessage = _getFriendlyMessage(message);

    Fluttertoast.showToast(
      msg: userFriendlyMessage,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 2,
      backgroundColor: Colors.redAccent,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  }

  static void showInfo(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP,
      timeInSecForIosWeb: 1,
      backgroundColor: Colors.blueAccent,
      textColor: Colors.white,
      fontSize: 16.0,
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

    if (lowerMessage.contains('500') || lowerMessage.contains('internal server error')) {
      return "Server is currently busy. Please try again in a moment.";
    }

    if (lowerMessage.contains('format-exception') || lowerMessage.contains('unexpected character')) {
      return "Something went wrong. Please try again later.";
    }

    // If it's a specific backend message like "Email already registered", keep it.
    // Otherwise, if it looks like a stack trace or developer error, genericize it.
    if (rawMessage.length > 100 || rawMessage.contains(':')) {
      return "An unexpected error occurred. Please try again.";
    }

    return rawMessage;
  }
}
