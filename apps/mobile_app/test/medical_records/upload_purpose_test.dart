import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:vet_app_mobile/features/chat/data/chat_attachment_remote_data_source.dart';

// 2/12/2026: the cartella and the illness pages tell the server what the file
// is for, so a record file reaches the AI provider only with the consent to
// the record, and the file of an illness never does. The chat sends nothing.
final _pdf = Uint8List.fromList([...'%PDF-1.7\n'.codeUnits, ...List<int>.filled(16, 0)]);

Future<String> _sentBody({String? purpose}) async {
  late String body;
  final client = MockClient((request) async {
    body = utf8.decode(request.bodyBytes, allowMalformed: true);
    return http.Response('{"attachment": {"id": "att-1"}}', 200);
  });
  await HttpChatAttachmentRemoteDataSource(client: client).upload(
    petId: 'pet-1',
    imageBytes: _pdf,
    fileName: 'referto.pdf',
    purpose: purpose,
  );
  return body;
}

void main() {
  test('the cartella upload says the file is for the medical record', () async {
    final body = await _sentBody(purpose: 'medical_record');
    expect(body, contains('name="purpose"'));
    expect(body, contains('medical_record'));
  });

  test('the illness upload says the file is for an illness', () async {
    final body = await _sentBody(purpose: 'pet_condition');
    expect(body, contains('pet_condition'));
  });

  test('the chat upload sends no purpose, as before', () async {
    final body = await _sentBody();
    expect(body, isNot(contains('name="purpose"')));
  });
}
