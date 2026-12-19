# study_planner

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Run in Chrome

The app uses SQLite through `sqflite` on mobile and the Web SQLite backend in
Chrome. Web data is stored in IndexedDB for the current browser origin, so
changing the host or port opens a separate database.

The Web backend requires `web/sqlite3.wasm` and `web/sqflite_sw.js`. These files
are included in the project. If they need to be regenerated after updating
dependencies, run:

```shell
dart run sqflite_common_ffi_web:setup
```

Then launch the app with `flutter run -d chrome`.
