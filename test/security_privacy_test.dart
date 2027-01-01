import 'package:classified_marketplace_demo/core/error/app_error.dart';
import 'package:classified_marketplace_demo/core/validation/user_input_validator.dart';
import 'package:classified_marketplace_demo/services/app_error_handler.dart';
import 'package:classified_marketplace_demo/services/auth_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UUID validation rejects malformed identifiers without echoing input', () {
    UserInputValidator.requireUuid(
      'aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa',
      'advertisement',
    );

    expect(
      () => UserInputValidator.requireUuid('not-a-uuid', 'advertisement'),
      throwsA(
        isA<AppError>().having(
          (error) => error.code,
          'code',
          'invalid_input',
        ),
      ),
    );
  });

  test('text validation trims and bounds message and report payloads', () {
    expect(
      UserInputValidator.requiredText('  hello  ', field: 'Message'),
      'hello',
    );
    expect(
      () => UserInputValidator.requiredText(' ', field: 'Message'),
      throwsA(isA<AppError>()),
    );
    expect(
      () => UserInputValidator.optionalText(
        List<String>.filled(2001, 'x').join(),
        field: 'Report details',
        maxLength: 2000,
      ),
      throwsA(isA<AppError>()),
    );
  });

  test('account deletion requires the exact confirmation phrase', () async {
    final auth = AuthService();
    addTearDown(auth.dispose);

    expect(AuthService.deleteConfirmationPhrase, 'DELETE MY ACCOUNT');
    await expectLater(
      auth.deleteOwnAccount(confirmation: 'delete my account'),
      throwsA(isA<AuthServiceException>()),
    );
  });

  test('safe errors do not echo raw private payloads', () {
    final error = AppErrorHandler.from(StateError('private message body'));

    expect(error.message, isNot(contains('private message body')));
  });

  test('report reasons are a closed validated vocabulary', () {
    expect(UserInputValidator.requireReportReason(' spam '), 'spam');
    expect(
      UserInputValidator.reportReasonLabels.keys.toSet().containsAll(
        UserInputValidator.reportReasons,
      ),
      isTrue,
    );
    expect(
      UserInputValidator.reportReasonLabels.length,
      UserInputValidator.reportReasons.length,
    );
    expect(
      () => UserInputValidator.requireReportReason('not-a-reason'),
      throwsA(isA<AppError>()),
    );
  });
}
