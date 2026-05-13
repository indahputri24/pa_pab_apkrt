import '../../data/providers/storage_provider.dart';

class SessionService {
  static final SessionService _instance = SessionService._internal();
  factory SessionService() => _instance;
  SessionService._internal();

  final _storage = StorageProvider();

  static const _kLoggedUser = 'logged_user';
  static const _kBiometricEnabled = 'biometric_enabled';
  static const _kFaceEnabled = 'face_enabled';
  static const _kFingerprintEnabled = 'fingerprint_enabled';
  static const _kRememberLogin = 'remember_login';

  Future<void> saveLoggedUser({
    required String nik,
    required String nama,
    required bool isAdmin,
    int? idPenduduk,
    String? fotoUrl,
  }) async {
    await _storage.write(_kLoggedUser, {
      'nik': nik,
      'nama': nama,
      'is_admin': isAdmin,
      'id_penduduk': idPenduduk,
      'foto_url': fotoUrl,
    });
  }

  Map<String, dynamic>? get loggedUser =>
      _storage.read<Map<String, dynamic>>(_kLoggedUser);

  bool get hasSession => loggedUser != null;
  bool get isAdmin => loggedUser?['is_admin'] == true;

  bool get biometricEnabled =>
      _storage.read<bool>(_kBiometricEnabled) ?? false;

  Future<void> setBiometricEnabled(bool value) =>
      _storage.write(_kBiometricEnabled, value);

  bool get faceEnabled =>
      _storage.read<bool>(_kFaceEnabled) ?? false;

  Future<void> setFaceEnabled(bool value) =>
      _storage.write(_kFaceEnabled, value);

  bool get fingerprintEnabled =>
      _storage.read<bool>(_kFingerprintEnabled) ?? false;

  Future<void> setFingerprintEnabled(bool value) =>
      _storage.write(_kFingerprintEnabled, value);

  bool get rememberLogin =>
      _storage.read<bool>(_kRememberLogin) ?? true;

  Future<void> setRememberLogin(bool value) =>
      _storage.write(_kRememberLogin, value);

  Future<void> logout() async {
    await _storage.clearAll();
  }
}