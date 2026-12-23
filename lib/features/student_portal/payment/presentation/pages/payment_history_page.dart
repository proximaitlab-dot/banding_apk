import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/theme/colors.dart';
import '../../../../../core/widgets/app_bottom_nav.dart';
import '../../../../../core/widgets/blue_app_bar.dart';
import '../../domain/entities/payment.dart';
import '../bloc/payment_bloc.dart';
import '../bloc/payment_event.dart';
import '../bloc/payment_state.dart';

class PaymentHistoryPage extends StatelessWidget {
  const PaymentHistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PaymentBloc>()..add(GetPaymentHistoryEvent()),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: blueAppBar(context, 'Payment'),
        bottomNavigationBar: const AppBottomNav(currentIndex: 2),
        body: const _PaymentView(),
      ),
    );
  }
}

class _PaymentView extends StatelessWidget {
  const _PaymentView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _balanceCard(),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          child: Row(
            children: const [
              Text('Transaction History',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink)),
              Spacer(),
              Text('See All',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<PaymentBloc, PaymentState>(
            builder: (context, state) {
              if (state is PaymentLoading || state is PaymentInitial) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is PaymentError) {
                return Center(
                  child: Text(state.message,
                      style: const TextStyle(color: AppColors.muted)),
                );
              }
              if (state is PaymentLoaded) {
                if (state.paymentList.isEmpty) {
                  return const Center(
                    child: Text('No transactions yet',
                        style: TextStyle(color: Color(0xFF94A3B8))),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: state.paymentList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _txRow(state.paymentList[i]),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  Widget _balanceCard() => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: AppColors.heroGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(13)),
                child: const Icon(Icons.account_balance_wallet_rounded,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your Balance',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.9))),
                  const SizedBox(height: 2),
                  const Text('৳ 0.00',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Colors.white)),
                ],
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20)),
                child: const Text('Add Money',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary)),
              ),
            ],
          ),
        ),
      );

  Widget _txRow(Payment p) {
    final paid = p.status.toLowerCase().contains('paid') ||
        p.status.toLowerCase().contains('success') ||
        p.status.toLowerCase().contains('complete');
    final color = paid ? AppColors.green : AppColors.orange;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration:
                BoxDecoration(color: color.withOpacity(0.14), shape: BoxShape.circle),
            child: Icon(paid ? Icons.check_rounded : Icons.schedule_rounded,
                color: color, size: 19),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.category.isNotEmpty ? p.category : 'Payment',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                if (p.date.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(p.date,
                      style: const TextStyle(
                          fontSize: 10.5, color: AppColors.muted)),
                ],
              ],
            ),
          ),
          Text('৳ ${p.amount}',
              style: TextStyle(
                  fontSize: 13.5, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}
