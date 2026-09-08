import '../entities/retailer_session_entity.dart';
import '../repositories/auth_repository.dart';

class SignInRetailerUseCase {
  final AuthRepository _repository;

  const SignInRetailerUseCase(this._repository);

  Future<RetailerSessionEntity> call({required String gstin, required String email}) {
    return _repository.signIn(gstin: gstin.trim().toUpperCase(), email: email.trim());
  }
}
