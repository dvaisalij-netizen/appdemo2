import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'backend.dart';

/// Offline-safe backend used when Firebase is not configured.
/// Passwords are stored as salted SHA-256 hashes, and all data stays on device.
class LocalBackend implements AppBackend {
  LocalBackend(this._prefs);

  final SharedPreferences _prefs;
  final StreamController<BackendAccount?> _controller =
      StreamController<BackendAccount?>.broadcast();
  BackendAccount? _current;

  static const _accountsKey = 'costflow_local_accounts_v1';
  static const _sessionKey = 'costflow_local_session_v1';
  static const _dataPrefix = 'costflow_local_data_v1_';

  @override
  bool get isCloud => false;

  @override
  BackendAccount? get currentAccount => _current;

  @override
  Stream<BackendAccount?> get authStateChanges => _controller.stream;

  @override
  Future<void> init() async {
    final accounts = _readAccounts();
    final session = _prefs.getString(_sessionKey);
    if (session != null && accounts.containsKey(session)) {
      _current = _accountFrom(accounts[session]!);
    } else {
      _current = null;
    }
    _controller.add(_current);
  }

  Map<String, Map<String, dynamic>> _readAccounts() {
    final raw = _prefs.getString(_accountsKey);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return {
          for (final e in decoded.entries)
            e.key.toString():
                Map<String, dynamic>.from(e.value as Map<dynamic, dynamic>),
        };
      }
    } catch (_) {
      // Corrupted prefs are treated as empty.
    }
    return {};
  }

  Future<void> _writeAccounts(Map<String, Map<String, dynamic>> accounts) =>
      _prefs.setString(_accountsKey, jsonEncode(accounts));

  BackendAccount _accountFrom(Map<String, dynamic> account) {
    return BackendAccount(
      uid: account['uid'] as String? ?? '',
      email: account['email'] as String?,
      name: account['name'] as String?,
    );
  }

  String _hash(String salt, String password) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();

  String _newSalt() {
    final random = Random.secure();
    return List.generate(16, (_) => random.nextInt(256))
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
  }

  @override
  Future<void> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final accounts = _readAccounts();
    if (accounts.containsKey(normalized)) {
      throw UserFacingException(
        'This email is already registered. Please sign in.',
      );
    }
    final uid = 'local_${DateTime.now().microsecondsSinceEpoch}';
    final salt = _newSalt();
    accounts[normalized] = {
      'uid': uid,
      'name': name.trim(),
      'email': normalized,
      'salt': salt,
      'hash': _hash(salt, password),
      'createdAt': DateTime.now().toIso8601String(),
    };
    await _writeAccounts(accounts);
    await _prefs.setString(_sessionKey, normalized);
    _current = _accountFrom(accounts[normalized]!);
    _controller.add(_current);
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final accounts = _readAccounts();
    final account = accounts[normalized];
    if (account == null) {
      throw UserFacingException('No account found for this email.');
    }
    final hash = _hash(account['salt'] as String? ?? '', password);
    if (hash != account['hash']) {
      throw UserFacingException('Incorrect email or password.');
    }
    await _prefs.setString(_sessionKey, normalized);
    _current = _accountFrom(account);
    _controller.add(_current);
  }

  @override
  Future<void> signOut() async {
    await _prefs.remove(_sessionKey);
    _current = null;
    _controller.add(null);
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    final normalized = email.trim().toLowerCase();
    final accounts = _readAccounts();
    if (!accounts.containsKey(normalized)) {
      throw UserFacingException('No account found for this email.');
    }
    throw UserFacingException(
      'Password reset emails require Firebase. '
      'Connect Firebase or use Change Password in Profile settings.',
    );
  }

  @override
  Future<void> updateDisplayName(String name) async {
    final session = _prefs.getString(_sessionKey);
    final accounts = _readAccounts();
    if (session == null || !accounts.containsKey(session)) {
      throw UserFacingException('Please sign in again.');
    }
    accounts[session]!['name'] = name.trim();
    await _writeAccounts(accounts);
    _current = _accountFrom(accounts[session]!);
    _controller.add(_current);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final session = _prefs.getString(_sessionKey);
    final accounts = _readAccounts();
    if (session == null || !accounts.containsKey(session)) {
      throw UserFacingException('Please sign in again.');
    }
    final account = accounts[session]!;
    if (_hash(account['salt'] as String? ?? '', currentPassword) !=
        account['hash']) {
      throw UserFacingException('Current password is incorrect.');
    }
    final salt = _newSalt();
    account['salt'] = salt;
    account['hash'] = _hash(salt, newPassword);
    await _writeAccounts(accounts);
  }

  @override
  Future<void> updateEmail(String newEmail) async {
    final session = _prefs.getString(_sessionKey);
    final accounts = _readAccounts();
    if (session == null || !accounts.containsKey(session)) {
      throw UserFacingException('Please sign in again.');
    }
    final normalized = newEmail.trim().toLowerCase();
    if (accounts.containsKey(normalized)) {
      throw UserFacingException('This email is already registered.');
    }
    final account = accounts.remove(session)!;
    account['email'] = normalized;
    accounts[normalized] = account;
    await _writeAccounts(accounts);
    await _prefs.setString(_sessionKey, normalized);
    final existingData = _prefs.getString('$_dataPrefix${account['uid']}');
    if (existingData != null) {
      await _prefs.setString('$_dataPrefix${account['uid']}', existingData);
    }
    _current = _accountFrom(account);
    _controller.add(_current);
  }

  @override
  Future<void> deleteAccount() async {
    final session = _prefs.getString(_sessionKey);
    final accounts = _readAccounts();
    if (session != null && accounts.containsKey(session)) {
      final account = accounts.remove(session)!;
      await _writeAccounts(accounts);
      await _prefs.remove('$_dataPrefix${account['uid']}');
    }
    await _prefs.remove(_sessionKey);
    _current = null;
    _controller.add(null);
  }

  @override
  Future<Map<String, dynamic>?> loadUserData(String uid) async {
    final raw = _prefs.getString('$_dataPrefix$uid');
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return null;
    }
    return null;
  }

  @override
  Future<void> saveUserData(String uid, Map<String, dynamic> data) async {
    await _prefs.setString('$_dataPrefix$uid', jsonEncode(data));
  }

  @override
  Future<void> deleteUserData(String uid) async {
    await _prefs.remove('$_dataPrefix$uid');
  }
}
