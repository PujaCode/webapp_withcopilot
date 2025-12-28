import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:webapp_withcopilot/services/auth_service.dart';
import 'package:webapp_withcopilot/viewmodels/auth_viewmodel.dart';

// Generate mocks
@GenerateMocks([AuthService])
import 'auth_viewmodel_test.mocks.dart';

void main() {
  late AuthViewModel authViewModel;
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
    authViewModel = AuthViewModel(authService: mockAuthService);
  });

  group('AuthViewModel', () {
    test('initial state', () {
      expect(authViewModel.isLoggedIn, false);
      expect(authViewModel.token, null);
      expect(authViewModel.isLoading, false);
      expect(authViewModel.errorMessage, null);
    });

    test('login success', () async {
      when(
        mockAuthService.login('user', 'pass'),
      ).thenAnswer((_) async => {'success': true, 'token': 'fake-token'});

      await authViewModel.login('user', 'pass');

      expect(authViewModel.isLoggedIn, true);
      expect(authViewModel.token, 'fake-token');
      expect(authViewModel.isLoading, false);
      expect(authViewModel.errorMessage, null);
    });

    test('login failure - API error', () async {
      when(
        mockAuthService.login('user', 'pass'),
      ).thenThrow(Exception('Network error'));

      await authViewModel.login('user', 'pass');

      expect(authViewModel.isLoggedIn, false);
      expect(authViewModel.token, null);
      expect(authViewModel.isLoading, false);
      expect(authViewModel.errorMessage, 'Exception: Network error');
    });

    test('login failure - unsuccessful response', () async {
      when(mockAuthService.login('user', 'pass')).thenAnswer(
        (_) async => {'success': false, 'message': 'Invalid credentials'},
      );

      await authViewModel.login('user', 'pass');

      expect(authViewModel.isLoggedIn, false);
      expect(authViewModel.token, null);
      expect(authViewModel.isLoading, false);
      expect(authViewModel.errorMessage, 'Invalid credentials');
    });

    test('logout', () async {
      // First login
      when(
        mockAuthService.login('user', 'pass'),
      ).thenAnswer((_) async => {'success': true, 'token': 'fake-token'});
      await authViewModel.login('user', 'pass');
      expect(authViewModel.isLoggedIn, true);

      // Then logout
      when(mockAuthService.logout('fake-token')).thenAnswer((_) async => {});

      await authViewModel.logout();

      expect(authViewModel.isLoggedIn, false);
      expect(authViewModel.token, null);
      expect(authViewModel.errorMessage, null);
    });

    test('loading state during login', () async {
      when(mockAuthService.login('user', 'pass')).thenAnswer((_) async {
        await Future.delayed(Duration(milliseconds: 100));
        return {'success': true, 'token': 'fake-token'};
      });

      final future = authViewModel.login('user', 'pass');
      expect(authViewModel.isLoading, true);

      await future;
      expect(authViewModel.isLoading, false);
    });
  });
}
