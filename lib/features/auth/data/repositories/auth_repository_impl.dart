import '../../../../core/constants/app_strings.dart';
import '../../../../core/enums/store_enums.dart';
import '../../domain/entities/retailer_session_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_ds.dart';
import '../datasources/auth_remote_ds.dart';
import '../models/retailer_session_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _local;
  final AuthRemoteDataSource _remote;

  AuthRepositoryImpl({
    required AuthLocalDataSource local,
    required AuthRemoteDataSource remote,
  })  : _local = local,
        _remote = remote;

  @override
  Future<RetailerSessionEntity?> restoreSession() async {
    final stored = await _local.readSession();
    if (stored != null) return stored.toEntity();
    final seeded = await _remote.authenticate(
      gstin: AppStrings.demoGstin,
      email: AppStrings.demoEmail,
    );
    await _local.saveSession(seeded);
    return seeded.toEntity();
  }

  @override
  Future<RetailerSessionEntity> signIn({required String gstin, required String email}) async {
    final model = await _remote.authenticate(gstin: gstin, email: email);
    await _local.saveSession(model);
    return model.toEntity();
  }

  @override
  Future<RetailerSessionEntity> updateDeliverySlot(DeliverySlotWindow slot) async {
    final current = await _local.readSession();
    if (current == null) {
      throw StateError('No active retailer session');
    }
    final updated = RetailerSessionModel.fromEntity(
      current.toEntity().copyWith(preferredSlot: slot),
    );
    await _local.saveSession(updated);
    return updated.toEntity();
  }

  @override
  Future<void> deductCredit(double amountUsd) async {
    final current = await _local.readSession();
    if (current == null) return;
    final entity = current.toEntity();
    final updated = entity.copyWith(creditUsedUsd: entity.creditUsedUsd + amountUsd);
    await _local.saveSession(RetailerSessionModel.fromEntity(updated));
  }

  @override
  Future<void> signOut() => _local.clearSession();
}
