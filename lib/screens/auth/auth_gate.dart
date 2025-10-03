import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' hide EmailAuthProvider;
import 'package:firebase_ui_auth/firebase_ui_auth.dart' hide EmailVerificationScreen;
import '../../config/firebase_config.dart';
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
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.local_fire_department,
                      size: 100,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Welcome to Firepit Demo',
                      style: Theme.of(context).textTheme.headlineMedium,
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
