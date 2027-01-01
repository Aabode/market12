import 'package:classified_marketplace_demo/core/error/app_error.dart';

/// Shared, non-sensitive input validation for marketplace writes.
///
/// These checks improve UX and bound payloads, but PostgreSQL RLS, constraints,
/// and checked RPCs remain the authorization boundary.
class UserInputValidator {
  const UserInputValidator._();

  static final RegExp _uuid = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );

  static const Set<String> reportReasons = <String>{
    'spam',
    'fraud',
    'prohibited_item',
    'inappropriate_content',
    'other',
  };

  static const Map<String, String> reportReasonLabels = <String, String>{
    'spam': 'Spam or misleading listing',
    'fraud': 'Fraud or scam',
    'prohibited_item': 'Prohibited item',
    'inappropriate_content': 'Inappropriate content',
    'other': 'Other',
  };

  static void requireUuid(String? value, String field) {
    if (value == null || !_uuid.hasMatch(value)) {
      throw AppError(
        'Invalid $field identifier.',
        code: 'invalid_input',
      );
    }
  }

  static String requiredText(
    String? value, {
    required String field,
    int maxLength = 5000,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      throw AppError('$field is required.', code: 'invalid_input');
    }
    if (text.length > maxLength) {
      throw AppError(
        '$field must contain at most $maxLength characters.',
        code: 'invalid_input',
      );
    }
    return text;
  }

  static String? optionalText(
    String? value, {
    required String field,
    required int maxLength,
  }) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (text.length > maxLength) {
      throw AppError(
        '$field must contain at most $maxLength characters.',
        code: 'invalid_input',
      );
    }
    return text;
  }

  static String requireReportReason(String? value) {
    final reason = value?.trim() ?? '';
    if (!reportReasons.contains(reason)) {
      throw const AppError(
        'Choose a valid report reason.',
        code: 'invalid_input',
      );
    }
    return reason;
  }
}
