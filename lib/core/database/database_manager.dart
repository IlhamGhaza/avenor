import 'app_database.dart';
import '../security/secure_store.dart';

/// Manages the lifecycle of the per-user/org encrypted [AppDatabase] (ADR-016).
class DatabaseManager {
  DatabaseManager({
    required SecureStore secureStore,
    this.useInMemoryForTests = false,
  }) : _secureStore = secureStore;

  final SecureStore _secureStore;
  final bool useInMemoryForTests;

  AppDatabase? _db;
  String? _currentScope;

  bool get isOpen => _db != null;

  AppDatabase get db {
    final current = _db;
    if (current == null) {
      throw StateError('AppDatabase accessed before openFor(userId, orgId)');
    }
    return current;
  }

  Future<AppDatabase> openFor({
    required String userId,
    required String organizationId,
  }) async {
    final scope = '$userId:$organizationId';
    if (_db != null && _currentScope == scope) {
      return _db!;
    }
    await close();
    final opened = useInMemoryForTests
        ? AppDatabase.memory()
        : await AppDatabase.openEncrypted(
            userId: userId,
            organizationId: organizationId,
            secureStore: _secureStore,
          );
    _db = opened;
    _currentScope = scope;
    return opened;
  }

  Future<void> close() async {
    final current = _db;
    _db = null;
    _currentScope = null;
    if (current != null) {
      await current.close();
    }
  }
}
