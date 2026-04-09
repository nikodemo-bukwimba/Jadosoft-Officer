// checkout_page.dart — Jado Lite Customer App
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:jadosoft_officer/app/routes/app_router.dart';
import 'package:jadosoft_officer/features/order/presentation/bloc/order_bloc.dart';
import 'package:jadosoft_officer/features/order/presentation/bloc/order_event.dart';
import 'package:jadosoft_officer/features/order/presentation/bloc/order_state.dart';
import 'package:jadosoft_officer/features/order/domain/usecases/create_order_usecase.dart';
import 'package:jadosoft_officer/features/cart/cart_cubit.dart';
import 'package:jadosoft_officer/features/cart/cart_item.dart';

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController();
  String _provider = 'mpesa';
  bool _placing = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder(CartState cart) async {
    if (!_formKey.currentState!.validate()) return;
    if (cart.isEmpty) return;
    setState(() => _placing = true);

    final orderBloc = context.read<OrderBloc>();
    final notes = 'Phone: ${_phoneCtrl.text.trim()} | Provider: $_provider';

    if (cart.items.length == 1) {
      orderBloc.add(OrderCreateRequested(
        CreateOrderParams(
          variantId: cart.items.first.variantId,
          quantity: cart.items.first.quantity,
          notes: notes,
        ),
      ));
    } else {
      orderBloc.add(OrderCreateMultipleRequested(
        items: cart.items,
        notes: notes,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final cart = context.watch<CartCubit>().state;

    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrderOperationSuccess) {
          setState(() => _placing = false);
          _showPaymentPendingDialog(context, cart);
        }
        if (state is OrderFailure) {
          setState(() => _placing = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: scheme.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Checkout'),
          centerTitle: false,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SectionHeader(
                    icon: Icons.receipt_long_outlined,
                    title: 'Order Summary'),
                const SizedBox(height: 12),
                _OrderSummaryCard(cart: cart),
                const SizedBox(height: 20),

                _SectionHeader(
                    icon: Icons.payment_outlined,
                    title: 'Payment Method'),
                const SizedBox(height: 12),
                _PaymentMethodSelector(
                  selected: _provider,
                  onChanged: (v) => setState(() => _provider = v),
                ),
                const SizedBox(height: 20),

                _SectionHeader(
                    icon: Icons.phone_outlined,
                    title: 'Payment Phone Number'),
                const SizedBox(height: 8),
                Text(
                  'Enter the phone number registered with ${_provider == 'mpesa' ? 'M-Pesa' : 'Airtel Money'}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    hintText:
                        _provider == 'mpesa' ? '07XXXXXXXX' : '06XXXXXXXX',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    border: const OutlineInputBorder(),
                    filled: true,
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Phone number is required';
                    }
                    final digits =
                        v.trim().replaceAll(RegExp(r'[\s\-+]'), '');
                    if (!RegExp(r'^\d{9,12}$').hasMatch(digits)) {
                      return 'Enter a valid phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          Text(
                            '${cart.currency} ${cart.total.toStringAsFixed(0)}',
                            style: Theme.of(context)
                                .textTheme
                                .titleLarge
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: scheme.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _placing || cart.isEmpty
                              ? null
                              : () => _placeOrder(cart),
                          icon: _placing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.lock_outlined),
                          label: Text(_placing
                              ? 'Placing order...'
                              : 'Place Order — ${cart.currency} ${cart.total.toStringAsFixed(0)}'),
                          style: FilledButton.styleFrom(
                            padding:
                                const EdgeInsets.symmetric(vertical: 16),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'You will receive a payment prompt on your phone.\nEnter your PIN to confirm.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showPaymentPendingDialog(BuildContext context, CartState cart) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        icon: const Icon(Icons.phone_in_talk_outlined,
            size: 48, color: Colors.green),
        title: const Text('Check Your Phone'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'A payment request of ${cart.currency} ${cart.total.toStringAsFixed(0)} '
              'has been sent to ${_phoneCtrl.text.trim()}.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Enter your ${_provider == 'mpesa' ? 'M-Pesa' : 'Airtel Money'} PIN to confirm.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () {
              context.read<CartCubit>().clear();
              Navigator.pop(context);
              context.go(AppRouter.orderList);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }
}

// ── Section header ───────────────────────────────────────────

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icon, size: 18, color: scheme.primary),
        const SizedBox(width: 8),
        Text(title,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w700)),
      ],
    );
  }
}

// ── Order summary card ───────────────────────────────────────

class _OrderSummaryCard extends StatelessWidget {
  final CartState cart;
  const _OrderSummaryCard({required this.cart});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ...cart.items.map(
              (item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.productName,
                              style: textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w600)),
                          Text(
                            '${cart.currency} ${item.unitPrice.toStringAsFixed(0)} × ${item.quantity}',
                            style: textTheme.bodySmall
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${cart.currency} ${item.subtotal.toStringAsFixed(0)}',
                      style: textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total',
                    style: textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
                Text(
                  '${cart.currency} ${cart.total.toStringAsFixed(0)}',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Payment method selector ──────────────────────────────────

class _PaymentMethodSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  const _PaymentMethodSelector(
      {required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _ProviderCard(
            label: 'M-Pesa',
            subtitle: 'Vodacom / Halotel',
            icon: Icons.sim_card_outlined,
            color: Colors.green,
            selected: selected == 'mpesa',
            onTap: () => onChanged('mpesa'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ProviderCard(
            label: 'Airtel Money',
            subtitle: 'Airtel Tanzania',
            icon: Icons.sim_card_outlined,
            color: Colors.red,
            selected: selected == 'airtel',
            onTap: () => onChanged('airtel'),
          ),
        ),
      ],
    );
  }
}

class _ProviderCard extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _ProviderCard({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.08)
              : scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon,
                color: selected ? color : scheme.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: selected ? color : null,
                    )),
            Text(subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    )),
          ],
        ),
      ),
    );
  }
}