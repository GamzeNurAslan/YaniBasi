import 'app/bootstrap.dart';
import 'core/storage/local_store.dart';

Future<void> main() => bootstrap(
  overrides: [localStoreProvider.overrideWithValue(FileLocalStore())],
);
