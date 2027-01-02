import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/widgets/app_drawer.dart';
import '../../../../../core/i18n/app_lang.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/di/injection_container.dart';
import '../../data/datasources/data_source_interface.dart';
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
      drawer: const AppDrawer(),
        backgroundColor: AppColors.background,
        appBar: blueAppBar(context, tr('payment')),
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
        _balanceCard(context),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          child: Row(
            children: [
              Text(tr('transaction_history'),
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink)),
              Spacer(),
              Text(tr('see_all'),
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
                  return Center(
                    child: Text(tr('no_transactions'),
                        style: TextStyle(color: Color(0xFF94A3B8))),
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: state.paymentList.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) => _txRow(context, state.paymentList[i]),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ],
    );
  }

  // একটা নির্দিষ্ট ফি bKash দিয়ে পরিশোধের প্রমাণ জমা দেওয়ার modal (web-এর মতো)
  // bKash নম্বর institute-এর নিজের (API থেকে আসে)।
  void _showFeePayment(BuildContext context, Payment p) async {
    String bkashNumber = '';
    double chargePct = 1.5;
    try {
      final cfg = await sl<PaymentRemoteDataSource>().getPaymentConfig();
      bkashNumber = cfg.$1;
      chargePct = cfg.$2;
    } catch (_) {}
    if (!context.mounted) return;

    final double amount = double.tryParse(p.amount.replaceAll(',', '')) ?? 0;
    final double payable = amount * (1 + chargePct / 100);
    final senderCtrl = TextEditingController();
    final trxCtrl = TextEditingController();
    bool submitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheet) => Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 16,
            bottom: 16 + MediaQuery.of(sheetCtx).viewInsets.bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                        color: AppColors.line,
                        borderRadius: BorderRadius.circular(3)),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Fee Payment',
                    style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
                const SizedBox(height: 2),
                Text(
                  [p.category, if (p.date.isNotEmpty) p.date]
                      .where((e) => e.isNotEmpty)
                      .join(' • '),
                  style:
                      const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 14),
                // Amount
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Amount to pay',
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.ink)),
                      Text('৳ ${p.amount}',
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.green)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // bKash number
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.pink.withOpacity(0.4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('bKash (Merchant)',
                              style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink)),
                          Row(
                            children: [
                              Text(bkashNumber.isEmpty ? '—' : bkashNumber,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.pink)),
                              const SizedBox(width: 6),
                              if (bkashNumber.isNotEmpty)
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(
                                        ClipboardData(text: bkashNumber));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text('Number copied'),
                                          behavior: SnackBarBehavior.floating),
                                    );
                                  },
                                  child: const Icon(Icons.copy_rounded,
                                      size: 17, color: AppColors.primary),
                                ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'এই নম্বরে ৳ ${payable.toStringAsFixed(0)} (incl. ${chargePct.toStringAsFixed(1)}% charge) পাঠিয়ে, নিচে Transaction ID দিন।',
                        style: const TextStyle(
                            fontSize: 11.5, color: AppColors.muted, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text('Sender Number *',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                const SizedBox(height: 6),
                TextField(
                  controller: senderCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: _fieldDecoration('যে নম্বর থেকে টাকা পাঠিয়েছেন'),
                ),
                const SizedBox(height: 12),
                const Text('Transaction ID (TrxID) *',
                    style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink)),
                const SizedBox(height: 6),
                TextField(
                  controller: trxCtrl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: _fieldDecoration('E.G. BKX892N10'),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: submitting
                        ? null
                        : () async {
                            final sender = senderCtrl.text.trim();
                            final trx = trxCtrl.text.trim();
                            if (sender.isEmpty || trx.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text(
                                        'Sender number ও Transaction ID দিন'),
                                    behavior: SnackBarBehavior.floating),
                              );
                              return;
                            }
                            setSheet(() => submitting = true);
                            try {
                              final msg = await sl<PaymentRemoteDataSource>()
                                  .submitFeePayment(
                                feeId: p.id,
                                senderNumber: sender,
                                transactionId: trx,
                              );
                              if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(msg),
                                      behavior: SnackBarBehavior.floating),
                                );
                                context
                                    .read<PaymentBloc>()
                                    .add(GetPaymentHistoryEvent());
                              }
                            } catch (e) {
                              setSheet(() => submitting = false);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          e.toString().replaceAll('Exception: ', '')),
                                      behavior: SnackBarBehavior.floating),
                                );
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                    ),
                    child: submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                valueColor:
                                    AlwaysStoppedAnimation(Colors.white)))
                        : const Text('Submit Payment',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w800)),
                  ),
                ),
                const SizedBox(height: 6),
                const Center(
                  child: Text(
                    'Institute Transaction ID verify করে Paid করবে।',
                    style: TextStyle(fontSize: 11, color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
        filled: true,
        fillColor: AppColors.background,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      );

  void _showAddMoney(BuildContext context) {
    final methods = [
      ('bKash', Icons.account_balance_wallet_rounded, AppColors.pink),
      ('Nagad', Icons.account_balance_wallet_rounded, AppColors.orange),
      ('Rocket', Icons.account_balance_wallet_rounded, AppColors.purple),
      ('Card / Bank', Icons.credit_card_rounded, AppColors.primary),
    ];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 4,
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                    color: AppColors.line,
                    borderRadius: BorderRadius.circular(2)),
              ),
              Text(tr('add_money'),
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink)),
              SizedBox(height: 2),
              Text(tr('select_payment_method'),
                  style: TextStyle(fontSize: 12.5, color: AppColors.muted)),
              const SizedBox(height: 14),
              ...methods.map((m) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () {
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${m.$1} — শীঘ্রই আসছে')),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(13),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                  color: m.$3.withOpacity(0.14),
                                  borderRadius: BorderRadius.circular(11)),
                              child: Icon(m.$2, color: m.$3, size: 21),
                            ),
                            const SizedBox(width: 13),
                            Expanded(
                              child: Text(m.$1,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink)),
                            ),
                            const Icon(Icons.chevron_right_rounded,
                                color: AppColors.muted),
                          ],
                        ),
                      ),
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _balanceCard(BuildContext context) => Padding(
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
              SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('your_balance'),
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
              GestureDetector(
                onTap: () => _showAddMoney(context),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20)),
                  child: Text(tr('add_money'),
                      style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary)),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _txRow(BuildContext context, Payment p) {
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('৳ ${p.amount}',
                  style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: color)),
              if (!paid) ...[
                const SizedBox(height: 6),
                GestureDetector(
                  onTap: () => _showFeePayment(context, p),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: AppColors.buttonGradient,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: const Text('Pay Now',
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: Colors.white)),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
