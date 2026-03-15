// Local CORS proxy for Anthropic API
// Run: dart run proxy_server.dart
// Then the Flutter web app calls localhost:8888 instead of api.anthropic.com

import 'dart:convert';
import 'dart:io';

void main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 8888);
  print('Proxy server running on http://localhost:8888');

  await for (final request in server) {
    // CORS preflight
    request.response.headers.set('Access-Control-Allow-Origin', '*');
    request.response.headers.set('Access-Control-Allow-Methods', 'POST, OPTIONS');
    request.response.headers.set('Access-Control-Allow-Headers', '*');

    if (request.method == 'OPTIONS') {
      request.response.statusCode = 200;
      await request.response.close();
      continue;
    }

    try {
      final body = await utf8.decoder.bind(request).join();
      final headers = <String, String>{};
      request.headers.forEach((name, values) {
        if (name != 'host' && name != 'content-length') {
          headers[name] = values.join(', ');
        }
      });

      final client = HttpClient();
      final apiReq = await client.postUrl(Uri.parse('https://api.anthropic.com${request.uri.path}'));
      headers.forEach((k, v) => apiReq.headers.set(k, v));
      apiReq.write(body);

      final apiResp = await apiReq.close();
      final respBody = await utf8.decoder.bind(apiResp).join();

      request.response.statusCode = apiResp.statusCode;
      request.response.headers.contentType = ContentType.json;
      request.response.write(respBody);
      await request.response.close();
      client.close();
      print('[${DateTime.now()}] ${apiResp.statusCode} ${request.uri.path}');
    } catch (e) {
      request.response.statusCode = 500;
      request.response.write(jsonEncode({'error': {'message': e.toString()}}));
      await request.response.close();
      print('[ERROR] $e');
    }
  }
}
