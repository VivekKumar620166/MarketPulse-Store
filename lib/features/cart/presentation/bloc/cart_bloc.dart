import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../catalog/domain/entities/product_entity.dart';
import '../../domain/entities/cart_line_entity.dart';
import '../../domain/repositories/cart_repository.dart';
import '../../domain/usecases/calculate_cart_summary_usecase.dart';
import '../../domain/usecases/submit_bulk_order_usecase.dart';

sealed class CartEvent extends Equatable {
  const CartEvent();

  @override
  List<Object?> get props => [];
}

class CartStarted extends CartEvent {
  const CartStarted();
}

class AddToCartPressed extends CartEvent {
  final ProductEntity item;
  final int qty;

  const AddToCartPressed(this.item, {this.qty = 1});

  @override
  List<Object?> get props => [item, qty];
}

class UpdateCartLineQtyPressed extends CartEvent {
  final int productId;
  final int delta;

  const UpdateCartLineQtyPressed({required this.productId, required this.delta});

  @override
  List<Object?> get props => [productId, delta];
}

class RemoveCartLinePressed extends CartEvent {
  final int productId;

  const RemoveCartLinePressed(this.productId);

  @override
  List<Object?> get props => [productId];
}

class ReorderLinesLoaded extends CartEvent {
  final List<CartLineEntity> lines;

  const ReorderLinesLoaded(this.lines);

  @override
  List<Object?> get props => [lines];
}

class SubmitBulkOrderPressed extends CartEvent {
  final String poReference;

  const SubmitBulkOrderPressed({this.poReference = ''});

  @override
  List<Object?> get props => [poReference];
}

class CartState extends Equatable {
  final Map<int, CartLineEntity> cartById;
  final CartInvoiceSummaryEntity summary;
  final List<CartLineEntity> lastSubmittedLines;
  final double lastSubmittedTotalUsd;
  final String lastSubmittedPoRef;
  final bool orderSubmitted;

  const CartState({
    this.cartById = const {},
    this.summary = const CartInvoiceSummaryEntity(
      subtotalUsd: 0,
      slabSavingsUsd: 0,
      gstUsd: 0,
      freightUsd: 0,
      payableTotalUsd: 0,
    ),
    this.lastSubmittedLines = const [],
    this.lastSubmittedTotalUsd = 0,
    this.lastSubmittedPoRef = '',
    this.orderSubmitted = false,
  });

  double get cartTotalUsd => summary.subtotalUsd;

  int get totalUnitCount => cartById.values.fold(0, (acc, line) => acc + line.quantity);

  CartState copyWith({
    Map<int, CartLineEntity>? cartById,
    CartInvoiceSummaryEntity? summary,
    List<CartLineEntity>? lastSubmittedLines,
    double? lastSubmittedTotalUsd,
    String? lastSubmittedPoRef,
    bool? orderSubmitted,
  }) {
    return CartState(
      cartById: cartById ?? this.cartById,
      summary: summary ?? this.summary,
      lastSubmittedLines: lastSubmittedLines ?? const [],
      lastSubmittedTotalUsd: lastSubmittedTotalUsd ?? 0,
      lastSubmittedPoRef: lastSubmittedPoRef ?? '',
      orderSubmitted: orderSubmitted ?? false,
    );
  }

  @override
  List<Object?> get props => [
        cartById,
        summary,
        lastSubmittedLines,
        lastSubmittedTotalUsd,
        lastSubmittedPoRef,
        orderSubmitted,
      ];
}

class CartBloc extends Bloc<CartEvent, CartState> {
  final CartRepository _repository;
  final CalculateCartSummaryUseCase _calculateSummary;
  final SubmitBulkOrderUseCase _submitOrder;

  CartBloc({
    required CartRepository repository,
    required CalculateCartSummaryUseCase calculateSummary,
    required SubmitBulkOrderUseCase submitOrder,
  })  : _repository = repository,
        _calculateSummary = calculateSummary,
        _submitOrder = submitOrder,
        super(const CartState()) {
    on<CartStarted>(_onStarted);
    on<AddToCartPressed>(_onAdd);
    on<UpdateCartLineQtyPressed>(_onUpdateQty);
    on<RemoveCartLinePressed>(_onRemoveLine);
    on<ReorderLinesLoaded>(_onReorderLoaded);
    on<SubmitBulkOrderPressed>(_onSubmit);
  }

  Future<void> _onStarted(CartStarted _, Emitter<CartState> emit) async {
    final saved = await _repository.loadCart();
    final map = <int, CartLineEntity>{for (final l in saved) l.product.id: l};
    emit(state.copyWith(cartById: map, summary: _calculateSummary(saved)));
  }

  Future<void> _onAdd(AddToCartPressed event, Emitter<CartState> emit) async {
    final updated = Map<int, CartLineEntity>.from(state.cartById);
    final existing = updated[event.item.id];
    final nextQty = (existing?.quantity ?? 0) + event.qty;
    updated[event.item.id] = CartLineEntity(product: event.item, quantity: nextQty);
    await _emitUpdated(updated, emit);
  }

  Future<void> _onUpdateQty(UpdateCartLineQtyPressed event, Emitter<CartState> emit) async {
    final updated = Map<int, CartLineEntity>.from(state.cartById);
    final existing = updated[event.productId];
    if (existing == null) return;
    final nextQty = existing.quantity + event.delta;
    if (nextQty <= 0) {
      updated.remove(event.productId);
    } else {
      updated[event.productId] = CartLineEntity(product: existing.product, quantity: nextQty);
    }
    await _emitUpdated(updated, emit);
  }

  Future<void> _onRemoveLine(RemoveCartLinePressed event, Emitter<CartState> emit) async {
    final updated = Map<int, CartLineEntity>.from(state.cartById)..remove(event.productId);
    await _emitUpdated(updated, emit);
  }

  Future<void> _onReorderLoaded(ReorderLinesLoaded event, Emitter<CartState> emit) async {
    final updated = Map<int, CartLineEntity>.from(state.cartById);
    for (final line in event.lines) {
      final prev = updated[line.product.id];
      updated[line.product.id] = CartLineEntity(
        product: line.product,
        quantity: (prev?.quantity ?? 0) + line.quantity,
      );
    }
    await _emitUpdated(updated, emit);
  }

  Future<void> _emitUpdated(Map<int, CartLineEntity> updated, Emitter<CartState> emit) async {
    final lines = updated.values.toList();
    emit(state.copyWith(cartById: updated, summary: _calculateSummary(lines)));
    await _repository.saveCart(lines);
  }

  Future<void> _onSubmit(SubmitBulkOrderPressed event, Emitter<CartState> emit) async {
    final lines = state.cartById.values.toList();
    if (lines.isEmpty) return;
    final poRef = event.poReference.trim().isEmpty
        ? 'PO-${DateTime.now().millisecondsSinceEpoch % 100000}'
        : event.poReference.trim();
    final ok = await _submitOrder(lines: lines, poReference: poRef);
    if (ok) {
      final payable = state.summary.payableTotalUsd;
      emit(
        CartState(
          lastSubmittedLines: lines,
          lastSubmittedTotalUsd: payable,
          lastSubmittedPoRef: poRef,
          orderSubmitted: true,
        ),
      );
    }
  }
}
