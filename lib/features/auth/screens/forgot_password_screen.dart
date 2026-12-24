import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/api/api_client.dart';
import '../../../core/theme/app_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailCtrl = TextEditingController();
  final _answerCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _apiClient = ApiClient();

  String? _question;
  bool _loading = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _answerCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmPasswordCtrl.dispose();
    super.dispose();
  }

  String _errorMessage(dynamic error) {
    if (error is DioException) {
      final data = error.response?.data;
      if (data is Map) {
        final message = data['message'] ?? data['error'];
        if (message is String && message.isNotEmpty) return message;
        final errors = data['errors'];
        if (errors is List && errors.isNotEmpty && errors.first is Map) {
          final message = errors.first['msg'];
          if (message is String) return message;
        }
      }
      if (error.response?.statusCode == 429) {
        return 'Trop de tentatives. Réessayez dans une heure.';
      }
    }
    return 'Une erreur est survenue. Vérifiez votre connexion et réessayez.';
  }

  Future<void> _findQuestion() async {
    final email = _emailCtrl.text.trim();
    final emailParts = email.split('@');
    final validEmail = emailParts.length == 2 &&
        emailParts.first.isNotEmpty &&
        emailParts.last.contains('.') &&
        !emailParts.last.startsWith('.') &&
        !emailParts.last.endsWith('.') &&
        !email.contains(' ');
    if (!validEmail) {
      _showMessage('Veuillez entrer une adresse email valide.');
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await _apiClient.getRecoveryQuestion(email);
      if (!mounted) return;
      final question = response.data['question'];
      if (question is! String || question.trim().isEmpty) {
        _showMessage('Aucune question de récupération disponible pour ce compte. Contactez le support.');
        return;
      }
      setState(() => _question = question);
    } catch (error) {
      if (mounted) _showMessage(_errorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_answerCtrl.text.trim().length < 2) {
      _showMessage('Saisissez votre réponse secrète.');
      return;
    }
    if (_passwordCtrl.text.length < 8 ||
        !_passwordCtrl.text.contains(RegExp(r'[A-Z]')) ||
        !_passwordCtrl.text.contains(RegExp(r'[a-z]')) ||
        !_passwordCtrl.text.contains(RegExp(r'[0-9]'))) {
      _showMessage('Le mot de passe doit contenir au moins 8 caractères, une majuscule, une minuscule et un chiffre.');
      return;
    }
    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      _showMessage('Les deux mots de passe ne correspondent pas.');
      return;
    }

    setState(() => _loading = true);
    try {
      await _apiClient.resetPassword(
        email: _emailCtrl.text.trim(),
        recoveryAnswer: _answerCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Mot de passe réinitialisé. Vous pouvez vous connecter.'),
          backgroundColor: AppTheme.primary,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.go('/auth/login');
    } catch (error) {
      if (mounted) _showMessage(_errorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: _loading ? null : () => context.go('/auth/login'),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.lock_reset, size: 44, color: AppTheme.primary),
              ),
              const SizedBox(height: 24),
              Text('Mot de passe oublié ?', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'Récupérez votre compte à l’aide de la question secrète choisie lors de votre inscription.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              TextFormField(
                controller: _emailCtrl,
                enabled: _question == null && !_loading,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Adresse email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              if (_question == null) ...[
                const SizedBox(height: 20),
                _actionButton('Continuer', _findQuestion),
              ] else ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Votre question secrète', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Text(_question!, style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _answerCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Votre réponse',
                    prefixIcon: Icon(Icons.key_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Nouveau mot de passe',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmPasswordCtrl,
                  obscureText: _obscureConfirm,
                  decoration: InputDecoration(
                    labelText: 'Confirmer le mot de passe',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '8 caractères minimum, avec une majuscule, une minuscule et un chiffre.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                _actionButton('Réinitialiser mon mot de passe', _resetPassword),
                Center(
                  child: TextButton(
                    onPressed: _loading ? null : () => setState(() {
                      _question = null;
                      _answerCtrl.clear();
                      _passwordCtrl.clear();
                      _confirmPasswordCtrl.clear();
                    }),
                    child: const Text('Utiliser une autre adresse email'),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.go('/auth/login'),
                  child: const Text('Retour à la connexion'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton(String label, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _loading ? null : action,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: _loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppTheme.fsBodyLg,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
).hasMatch(email)) {
      _showMessage('Veuillez entrer une adresse email valide.');
      return;
    }

    setState(() => _loading = true);
    try {
      final response = await _apiClient.getRecoveryQuestion(email);
      if (!mounted) return;
      setState(() => _question = response.data['question'] as String?);
    } catch (error) {
      if (mounted) _showMessage(_errorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _resetPassword() async {
    if (_answerCtrl.text.trim().length < 2) {
      _showMessage('Saisissez votre réponse secrète.');
      return;
    }
    if (_passwordCtrl.text.length < 8 ||
        !_passwordCtrl.text.contains(RegExp(r'[A-Z]')) ||
        !_passwordCtrl.text.contains(RegExp(r'[a-z]')) ||
        !_passwordCtrl.text.contains(RegExp(r'[0-9]'))) {
      _showMessage('Le mot de passe doit contenir au moins 8 caractères, une majuscule, une minuscule et un chiffre.');
      return;
    }
    if (_passwordCtrl.text != _confirmPasswordCtrl.text) {
      _showMessage('Les deux mots de passe ne correspondent pas.');
      return;
    }

    setState(() => _loading = true);
    try {
      await _apiClient.resetPassword(
        email: _emailCtrl.text.trim(),
        recoveryAnswer: _answerCtrl.text.trim(),
        password: _passwordCtrl.text,
      );
      if (!mounted) return;
      _showMessage('Mot de passe réinitialisé. Vous pouvez vous connecter.');
      context.go('/auth/login');
    } catch (error) {
      if (mounted) _showMessage(_errorMessage(error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppTheme.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => context.go('/auth/login'),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.lock_reset, size: 44, color: AppTheme.primary),
              ),
              const SizedBox(height: 24),
              Text('Mot de passe oublié ?', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 8),
              Text(
                'Récupérez votre compte à l’aide de la question secrète choisie lors de votre inscription.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),
              TextFormField(
                controller: _emailCtrl,
                enabled: _question == null,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Adresse email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
              ),
              if (_question == null) ...[
                const SizedBox(height: 20),
                _actionButton('Continuer', _findQuestion),
              ] else ...[
                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Votre question secrète', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      Text(_question!, style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _answerCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Votre réponse',
                    prefixIcon: Icon(Icons.key_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Nouveau mot de passe',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmPasswordCtrl,
                  obscureText: _obscureConfirm,
                  decoration: InputDecoration(
                    labelText: 'Confirmer le mot de passe',
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      icon: Icon(_obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '8 caractères minimum, avec une majuscule, une minuscule et un chiffre.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 20),
                _actionButton('Réinitialiser mon mot de passe', _resetPassword),
                Center(
                  child: TextButton(
                    onPressed: _loading ? null : () => setState(() {
                      _question = null;
                      _answerCtrl.clear();
                      _passwordCtrl.clear();
                      _confirmPasswordCtrl.clear();
                    }),
                    child: const Text('Utiliser une autre adresse email'),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.go('/auth/login'),
                  child: const Text('Retour à la connexion'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _actionButton(String label, VoidCallback action) {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        onPressed: _loading ? null : action,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: _loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              )
            : Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: AppTheme.fsBodyLg,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
