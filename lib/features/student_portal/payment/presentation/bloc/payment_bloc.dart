import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_payment_history.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final GetPaymentHistory getPaymentHistory;

  PaymentBloc({required this.getPaymentHistory}) : super(PaymentInitial()) {
    on<GetPaymentHistoryEvent>((event, emit) async {
      emit(PaymentLoading());
      final result = await getPaymentHistory();
      result.fold(
        (failure) => emit(PaymentError(message: failure.message)),
        (paymentList) => emit(PaymentLoaded(paymentList: paymentList)),
      );
    });
  }
}
