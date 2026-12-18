import 'package:flutter/material.dart';

import 'map.dart';
import 'config.dart';

class LoginPage extends StatefulWidget {
  final ProjectConfig config;

  const LoginPage({super.key, required this.config});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController usernameController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  void login() {
    String username = usernameController.text;
    String password = passwordController.text;

    if (username == 'admin' && password == '1234') {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Ok')));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MapPage(config: widget.config)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nieprawidłowe dane logowania')),
      );
    }
  }

  Future<void> showHelpQuestion() async {
    String answer = '';

    final bool? correct = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Pytanie pomocnicze'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Jakie jest imię Twojego pierwszego zwierzaka?'),
              const SizedBox(height: 20),
              TextField(
                onChanged: (value) {
                  answer = value;
                },
                decoration: const InputDecoration(
                  labelText: 'Odpowiedź',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Anuluj'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  answer.trim().toLowerCase() == 'reksio',
                );
              },
              child: const Text('Sprawdź'),
            ),
          ],
        );
      },
    );

    if (!mounted || correct == null) return;

    if (correct) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Wskazówka: hasło składa się z czterech kolejnych cyfr w kolejności rosnącej.',
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Nieprawidłowa odpowiedź')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 70),
              const SizedBox(height: 30),
              const Text(
                'Logowanie',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Login',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: login,
                  child: const Padding(
                    padding: EdgeInsets.all(15),
                    child: Text('Log in', style: TextStyle(fontSize: 18)),
                  ),
                ),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: showHelpQuestion,
                child: const Text('Nie pamiętam hasła'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
