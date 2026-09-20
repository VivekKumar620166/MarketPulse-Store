import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/enums/store_enums.dart';
import '../../../cart/domain/entities/cart_line_entity.dart';
import '../../domain/entities/purchase_order_entity.dart';
import '../../domain/repositories/orders_repository.dart';
import '../../domain/usecases/place_order_record_usecase.dart';

sealed class OrdersEvent extends Equatable {
  const OrdersEvent();

  @override
  List<Object?> get props => [];
}

class OrdersLoaded extends OrdersEvent {
  const OrdersLoaded();
}

class OrderPlacedFromCart extends OrdersEvent {
  final String poReference;
  final List<CartLineEntity> lines;
  final double payableTotalUsd;

  const OrderPlacedFromCart({
    required this.poReference,
    required this.lines,
    required this.payableTotalUsd,
  });

  @override
  List<Object?> get props => [poReference, lines, payableTotalUsd];
}

class OrderStageAdvanced extends OrdersEvent {
  final String poReference;

  const OrderStageAdvanced(this.poReference);

  @override
  List<Object?> get props => [poReference];
}

class OrdersState extends Equatable {
  final List<PurchaseOrderEntity> orders;

  const OrdersState({this.orders = const []});

  @override
  List<Object?> get props => [orders];
}

class OrdersBloc extends Bloc<OrdersEvent, OrdersState> {
  final OrdersRepository _repository;
  final PlaceOrderRecordUseCase _placeOrder;

  OrdersBloc({
    required OrdersRepository repository,
    required PlaceOrderRecordUseCase placeOrder,
  })  : _repository = repository,
        _placeOrder = placeOrder,
        super(const OrdersState()) {
    on<OrdersLoaded>((_, emit) async {
      emit(OrdersState(orders: await _repository.loadOrders()));
    });
    on<OrderPlacedFromCart>((e, emit) async {
      final record = PurchaseOrderEntity(
        poReference: e.poReference,
        lines: e.lines,
        payableTotalUsd: e.payableTotalUsd,
        status: PoOrderStatus.pending,
        createdAt: DateTime.now(),
      );
      emit(OrdersState(orders: await _placeOrder(record)));
    });
    on<OrderStageAdvanced>((e, emit) async {
      emit(OrdersState(orders: await _repository.advanceOrderStage(e.poReference)));
    });
  }
}
