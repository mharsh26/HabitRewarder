import 'package:uuid/uuid.dart';

typedef IdGenerator = String Function();

const Uuid _uuid = Uuid();

/// Generates globally unique UUID v4 identifiers for cross-platform safety.
String generateUuid() => _uuid.v4();
