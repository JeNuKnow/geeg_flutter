import 'package:firebase_auth/firebase_auth.dart';
import 'package:geeg_flutter/listings_database.dart';
import 'package:geeg_flutter/listings.dart';

class Auth {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final AccountsDatabase accountsDatabase = AccountsDatabase();

  User? get currentUser => _firebaseAuth.currentUser;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      print('Sign-in error: $e');
      throw FirebaseAuthException(
        code: 'sign-in-failed',
        message: 'Failed to sign in. Please check your credentials.',
      );
    }
  }

  Future<void> createUserWithEmailAndPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = _firebaseAuth.currentUser;
      if (user != null) {
        await user.updateDisplayName(name);
      }

      await _storeUserLoginInfo();
    } catch (e) {
      print('Sign-up error: $e');
      throw FirebaseAuthException(
        code: 'sign-up-failed',
        message: 'Failed to register. Please try again.',
      );
    }
  }

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
  }

  Future<void> _storeUserLoginInfo() async {
    User? user = _firebaseAuth.currentUser;
    if (user != null) {
      Accounts? existingUser = await accountsDatabase.getUserByEmail(user.email ?? '');

      if (existingUser == null) {
        Accounts newUser = Accounts(
          displayName2: user.displayName ?? "Unknown",
          emailAddress: user.email ?? "No Email",
        );

        await accountsDatabase.createAccount(newUser);
      }
    }
  }
}
