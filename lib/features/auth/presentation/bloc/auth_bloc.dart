import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/enums/store_enums.dart';
import '../../domain/entities/retailer_session_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_retailer_usecase.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthSessionRestored extends AuthEvent {
  const AuthSessionRestored();
}

class AuthSignInSubmitted extends AuthEvent {
  final String gstin;
  final String email;

  const AuthSignInSubmitted({required this.gstin, required this.email});

  @override
  List<Object?> get props => [gstin, email];
}

class DeliverySlotUpdated extends AuthEvent {
  final DeliverySlotWindow slot;

  const DeliverySlotUpdated(this.slot);

  @override
  List<Object?> get props => [slot];
}

class OrderCreditCharged extends AuthEvent {
  final double amountUsd;

  const OrderCreditCharged(this.amountUsd);

  @override
  List<Object?> get props => [amountUsd];
}

class AuthSignedOut extends AuthEvent {
  const AuthSignedOut();
}

class AuthState extends Equatable {
  final RetailerSessionEntity? session;
  final bool isBusy;

  const AuthState({this.session, this.isBusy = false});

  @override
  List<Object?> get props => [session, isBusy];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;
  final SignInRetailerUseCase _signIn;

  AuthBloc({
    required AuthRepository repository,
    required SignInRetailerUseCase signIn,
  })  : _repository = repository,
        _signIn = signIn,
        super(const AuthState()) {
    on<AuthSessionRestored>(_onRestore);
    on<AuthSignInSubmitted>(_onSignIn);
    on<DeliverySlotUpdated>(_onSlotUpdated);
    on<OrderCreditCharged>(_onCreditCharged);
    on<AuthSignedOut>(_onSignOut);
  }

  Future<void> _onRestore(AuthSessionRestored _, Emitter<AuthState> emit) async {
    emit(const AuthState(isBusy: true));
    final session = await _repository.restoreSession();
    emit(AuthState(session: session));
  }

  Future<void> _onSignIn(AuthSignInSubmitted event, Emitter<AuthState> emit) async {
    emit(AuthState(session: state.session, isBusy: true));
    final session = await _signIn(gstin: event.gstin, email: event.email);
    emit(AuthState(session: session));
  }

  Future<void> _onSlotUpdated(DeliverySlotUpdated event, Emitter<AuthState> emit) async {
    final updated = await _repository.updateDeliverySlot(event.slot);
    emit(AuthState(session: updated));
  }

  Future<void> _onCreditCharged(OrderCreditCharged event, Emitter<AuthState> emit) async {
    await _repository.deductCredit(event.amountUsd);
    final refreshed = await _repository.restoreSession();
    emit(AuthState(session: refreshed));
  }

  Future<void> _onSignOut(AuthSignedOut _, Emitter<AuthState> emit) async {
    await _repository.signOut();
    emit(const AuthState());
  }
}
