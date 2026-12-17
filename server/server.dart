// A minimal REST server for the app. Run it with: dart run server/server.dart
//
//   GET    /plants        list
//   GET    /plants/{id}   one
//   POST   /plants        create
//   PUT    /plants/{id}   update
//   DELETE /plants/{id}   delete
import 'dart:convert';
import 'dart:io';

final File _file = File.fromUri(Platform.script.resolve('plants.json'));
final List<Map<String, dynamic>> _plants = [];
int _nextId = 1;

Future<void> main() async {
  _load();
  final server = await HttpServer.bind(InternetAddress.anyIPv4, 8080);
  stdout.writeln('Server running on http://localhost:8080/plants');

  await for (final request in server) {
    try {
      await _handle(request);
    } on FormatException {
      await _send(request, HttpStatus.badRequest, {'error': 'Invalid JSON'});
    } catch (e) {
      stderr.writeln(e);
      await _send(request, HttpStatus.internalServerError, {'error': '$e'});
    }
  }
}

Future<void> _handle(HttpRequest request) async {
  // CORS headers, needed when the app runs in Chrome.
  request.response.headers
    ..add('Access-Control-Allow-Origin', '*')
    ..add('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS')
    ..add('Access-Control-Allow-Headers', 'Content-Type');

  final method = request.method;
  if (method == 'OPTIONS') return _send(request, HttpStatus.noContent);

  final path = request.uri.pathSegments.where((s) => s.isNotEmpty).toList();
  if (path.isEmpty || path.first != 'plants' || path.length > 2) {
    return _send(request, HttpStatus.notFound, {'error': 'Not found'});
  }

  if (path.length == 1) {
    if (method == 'GET') return _send(request, HttpStatus.ok, _plants);
    if (method == 'POST') {
      final plant = await _readPlant(request);
      if (plant == null) return _invalid(request);
      plant['id'] = '${_nextId++}';
      _plants.add(plant);
      _save();
      return _send(request, HttpStatus.created, plant);
    }
  } else {
    final index = _plants.indexWhere((b) => b['id'] == path[1]);
    if (index == -1) {
      return _send(request, HttpStatus.notFound, {'error': 'Plant not found'});
    }
    if (method == 'GET') return _send(request, HttpStatus.ok, _plants[index]);
    if (method == 'PUT') {
      final plant = await _readPlant(request);
      if (plant == null) return _invalid(request);
      plant['id'] = path[1];
      _plants[index] = plant;
      _save();
      return _send(request, HttpStatus.ok, plant);
    }
    if (method == 'DELETE') {
      _plants.removeAt(index);
      _save();
      return _send(request, HttpStatus.noContent);
    }
  }
  return _send(request, HttpStatus.methodNotAllowed, {'error': 'Not allowed'});
}

/// Returns null if the body is not a valid plant.
Future<Map<String, dynamic>?> _readPlant(HttpRequest request) async {
  final body = jsonDecode(await utf8.decoder.bind(request).join());
  if (body is! Map<String, dynamic> ||
      body['name'] is! String ||
      body['location'] is! String ||
      body['waterDays'] is! int ||
      body['isIndoor'] is! bool) {
    return null;
  }
  return {
    'name': body['name'],
    'location': body['location'],
    'waterDays': body['waterDays'],
    'isIndoor': body['isIndoor'],
  };
}

Future<void> _invalid(HttpRequest request) =>
    _send(request, HttpStatus.badRequest, {'error': 'Invalid plant'});

Future<void> _send(HttpRequest request, int status, [Object? body]) async {
  request.response.statusCode = status;
  if (body != null) {
    request.response.headers.contentType = ContentType.json;
    request.response.write(jsonEncode(body));
  }
  await request.response.close();
}

void _load() {
  if (!_file.existsSync()) return;
  final data = jsonDecode(_file.readAsStringSync()) as Map<String, dynamic>;
  _nextId = data['nextId'] as int;
  _plants.addAll((data['plants'] as List).cast<Map<String, dynamic>>());
}

void _save() {
  _file.writeAsStringSync(jsonEncode({'nextId': _nextId, 'plants': _plants}));
}
