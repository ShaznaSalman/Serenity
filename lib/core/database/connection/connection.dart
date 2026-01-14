/// Opens the app's database: a SQLite file on devices, WebAssembly SQLite in
/// the browser's own storage on the web.
library;

export 'native.dart' if (dart.library.js_interop) 'web.dart';
