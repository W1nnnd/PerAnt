// SPDX-License-Identifier: GPL-3.0-only
@TestOn('vm')
library;

import 'dart:io';
import 'dart:isolate';

import 'package:test/test.dart';

void main() {
  test('a Responses endpoint passing only the connection check reports 1/5',
      () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    var requests = 0;
    server.listen((request) async {
      await request.drain<void>();
      if (++requests == 1) {
        request.response.headers.contentType =
            ContentType('text', 'event-stream');
        request.response.write(
          'data: {"type":"response.output_text.delta","delta":"OK"}\n\n'
          'data: {"type":"response.completed","response":{"id":"fixture","status":"completed","output":[]}}\n\n',
        );
      } else {
        request.response.statusCode = HttpStatus.serviceUnavailable;
      }
      await request.response.close();
    });

    final library = await Isolate.resolvePackageUri(
        Uri.parse('package:perant_gateway/perant_gateway.dart'));
    final result = await Process.run(
      Platform.resolvedExecutable,
      [library!.resolve('../tool/live_check.dart').toFilePath()],
      environment: {
        'PERANT_LIVE_BASE_URL': 'http://127.0.0.1:${server.port}/v1/',
        'PERANT_LIVE_PROTOCOL': 'responses',
        'PERANT_LIVE_MODEL': 'fixture',
        'PERANT_LIVE_API_KEY': 'fixture',
      },
    );
    expect(result.exitCode, 1, reason: '${result.stdout}\n${result.stderr}');
    expect(result.stdout, contains('LIVE CHECK FAILED: 1/5'));
    expect(requests, 3);
  });
}
