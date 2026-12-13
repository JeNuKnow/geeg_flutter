import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geeg_flutter/theme/theme.dart';
import '../auth.dart';
import 'package:geeg_flutter/pages/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  String? errorMessage = '';
  bool isLogin = true;

  final TextEditingController _controllerEmail = TextEditingController();
  final TextEditingController _controllerPassword = TextEditingController();
  final TextEditingController _controllerConfirmPassword = TextEditingController();
  final TextEditingController _controllerName = TextEditingController();

  final FocusNode _emailFocusNode = FocusNode();
  final FocusNode _passwordFocusNode = FocusNode();
  final FocusNode _confirmPasswordFocusNode = FocusNode();
  final FocusNode _nameFocusNode = FocusNode();

  @override
  void dispose() {
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  Future<void> signInWithEmailAndPassword() async {
    try {
      await Auth().signInWithEmailAndPassword(
        email: _controllerEmail.text,
        password: _controllerPassword.text,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const HomePage(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message;
      });
    }
  }

  Future<void> createUserWithEmailAndPassword() async {
    if (_controllerPassword.text.length < 6) {
      setState(() {
        errorMessage = 'Password must be at least 6 characters long.';
      });
      return;
    }

    if (_controllerPassword.text != _controllerConfirmPassword.text) {
      setState(() {
        errorMessage = 'Passwords do not match.';
      });
      return;
    }

    try {
      final currentContext = context;
      await Auth().createUserWithEmailAndPassword(
        email: _controllerEmail.text,
        password: _controllerPassword.text,
        name: _controllerName.text,
      );

      if (!context.mounted) return;
      Navigator.pushReplacement(
        currentContext,
        MaterialPageRoute(
          builder: (context) => const HomePage(),
        ),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        errorMessage = e.message;
      });
    }
  }

  Widget _entryField(String title, TextEditingController controller, FocusNode focusNode, {bool isPassword = false}) {
  return Container(
    margin: const EdgeInsets.symmetric(vertical: 10),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      border: Border.all(
        color: focusNode.hasFocus ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.tertiary,
        width: 2,
      ),
      borderRadius: BorderRadius.circular(10),
    ),
    child: TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: isPassword,
      decoration: InputDecoration(
        labelText: title,
        labelStyle: TextStyle(
          fontFamily: 'Helvetica Neue',
          color: focusNode.hasFocus ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.tertiary,
        ),
        border: InputBorder.none,
      ),
      style: TextStyle(
        color: focusNode.hasFocus ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.tertiary,
      ),
      onChanged: (value) {
        setState(() {
        });
      },
    ),
  );
}

  Widget _errorMessage() {
    return Text(
      errorMessage == '' ? '' : 'Error: $errorMessage',
      style: const TextStyle(color: Colors.red, fontFamily: 'Helvetica Neue'),
    );
  }

  Widget _submitButton() {
    return ElevatedButton(
      onPressed: isLogin ? signInWithEmailAndPassword : createUserWithEmailAndPassword,
      style: ElevatedButton.styleFrom(
        backgroundColor: accentColor,
      ),
      child: Text(isLogin ? 'Login' : 'Register', style: TextStyle(fontFamily: 'Helvetica Neue', fontSize: 16, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.secondary)),
    );
  }

  Widget _loginOrRegisterButton() {
    return TextButton(
      onPressed: () {
        setState(() {
          isLogin = !isLogin;
          errorMessage = '';
        });
      },
      child: Text(isLogin ? 'Register instead' : 'Login instead', style: TextStyle(fontFamily: 'Helvetica Neue', fontSize: 16, color: Theme.of(context).colorScheme.secondary)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            height: MediaQuery.of(context).size.height,
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const Spacer(flex: 2),
                const Text(
                  'Welcome to GEEG',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'Futura',
                    fontSize: 48,
                    color: accentColor,
                  ),
                ),
                const Spacer(flex: 1),
                if (!isLogin)
                  _entryField('Name', _controllerName, _nameFocusNode),

                _entryField('Email', _controllerEmail, _emailFocusNode),
                _entryField('Password', _controllerPassword, _passwordFocusNode, isPassword: true),
                if (!isLogin)
                  _entryField('Confirm Password', _controllerConfirmPassword, _confirmPasswordFocusNode, isPassword: true),
                _errorMessage(),
                _submitButton(),
                const Spacer(flex: 1),
                _loginOrRegisterButton(),
                const Spacer(flex: 2),
              ],
            ),
          ),
        ),
      ),
    );
  }
}