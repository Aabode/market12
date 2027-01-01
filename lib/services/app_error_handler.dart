import 'dart:async';

import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:classified_marketplace_demo/services/image_service.dart';
import 'package:classified_marketplace_demo/services/network_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Converts backend and service failures into safe, displayable errors.
/// Raw server responses and credentials are never included in the message.
class AppErrorHandler {
  const AppErrorHandler._();

  static AppError from(
    Object error, {
    String fallback = 'Something went wrong. Please try again.',
  }) {
    if (error is AppError) {
      if (error.code == AppError.offlineCode) {
        return const AppError(
          NetworkService.offlineMessage,
          code: AppError.offlineCode,
        );
      }
      if (error.code == AppError.timeoutCode) {
        return const AppError(
          NetworkService.timeoutMessage,
          code: AppError.timeoutCode,
        );
      }
      return error;
    }
    if (error is TimeoutException) {
      return const AppError(
        NetworkService.timeoutMessage,
        code: AppError.timeoutCode,
      );
    }
    if (error is AuthServiceException) {
      return AppError(
        error.message,
        code: error.code,
        requiresAuthentication: error.requiresAuthentication,
      );
    }
    if (error is AuthException) {
      final status = error.statusCode;
      if (status == '401' || status == '403') {
        return const AppError(
          'Your session is invalid or has expired. Please sign in again.',
          code: 'session_expired',
          requiresAuthentication: true,
        );
      }
      return const AppError(
        'Authentication failed. Please try again.',
        code: 'authentication_failed',
      );
    }
    if (error is ImageServiceException) return AppError(error.message);
    if (error is StateError) {
      final stateMessage = error.message.toString();
      if (stateMessage.contains('Authentication required')) {
        return const AppError(
          'Please sign in again.',
          code: 'authentication_required',
          requiresAuthentication: true,
        );
      }
      if (stateMessage.contains('Supabase')) {
        final isConfiguration = stateMessage.contains('not configured') ||
            stateMessage.contains('configuration');
        return AppError(
          isConfiguration
              ? 'Supabase is not configured. Add the client URL and anon key.'
              : 'Supabase is unavailable. Check the client configuration and network.',
          code: 'supabase_unavailable',
        );
      }
    }
    if (error is PostgrestException) {
      final serverMessage = error.message.toString();
      if (serverMessage.contains('Owners cannot report')) {
        return const AppError(
          'You cannot report your own advertisement.',
          code: 'self_report',
        );
      }
      if (serverMessage.contains('Invalid report reason') ||
          serverMessage.contains('Report details are too long')) {
        return const AppError(
          'Check the report reason and details, then try again.',
          code: 'invalid_input',
        );
      }
      if (serverMessage.contains('Only administrators can moderate') ||
          serverMessage.contains('Only administrators can change moderation')) {
        return const AppError(
          'Only an administrator can change moderation status.',
          code: 'moderation_forbidden',
        );
      }
      if (serverMessage.contains('Conversation not found or access denied')) {
        return const AppError(
          'Conversation not found or access denied.',
          code: 'access_denied',
        );
      }
      if (error.code == '42501' || error.code == 'PGRST301') {
        return const AppError(
          'Please sign in again.',
          code: 'authentication_required',
          requiresAuthentication: true,
        );
      }
      return const AppError(
        'The server could not complete the request. Please try again.',
        code: 'server_error',
      );
    }
    return AppError(fallback);
  }
}
