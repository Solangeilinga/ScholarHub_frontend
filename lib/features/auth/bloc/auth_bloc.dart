import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../core/api/api_client.dart';
import '../../../core/services/firebase_service.dart';

// Events
abstract class AuthEvent extends Equatable {
  @override List<Object?> get props => [];
}

class AuthCheckEvent extends AuthEvent {}
class AuthLoginEvent extends AuthEvent {
  final String email, password;
  AuthLoginEvent({required this.email, required this.password});
  @override List<Object?> get props => [email, password];
}
class AuthRegisterEvent extends AuthEvent {
  final String name, email, password, recoveryQuestion, recoveryAnswer;
  final String? country;
  AuthRegisterEvent({
    required this.name,
    required this.email,
    required this.password,
    required this.recoveryQuestion,
    required this.recoveryAnswer,
    this.country,
  });
  @override List<Object?> get props =>
      [name, email, password, recoveryQuestion, recoveryAnswer, country];
}
class AuthLogoutEvent extends AuthEvent {}

// States
abstract class AuthState extends Equatable {
  @override List<Object?> get props => [];
}
class AuthInitialState extends AuthState {}
class AuthLoadingState extends AuthState {}
class AuthAuthenticatedState extends AuthState {
  final Map<String, dynamic> user;
  AuthAuthenticatedState({required this.user});
  @override List<Object?> get props => [user];
}
class AuthUnauthenticatedState extends AuthState {}
class AuthErrorState extends AuthState {
  final String message;
  AuthErrorState({required this.message});
  @override List<Object?> get props => [message];
}

// BLoC
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final ApiClient apiClient;

  AuthBloc({required this.apiClient}) : super(AuthInitialState()) {
    on<AuthCheckEvent>(_onCheck);
    on<AuthLoginEvent>(_onLogin);
    on<AuthRegisterEvent>(_onRegister);
    on<AuthLogoutEvent>(_onLogout);
  }

  Future<void> _onCheck(AuthCheckEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState());
    try {
      final token = await apiClient.getToken();
      if (token == null) return emit(AuthUnauthenticatedState());
      final response = await apiClient.getMe();
      emit(AuthAuthenticatedState(user: response.data['user']));
      // Envoyer le token FCM si déjà connecté
      FirebaseService.onLogin(apiClient);
    } catch (_) {
      await apiClient.deleteToken();
      emit(AuthUnauthenticatedState());
    }
  }

  Future<void> _onLogin(AuthLoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState());
    try {
      final response = await apiClient.login({'email': event.email, 'password': event.password});
      await apiClient.saveToken(response.data['token']);
      // Envoyer le token FCM au backend après login
      await FirebaseService.onLogin(apiClient);
      emit(AuthAuthenticatedState(user: response.data['user']));
    } catch (e) {
      emit(AuthErrorState(message: _parseError(e)));
    }
  }

  Future<void> _onRegister(AuthRegisterEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoadingState());
    try {
      final response = await apiClient.register({
        'name': event.name,
        'email': event.email,
        'password': event.password,
        'recoveryQuestion': event.recoveryQuestion,
        'recoveryAnswer': event.recoveryAnswer,
        if (event.country != null) 'country': event.country,
      });
      await apiClient.saveToken(response.data['token']);
      // Envoyer le token FCM au backend après inscription
      await FirebaseService.onLogin(apiClient);
      emit(AuthAuthenticatedState(user: response.data['user']));
    } catch (e) {
      emit(AuthErrorState(message: _parseError(e)));
    }
  }

  Future<void> _onLogout(AuthLogoutEvent event, Emitter<AuthState> emit) async {
    // Retirer d'abord le token FCM, puis révoquer la session côté serveur.
    await FirebaseService.onLogout(apiClient);
    try {
      await apiClient.logout();
    } catch (_) {
      // La déconnexion locale doit rester possible même hors connexion.
    } finally {
      await apiClient.deleteToken();
      emit(AuthUnauthenticatedState());
    }
  }

  String _parseError(dynamic error) {
    if (error is! DioException) {
      return 'Une erreur inattendue est survenue. Réessayez.';
    }

    // Dans un navigateur, une erreur réseau peut aussi venir d'un blocage CORS.
    // Ne pas affirmer à tort que l'utilisateur n'a pas Internet.
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Le serveur met trop de temps à répondre. Réessayez dans quelques instants.';
      case DioExceptionType.connectionError:
        return 'Connexion au serveur impossible. Vérifiez votre réseau ou réessayez plus tard.';
      case DioExceptionType.cancel:
        return 'La demande a été annulée. Vous pouvez réessayer.';
      case DioExceptionType.badCertificate:
        return 'La connexion sécurisée au serveur a échoué. Réessayez plus tard.';
      case DioExceptionType.unknown:
      case DioExceptionType.badResponse:
        break;
    }

    final status = error.response?.statusCode;
    final serverMessage = _extractServerMessage(error.response?.data);
    if (serverMessage != null) return serverMessage;

    switch (status) {
      case 400:
        return 'Certaines informations sont invalides. Vérifiez votre saisie.';
      case 401:
        return 'Identifiants incorrects. Vérifiez votre adresse e-mail et votre mot de passe.';
      case 403:
        return 'Vous n’êtes pas autorisé à effectuer cette action.';
      case 404:
        return 'Le service demandé est introuvable.';
      case 409:
        return 'Ce compte existe déjà ou cette opération est en conflit.';
      case 422:
        return 'Les informations fournies ne sont pas valides.';
      case 429:
        return 'Trop de tentatives. Patientez un peu avant de réessayer.';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'Le serveur rencontre un problème temporaire. Réessayez plus tard.';
      default:
        return status == null
            ? 'Impossible de joindre le serveur. Vérifiez votre connexion ou réessayez plus tard.'
            : 'Une erreur est survenue (code $status). Réessayez.';
    }
  }

  String? _extractServerMessage(dynamic data) {
    if (data is! Map) return null;

    for (final key in ['message', 'error']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim();
      }
    }

    final errors = data['errors'];
    if (errors is List) {
      final messages = errors
          .map((item) {
            if (item is Map) {
              final message = item['msg'] ?? item['message'];
              return message is String ? message.trim() : '';
            }
            return item is String ? item.trim() : '';
          })
          .where((message) => message.isNotEmpty)
          .toList();
      if (messages.isNotEmpty) return messages.join('\\n');
    }

    return null;
  }
}
