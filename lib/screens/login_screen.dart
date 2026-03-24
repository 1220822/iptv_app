import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import '../services/iptv_service.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _serverController = TextEditingController();
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();
  final _epgController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final creds = await StorageService.getCredentials();
    setState(() {
      _serverController.text = creds['serverUrl'] ?? '';
      _userController.text = creds['username'] ?? '';
      _passwordController.text = creds['password'] ?? '';
      _epgController.text = creds['epgUrl'] ?? '';
    });
  }

  Future<void> _login() async {
    setState(() => _isLoading = true);
    
    final iptvService = IptvService(
      serverUrl: _serverController.text.trim(),
      username: _userController.text.trim(),
      password: _passwordController.text.trim(),
    );

    final success = await iptvService.login();
    
    if (success) {
      await StorageService.saveCredentials(
        serverUrl: _serverController.text.trim(),
        username: _userController.text.trim(),
        password: _passwordController.text.trim(),
        epgUrl: _epgController.text.trim(),
      );
      
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => HomeScreen(iptvService: iptvService, epgUrl: _epgController.text.trim()),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Falha no login. Verifique os dados.')),
        );
      }
    }
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuração IPTV')),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: const EdgeInsets.all(24.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextField(
                  controller: _serverController,
                  decoration: const InputDecoration(labelText: 'URL do Servidor', hintText: 'http://exemplo.com:8080'),
                ),
                TextField(
                  controller: _userController,
                  decoration: const InputDecoration(labelText: 'Nome de Utilizador'),
                ),
                TextField(
                  controller: _passwordController,
                  decoration: const InputDecoration(labelText: 'Palavra-passe'),
                  obscureText: true,
                ),
                TextField(
                  controller: _epgController,
                  decoration: const InputDecoration(labelText: 'URL do EPG (Opcional)'),
                ),
                const SizedBox(height: 32),
                _isLoading 
                    ? const CircularProgressIndicator() 
                    : ElevatedButton(
                        style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                        onPressed: _login, 
                        child: const Text('Confirmar e Entrar'),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
