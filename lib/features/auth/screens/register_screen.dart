import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../bloc/auth_bloc.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/countries.dart';
import '../../../shared/widgets/app_logo.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _recoveryAnswerCtrl = TextEditingController();
  String? _selectedRecoveryQuestion;
  String? _selectedCountry;
  static const _recoveryQuestions = [
    'Quelle est votre ville natale ?',
    'Quel est le nom de votre première école ?',
    'Quel était votre surnom pendant l’enfance ?',
    'Quel est le prénom de votre meilleur ami d’enfance ?',
    'Quel était le prénom de votre professeur préféré ?',
  ];
  bool _obscurePassword = true;
  bool _acceptTerms = false;

  // SUPPRIMER ces deux constantes car elles sont maintenant dans countries.dart
  // static const _africanCountries = [...];
  // static const _countryNames = {...};

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _recoveryAnswerCtrl.dispose();
    super.dispose();
  }

  void _goToLogin() => context.go('/auth/login');

  void _submit() {
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez accepter les conditions d\'utilisation')),
      );
      return;
    }
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(AuthRegisterEvent(
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
        recoveryQuestion: _selectedRecoveryQuestion!,
        recoveryAnswer: _recoveryAnswerCtrl.text.trim(),
        country: _selectedCountry,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: _goToLogin,
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: AppTheme.accent),
            );
          } else if (state is AuthAuthenticatedState) {
            context.go('/home');
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo centré
                Center(
                  child: Column(
                    children: [
                      const AppLogo(
                        size: 56,
                        radius: 16,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'ScholarHub',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),

                Text('Créer un compte', style: Theme.of(context).textTheme.displayMedium),
                const SizedBox(height: 8),
                Text('Rejoignez des milliers d\'étudiants africains', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 32),

                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nom complet', prefixIcon: Icon(Icons.person_outlined)),
                  validator: (v) => (v?.trim().length ?? 0) >= 2 && (v?.trim().length ?? 0) <= 100
                      ? null
                      : 'Le nom doit contenir entre 2 et 100 caractères',
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
                  validator: (v) {
                    final email = v?.trim() ?? '';
                    final parts = email.split('@');
                    final valid = parts.length == 2 &&
                        parts.first.isNotEmpty &&
                        parts.last.contains('.') &&
                        !parts.last.startsWith('.') &&
                        !parts.last.endsWith('.') &&
                        !email.contains(' ');
                    return valid ? null : 'Saisissez une adresse e-mail valide';
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (v) {
                    final password = v ?? '';
                    if (password.length < 8 || password.length > 128) {
                      return '8 à 128 caractères requis';
                    }
                    if (!password.contains(RegExp(r'[A-Z]')) ||
                        !password.contains(RegExp(r'[a-z]')) ||
                        !password.contains(RegExp(r'[0-9]'))) {
                      return 'Ajoutez une majuscule, une minuscule et un chiffre';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: _selectedRecoveryQuestion,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Question secrète',
                    prefixIcon: Icon(Icons.help_outline_rounded),
                  ),
                  items: _recoveryQuestions.map((question) => DropdownMenuItem(
                    value: question,
                    child: Text(question, overflow: TextOverflow.ellipsis),
                  )).toList(),
                  onChanged: (value) => setState(() => _selectedRecoveryQuestion = value),
                  validator: (value) => value == null ? 'Choisissez une question secrète' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _recoveryAnswerCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Votre réponse secrète',
                    prefixIcon: Icon(Icons.key_outlined),
                    helperText: 'Elle sera demandée en cas de mot de passe oublié. La réponse ne tient pas compte des majuscules.',
                  ),
                  validator: (value) => value == null || value.trim().length < 2
                      ? 'Réponse trop courte'
                      : null,
                ),
                const SizedBox(height: 16),

                // CORRECTION: Utiliser africanCountries du fichier partagé
                DropdownButtonFormField<String>(
                  value: _selectedCountry,
                  hint: const Text('Sélectionner votre pays'),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.flag_outlined)),
                  items: africanCountries.map((country) => DropdownMenuItem(
                    value: country.code,
                    child: Text(country.displayName), // Utilise displayName avec drapeau
                  )).toList(),
                  onChanged: (v) => setState(() => _selectedCountry = v),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Checkbox(
                      value: _acceptTerms,
                      onChanged: (v) => setState(() => _acceptTerms = v ?? false),
                      activeColor: AppTheme.primary,
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _acceptTerms = !_acceptTerms),
                        child: const Text('J\'accepte les conditions d\'utilisation et la politique de confidentialité'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) => SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: state is AuthLoadingState ? null : _submit,
                      child: state is AuthLoadingState
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Créer mon compte'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Center(
                  child: TextButton(
                    onPressed: _goToLogin,
                    child: const Text('Déjà un compte ? Se connecter'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
).hasMatch(email)
                        ? null
                        : 'Saisissez une adresse e-mail valide';
                  },
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordCtrl,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Mot de passe',
                    prefixIcon: const Icon(Icons.lock_outlined),
                    suffixIcon: IconButton(
                      icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  validator: (v) => v!.length >= 8 ? null : 'Minimum 8 caractères',
                ),
                const SizedBox(height: 16),

                DropdownButtonFormField<String>(
                  value: _selectedRecoveryQuestion,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Question secrète',
                    prefixIcon: Icon(Icons.help_outline_rounded),
                  ),
                  items: _recoveryQuestions.map((question) => DropdownMenuItem(
                    value: question,
                    child: Text(question, overflow: TextOverflow.ellipsis),
                  )).toList(),
                  onChanged: (value) => setState(() => _selectedRecoveryQuestion = value),
                  validator: (value) => value == null ? 'Choisissez une question secrète' : null,
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _recoveryAnswerCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Votre réponse secrète',
                    prefixIcon: Icon(Icons.key_outlined),
                    helperText: 'Retenez bien cette réponse : elle servira à récupérer votre compte.',
                  ),
                  validator: (value) => value == null || value.trim().length < 2
                      ? 'Réponse trop courte'
                      : null,
                ),
                const SizedBox(height: 16),

                // CORRECTION: Utiliser africanCountries du fichier partagé
                DropdownButtonFormField<String>(
                  value: _selectedCountry,
                  hint: const Text('Sélectionner votre pays'),
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.flag_outlined)),
                  items: africanCountries.map((country) => DropdownMenuItem(
                    value: country.code,
                    child: Text(country.displayName), // Utilise displayName avec drapeau
                  )).toList(),
                  onChanged: (v) => setState(() => _selectedCountry = v),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Checkbox(
                      value: _acceptTerms,
                      onChanged: (v) => setState(() => _acceptTerms = v!),
                      activeColor: AppTheme.primary,
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _acceptTerms = !_acceptTerms),
                        child: const Text('J\'accepte les conditions d\'utilisation et la politique de confidentialité'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                BlocBuilder<AuthBloc, AuthState>(
                  builder: (context, state) => SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: state is AuthLoadingState ? null : _submit,
                      child: state is AuthLoadingState
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Créer mon compte'),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                Center(
                  child: TextButton(
                    onPressed: _goToLogin,
                    child: const Text('Déjà un compte ? Se connecter'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
