import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

/// Secure server-side Dart backend for AquaPure.
///
/// Keeps all private credentials strictly on the server via environment variables:
///   - PORT (default: 8080)
///   - RAZORPAY_KEY_ID
///   - RAZORPAY_KEY_SECRET
///   - FIREBASE_PROJECT_ID
///   - FIRESTORE_ACCESS_TOKEN (or OAuth2 service-account token)
Future<void> main() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '8080') ?? 8080;
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  print('AquaPure Dart Backend listening on port $port');

  await for (final HttpRequest req in server) {
    _addCorsHeaders(req.response);
    if (req.method == 'OPTIONS') {
      req.response.statusCode = HttpStatus.noContent;
      await req.response.close();
      continue;
    }

    try {
      if (req.uri.path == '/health' && req.method == 'GET') {
        await _json(req.response, 200, {'status': 'ok', 'service': 'aquapure_backend'});
      } else if (req.uri.path == '/api/payments/create-order' &&
          req.method == 'POST') {
        await _handleCreateRazorpayOrder(req);
      } else if (req.uri.path == '/api/payments/verify' &&
          req.method == 'POST') {
        await _handleVerifySignature(req);
      } else if (req.uri.path == '/api/notifications/fcm' &&
          req.method == 'POST') {
        await _handleSendFcm(req);
      } else {
        await _json(req.response, 404, {'error': 'Not found'});
      }
    } catch (e) {
      await _json(req.response, 500, {'error': e.toString()});
    }
  }
}

Future<void> _handleCreateRazorpayOrder(HttpRequest req) async {
  final keyId = Platform.environment['RAZORPAY_KEY_ID'] ?? '';
  final keySecret = Platform.environment['RAZORPAY_KEY_SECRET'] ?? '';
  if (keyId.isEmpty || keySecret.isEmpty) {
    await _json(req.response, 503, {
      'error': 'Razorpay server credentials not configured in environment.',
    });
    return;
  }

  final body = await _readBody(req);
  final amountPaise = body['amountPaise'];
  final receipt = body['receipt'] ?? 'aqp_rcpt';

  final auth = base64Encode(utf8.encode('$keyId:$keySecret'));
  final rzpResp = await http.post(
    Uri.parse('https://api.razorpay.com/v1/orders'),
    headers: {
      'Authorization': 'Basic $auth',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'amount': amountPaise,
      'currency': 'INR',
      'receipt': receipt,
    }),
  );

  if (rzpResp.statusCode == 200) {
    final data = jsonDecode(rzpResp.body) as Map<String, dynamic>;
    await _json(req.response, 200, {'razorpayOrderId': data['id']});
  } else {
    await _json(req.response, rzpResp.statusCode, {'error': rzpResp.body});
  }
}

Future<void> _handleVerifySignature(HttpRequest req) async {
  final keySecret = Platform.environment['RAZORPAY_KEY_SECRET'] ?? '';
  if (keySecret.isEmpty) {
    await _json(req.response, 503, {
      'error': 'RAZORPAY_KEY_SECRET not configured.',
    });
    return;
  }

  final body = await _readBody(req);
  final orderId = (body['razorpayOrderId'] ?? '').toString();
  final paymentId = (body['razorpayPaymentId'] ?? '').toString();
  final signature = (body['razorpaySignature'] ?? '').toString();
  final firestorePaymentId = (body['firestorePaymentId'] ?? '').toString();

  final payload = '$orderId|$paymentId';
  final hmac = Hmac(sha256, utf8.encode(keySecret));
  final expected = hmac.convert(utf8.encode(payload)).toString();

  if (expected != signature) {
    await _json(req.response, 400, {'verified': false, 'error': 'Invalid signature'});
    return;
  }

  final projectId =
      Platform.environment['FIREBASE_PROJECT_ID'] ?? 'aquapure-ecommerce-san26';
  final token = Platform.environment['FIRESTORE_ACCESS_TOKEN'] ?? '';
  if (token.isNotEmpty && firestorePaymentId.isNotEmpty) {
    final url = Uri.parse(
      'https://firestore.googleapis.com/v1/projects/$projectId/databases/(default)/documents/payments/$firestorePaymentId?updateMask.fieldPaths=signatureVerified',
    );
    await http.patch(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'fields': {
          'signatureVerified': {'booleanValue': true},
        },
      }),
    );
  }

  await _json(req.response, 200, {'verified': true});
}

Future<void> _handleSendFcm(HttpRequest req) async {
  final projectId =
      Platform.environment['FIREBASE_PROJECT_ID'] ?? 'aquapure-ecommerce-san26';
  final token = Platform.environment['FCM_ACCESS_TOKEN'] ?? '';
  if (token.isEmpty) {
    await _json(req.response, 503, {'error': 'FCM_ACCESS_TOKEN not configured'});
    return;
  }

  final body = await _readBody(req);
  final fcmToken = (body['fcmToken'] ?? '').toString();
  final title = (body['title'] ?? 'AquaPure Update').toString();
  final messageBody = (body['body'] ?? '').toString();

  final resp = await http.post(
    Uri.parse('https://fcm.googleapis.com/v1/projects/$projectId/messages:send'),
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    },
    body: jsonEncode({
      'message': {
        'token': fcmToken,
        'notification': {'title': title, 'body': messageBody},
      },
    }),
  );

  await _json(req.response, resp.statusCode, {'fcmResponse': resp.body});
}

Future<Map<String, dynamic>> _readBody(HttpRequest req) async {
  final raw = await utf8.decoder.bind(req).join();
  if (raw.isEmpty) return {};
  return jsonDecode(raw) as Map<String, dynamic>;
}

void _addCorsHeaders(HttpResponse res) {
  res.headers.set('Access-Control-Allow-Origin', '*');
  res.headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.headers.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
}

Future<void> _json(HttpResponse res, int status, Map<String, dynamic> data) async {
  res.statusCode = status;
  res.headers.contentType = ContentType.json;
  res.write(jsonEncode(data));
  await res.close();
}
