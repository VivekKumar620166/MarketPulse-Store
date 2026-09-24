import '../../../../core/enums/store_enums.dart';
import '../entities/retailer_session_entity.dart';

abstract class AuthRepository {
  Future<RetailerSessionEntity?> restoreSession();
  Future<RetailerSessionEntity> signIn({required String gstin, required String email});
  Future<RetailerSessionEntity> updateDeliverySlot(DeliverySlotWindow slot);
  Future<void> deductCredit(double amountUsd);
  Future<void> signOut();
}
