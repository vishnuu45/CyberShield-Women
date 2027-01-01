import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiService {
  // Physical Android phone connected by USB:
  // run: adb reverse tcp:8080 tcp:8080
  //
  // Android emulator alternative: http://10.0.2.2:8080/api
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8080/api',
  );

  static final ApiService _instance = ApiService._internal();

  factory ApiService() => _instance;

  ApiService._internal();

  static const Duration _normalTimeout = Duration(seconds: 15);
  static const Duration _uploadTimeout = Duration(seconds: 45);

  Map<String, String> _headers({String? idToken, bool json = false}) {
    return {
      if (json) 'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (idToken != null && idToken.trim().isNotEmpty)
        'Authorization': 'Bearer ${idToken.trim()}',
    };
  }

  Map<String, dynamic> _decodeJson(http.Response response) {
    final body = response.body.trim();

    if (body.isEmpty) {
      return <String, dynamic>{};
    }

    try {
      final decoded = jsonDecode(body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is List) {
        return <String, dynamic>{'data': decoded};
      }

      return <String, dynamic>{'data': decoded};
    } on FormatException {
      throw Exception(
        'The backend returned a non-JSON response '
        '(HTTP ${response.statusCode}). '
        'Check the Spring Boot terminal for errors. '
        'Response: ${_shortBody(body)}',
      );
    }
  }

  String _shortBody(String body) {
    const maxLength = 700;
    if (body.length <= maxLength) return body;
    return '${body.substring(0, maxLength)}...';
  }

  Never _throwHttpError(String operation, http.Response response) {
    final code = response.statusCode;
    final body = response.body.trim();

    String explanation;

    if (code == 400) {
      explanation = 'The request data is invalid or incomplete.';
    } else if (code == 401) {
      explanation =
          'Authentication failed. Sign in again and check Firebase token verification.';
    } else if (code == 403) {
      explanation =
          'The backend denied access. Check Spring Security and permissions.';
    } else if (code == 404) {
      explanation =
          'The API endpoint was not found. Check the Spring Boot controller mapping.';
    } else if (code == 405) {
      explanation = 'The endpoint does not accept this HTTP method.';
    } else if (code >= 500) {
      explanation =
          'Spring Boot encountered a server error. Check its terminal output.';
    } else {
      explanation = 'The request failed.';
    }

    throw Exception(
      '$operation failed (HTTP $code). $explanation '
      'Backend response: ${_shortBody(body)}',
    );
  }

  Future<http.Response> _send(
    Future<http.Response> Function() request,
    String operation,
  ) async {
    try {
      final response = await request().timeout(_normalTimeout);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        _throwHttpError(operation, response);
      }

      return response;
    } on TimeoutException {
      throw Exception(
        '$operation timed out. Check that Spring Boot is running '
        'and that USB port forwarding is active.',
      );
    } on SocketException catch (e) {
      throw Exception(
        'Cannot connect to Spring Boot. Start the backend and run '
        '`adb reverse tcp:8080 tcp:8080`. Details: $e',
      );
    } on http.ClientException catch (e) {
      throw Exception(
        'Network request failed. Check the backend address and USB '
        'connection. Details: $e',
      );
    }
  }

  /// Check a URL using the Spring Boot phishing endpoint.
  ///
  /// Existing calls using checkPhishingUrl(url) remain valid.
  /// Pass the Firebase token if this endpoint is protected.
  Future<Map<String, dynamic>> checkPhishingUrl(
    String url, {
    String? idToken,
  }) async {
    final response = await _send(
      () => http.post(
        Uri.parse('$baseUrl/phishing/check'),
        headers: _headers(idToken: idToken, json: true),
        body: jsonEncode({'url': url.trim()}),
      ),
      'Phishing URL check',
    );

    return _decodeJson(response);
  }

  /// Extract screenshot text through Spring Boot -> Flask -> Tesseract.
  /// Spring Boot expects multipart/form-data with the field "file".
  Future<Map<String, dynamic>> extractTextFromImage(
    File imageFile,
    String idToken,
  ) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/ocr/extract'),
      );

      request.headers.addAll(_headers(idToken: idToken));
      request.files.add(
        await http.MultipartFile.fromPath('file', imageFile.path),
      );

      final streamed = await request.send().timeout(_uploadTimeout);
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        _throwHttpError('Screenshot OCR', response);
      }

      return _decodeJson(response);
    } on TimeoutException {
      throw Exception(
        'Screenshot OCR timed out. Check Spring Boot and Flask on port 5000.',
      );
    } on SocketException catch (e) {
      throw Exception(
        'Could not connect while uploading the screenshot. Details: $e',
      );
    } on http.ClientException catch (e) {
      throw Exception('Screenshot OCR network error: $e');
    }
  }

  /// Upload already-encrypted evidence.
  /// The server expects multipart fields: file, iv, fileType.
  Future<Map<String, dynamic>> uploadEvidence(
    File file,
    String iv,
    String fileType,
    String idToken,
  ) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/evidence'),
      );

      request.headers.addAll(_headers(idToken: idToken));
      request.fields['iv'] = iv;
      request.fields['fileType'] = fileType;
      request.files.add(await http.MultipartFile.fromPath('file', file.path));

      final streamed = await request.send().timeout(_uploadTimeout);
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        _throwHttpError('Evidence upload', response);
      }

      return _decodeJson(response);
    } on TimeoutException {
      throw Exception('Evidence upload timed out.');
    } on SocketException catch (e) {
      throw Exception('Cannot connect to the evidence API: $e');
    } on http.ClientException catch (e) {
      throw Exception('Evidence upload network error: $e');
    }
  }

  /// Submit an incident to Spring Boot.
  Future<Map<String, dynamic>> submitIncident(
    String category,
    String description,
    double latitude,
    double longitude,
    String idToken,
  ) async {
    final response = await _send(
      () => http.post(
        Uri.parse('$baseUrl/incidents'),
        headers: _headers(idToken: idToken, json: true),
        body: jsonEncode({
          'category': category,
          'description': description,
          'latitude': latitude,
          'longitude': longitude,
        }),
      ),
      'Incident submission',
    );

    return _decodeJson(response);
  }

  /// Trigger a backend SOS record.
  /// This is separate from the Firestore SOS flow in the SOS screen.
  Future<Map<String, dynamic>> triggerSos(
    double latitude,
    double longitude,
    String idToken,
  ) async {
    final response = await _send(
      () => http.post(
        Uri.parse('$baseUrl/sos/trigger'),
        headers: _headers(idToken: idToken, json: true),
        body: jsonEncode({'latitude': latitude, 'longitude': longitude}),
      ),
      'Backend SOS request',
    );

    return _decodeJson(response);
  }

  /// Retrieve the current user's incidents.
  /// This assumes the backend exposes GET /api/incidents/mine.
  Future<List<dynamic>> getMyIncidents(String idToken) async {
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/incidents/mine'),
        headers: _headers(idToken: idToken),
      ),
      'Load my incidents',
    );

    final body = response.body.trim();
    if (body.isEmpty) return <dynamic>[];

    final decoded = jsonDecode(body);

    if (decoded is List) return decoded;

    if (decoded is Map<String, dynamic>) {
      final data = decoded['data'] ?? decoded['incidents'];
      if (data is List) return data;
    }

    throw Exception('My Incidents received an unexpected response format.');
  }

  /// Retrieve evidence metadata for the signed-in user.
  /// This assumes the backend exposes GET /api/evidence/mine.
  Future<List<dynamic>> getMyEvidence(String idToken) async {
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/evidence/mine'),
        headers: _headers(idToken: idToken),
      ),
      'Load evidence vault',
    );

    final body = response.body.trim();
    if (body.isEmpty) return <dynamic>[];

    final decoded = jsonDecode(body);

    if (decoded is List) return decoded;

    if (decoded is Map<String, dynamic>) {
      final data = decoded['data'] ?? decoded['evidence'];
      if (data is List) return data;
    }

    throw Exception('Evidence Vault received an unexpected response format.');
  }

  /// Retrieve encrypted evidence payload and IV for a specific evidence ID.
  Future<Map<String, dynamic>> downloadEvidence(
    String evidenceId,
    String idToken,
  ) async {
    final response = await _send(
      () => http.get(
        Uri.parse('$baseUrl/evidence/$evidenceId'),
        headers: _headers(idToken: idToken),
      ),
      'Download evidence',
    );

    return _decodeJson(response);
  }

  /// Get directions from Google Directions API.
  ///
  /// Note: Google Maps API key restrictions, billing, and API status
  /// are controlled in Google Cloud, not by the Spring Boot backend.
  Future<Map<String, dynamic>> getDirections(
    double originLat,
    double originLng,
    double destLat,
    double destLng,
    String googleApiKey,
  ) async {
    final uri = Uri.https('maps.googleapis.com', '/maps/api/directions/json', {
      'origin': '$originLat,$originLng',
      'destination': '$destLat,$destLng',
      'key': googleApiKey,
    });

    try {
      final response = await http
          .get(uri, headers: _headers())
          .timeout(_normalTimeout);

      if (response.statusCode != 200) {
        _throwHttpError('Google Directions', response);
      }

      return _decodeJson(response);
    } on TimeoutException {
      throw Exception('Google Directions request timed out.');
    } on SocketException catch (e) {
      throw Exception('Could not connect to Google Directions: $e');
    } on http.ClientException catch (e) {
      throw Exception('Google Directions network error: $e');
    }
  }
}

class TimeoutException implements Exception {
  final String message;

  TimeoutException(this.message);

  @override
  String toString() => message;
}
