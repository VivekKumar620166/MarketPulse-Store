import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/rfq_message_entity.dart';
import '../../domain/repositories/rfq_repository.dart';
import '../../domain/usecases/send_rfq_usecase.dart';

sealed class RfqEvent extends Equatable {
  const RfqEvent();

  @override
  List<Object?> get props => [];
}

class RfqStarted extends RfqEvent {
  const RfqStarted();
}

class SendRfqPressed extends RfqEvent {
  final String text;
  final double? targetRateUsd;

  const SendRfqPressed(this.text, {this.targetRateUsd});

  @override
  List<Object?> get props => [text, targetRateUsd];
}

class QuoteAcceptedPressed extends RfqEvent {
  final String messageId;

  const QuoteAcceptedPressed(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

class QuoteCounterPressed extends RfqEvent {
  final String messageId;

  const QuoteCounterPressed(this.messageId);

  @override
  List<Object?> get props => [messageId];
}

class RfqState extends Equatable {
  final List<RfqMessageEntity> messages;

  const RfqState({this.messages = const []});

  @override
  List<Object?> get props => [messages];
}

class RfqBloc extends Bloc<RfqEvent, RfqState> {
  final RfqRepository _repository;
  final SendRfqUseCase _sendRfq;

  RfqBloc({
    required RfqRepository repository,
    required SendRfqUseCase sendRfq,
  })  : _repository = repository,
        _sendRfq = sendRfq,
        super(const RfqState()) {
    on<RfqStarted>((_, emit) async {
      emit(RfqState(messages: await _repository.loadThread()));
    });
    on<SendRfqPressed>((event, emit) async {
      final updated = await _sendRfq(event.text, targetRateUsd: event.targetRateUsd);
      emit(RfqState(messages: updated));
    });
    on<QuoteAcceptedPressed>((event, emit) async {
      emit(RfqState(messages: await _repository.acceptQuote(event.messageId)));
    });
    on<QuoteCounterPressed>((event, emit) async {
      emit(RfqState(messages: await _repository.counterOffer(event.messageId)));
    });
  }
}
