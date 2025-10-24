import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart' hide EmailVerificationScreen;
import '../../config/firebase_config.dart';
import '../../services/user_data_provider.dart';
import 'email_verification_screen.dart';
import '../home/home_page.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    _setDefaultPhotoIfNeeded();
    _loadUserDataIfAuthenticated();
  }

  Future<void> _loadUserDataIfAuthenticated() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && user.emailVerified) {
      try {
        await UserDataProvider().loadUserData();
        print('✓ User data loaded on app start');
      } catch (e) {
        print('✗ Error loading user data on app start: $e');
      }
    }
  }

  Future<void> _setDefaultPhotoIfNeeded() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && (user.photoURL == null || user.photoURL!.isEmpty)) {
      try {
        await user.updatePhotoURL(FirebaseConfig.defaultPhotoURL);
        await user.reload();
      } catch (e) {
        print('Error setting default photo: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return SignInScreen(
            providers: [
              EmailAuthProvider(),
            ],
            actions: [
              AuthStateChangeAction<SignedIn>((context, state) async {
                // Log bearer token for testing
                try {
                  final idToken = await state.user?.getIdToken();
                  print('========================================');
                  print('BEARER TOKEN (for testing):');
                  print(idToken);
                  print('========================================');
                } catch (e) {
                  print('Error getting ID token: $e');
                }

                // Load user data immediately after sign-in
                // This creates a record on the backend database
                try {
                  await UserDataProvider().loadUserData();
                  print('✓ User data loaded on sign-in');
                } catch (e) {
                  print('✗ Error loading user data on sign-in: $e');
                }
              }),
              AuthStateChangeAction<UserCreated>((context, state) async {
                // Set default profile photo
                try {
                  await state.credential.user!.updatePhotoURL(FirebaseConfig.defaultPhotoURL);
                } catch (e) {
                  print('Error setting default photo: $e');
                }

                // Only send email on sign-up (UserCreated), not sign-in
                if (!state.credential.user!.emailVerified) {
                  try {
                    await state.credential.user!.sendEmailVerification(
                      ActionCodeSettings(
                        url: FirebaseConfig.appURL,
                        handleCodeInApp: true,
                      ),
                    );
                    print('Verification email sent to ${state.credential.user!.email}');
                  } catch (e) {
                    print('Error sending verification email: $e');
                  }
                }
              }),
            ],
            headerBuilder: (context, constraints, shrinkOffset) {
              return Padding(
                padding: const EdgeInsets.all(40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Riff',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 40,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Start saving smarter',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        color: Colors.grey.shade600,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        }

        // Check if email is verified
        if (!snapshot.data!.emailVerified) {
          return const EmailVerificationScreen();
        }

        return const HomePage();
      },
    );
  }
}
