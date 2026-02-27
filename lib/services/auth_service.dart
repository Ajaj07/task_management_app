import '../models/user_model.dart';

/// Mock Authentication Service.
/// Simulates login/register API calls.
class AuthService {
  Future<void> _simulateDelay() async {
    await Future.delayed(const Duration(milliseconds: 1000));
  }

  /// POST /auth/login
  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    await _simulateDelay();

    // Mock validation
    if (email.isEmpty || password.isEmpty) {
      throw Exception('Email and password are required');
    }

    if (password.length < 6) {
      throw Exception('Invalid credentials');
    }

    // Return mock user
    return UserModel(
      id: 'user_001',
      name: email.split('@').first,
      email: email,
      token: 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
    );
  }

  /// POST /auth/register
  Future<UserModel> register({
    required String name,
    required String email,
    required String password,
  }) async {
    await _simulateDelay();

    // Mock validation
    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      throw Exception('All fields are required');
    }

    if (password.length < 6) {
      throw Exception('Password must be at least 6 characters');
    }

    // Return mock user
    return UserModel(
      id: 'user_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      email: email,
      token: 'mock_jwt_token_${DateTime.now().millisecondsSinceEpoch}',
    );
  }
}
