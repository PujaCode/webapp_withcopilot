import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:provider/provider.dart';
import 'package:webapp_withcopilot/services/auth_service.dart';
import 'package:webapp_withcopilot/viewmodels/auth_viewmodel.dart';
import 'package:webapp_withcopilot/views/login_screen.dart';

// Generate mocks
@GenerateMocks([AuthService])
import 'login_screen_test.mocks.dart';

void main() {
  late MockAuthService mockAuthService;

  setUp(() {
    mockAuthService = MockAuthService();
  });

  Widget createWidgetUnderTest(
    AuthViewModel authViewModel, {
    Size? screenSize,
  }) {
    return MaterialApp(
      home: screenSize != null
          ? MediaQuery(
              data: MediaQueryData(size: screenSize),
              child: ChangeNotifierProvider<AuthViewModel>.value(
                value: authViewModel,
                child: LoginScreen(),
              ),
            )
          : ChangeNotifierProvider<AuthViewModel>.value(
              value: authViewModel,
              child: LoginScreen(),
            ),
    );
  }

  group('LoginScreen', () {
    testWidgets('renders login form', (WidgetTester tester) async {
      final authViewModel = AuthViewModel(authService: mockAuthService);
      await tester.pumpWidget(createWidgetUnderTest(authViewModel));

      expect(find.text('Login'), findsNWidgets(2)); // title and button
      expect(find.byType(TextField), findsNWidgets(2)); // username and password
      expect(find.byType(ElevatedButton), findsOneWidget);
    });

    testWidgets('shows loading indicator during login', (
      WidgetTester tester,
    ) async {
      final authViewModel = AuthViewModel(authService: mockAuthService);

      when(mockAuthService.login(any, any)).thenAnswer((_) async {
        await Future.delayed(Duration(milliseconds: 100));
        return {'success': true, 'token': 'token'};
      });

      await tester.pumpWidget(createWidgetUnderTest(authViewModel));

      // Enter credentials
      await tester.enterText(find.byType(TextField).at(0), 'user');
      await tester.enterText(find.byType(TextField).at(1), 'pass');

      // Tap login
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump(); // Start loading

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(ElevatedButton),
          matching: find.text('Login'),
        ),
        findsNothing,
      ); // Button text hidden

      await tester.pumpAndSettle(); // Wait for completion

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(
        find.descendant(
          of: find.byType(ElevatedButton),
          matching: find.text('Login'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('displays error message on login failure', (
      WidgetTester tester,
    ) async {
      final authViewModel = AuthViewModel(authService: mockAuthService);

      when(
        mockAuthService.login(any, any),
      ).thenThrow(Exception('Login failed'));

      await tester.pumpWidget(createWidgetUnderTest(authViewModel));

      // Enter credentials
      await tester.enterText(find.byType(TextField).at(0), 'user');
      await tester.enterText(find.byType(TextField).at(1), 'pass');

      // Tap login
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.text('Exception: Login failed'), findsOneWidget);
    });

    testWidgets('calls login with entered credentials', (
      WidgetTester tester,
    ) async {
      final authViewModel = AuthViewModel(authService: mockAuthService);

      when(
        mockAuthService.login('testuser', 'testpass'),
      ).thenAnswer((_) async => {'success': true, 'token': 'token'});

      await tester.pumpWidget(createWidgetUnderTest(authViewModel));

      // Enter credentials
      await tester.enterText(find.byType(TextField).at(0), 'testuser');
      await tester.enterText(find.byType(TextField).at(1), 'testpass');

      // Tap login
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      verify(mockAuthService.login('testuser', 'testpass')).called(1);
    });

    testWidgets('responsive layout - wide screen', (WidgetTester tester) async {
      final authViewModel = AuthViewModel(authService: mockAuthService);

      await tester.pumpWidget(
        createWidgetUnderTest(authViewModel, screenSize: Size(800, 600)),
      );

      final container = tester.widget<Container>(find.byType(Container).first);
      final width = (container.constraints!.maxWidth);
      expect(width, 400); // Should be 400 for wide screen
    });

    testWidgets('responsive layout - narrow screen', (
      WidgetTester tester,
    ) async {
      final authViewModel = AuthViewModel(authService: mockAuthService);

      await tester.pumpWidget(
        createWidgetUnderTest(authViewModel, screenSize: Size(400, 600)),
      );

      final container = tester.widget<Container>(find.byType(Container).first);
      final width = (container.constraints!.maxWidth);
      expect(width, 400 * 0.8); // Should be 80% of screen width
    });
  });
}
