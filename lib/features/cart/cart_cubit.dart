// cart_cubit.dart — Jado Lite Customer App
import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jadosoft_officer/features/cart/cart_item.dart';

class CartState {
  final List<CartItem> items;
  const CartState({this.items = const []});

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
  double get total => items.fold(0.0, (sum, i) => sum + i.subtotal);
  bool get isEmpty => items.isEmpty;
  String get currency => items.isNotEmpty ? items.first.currency : 'TZS';

  CartState copyWith({List<CartItem>? items}) =>
      CartState(items: items ?? this.items);
}

class CartCubit extends Cubit<CartState> {
  static const _key = 'jado_cart_v1';

  CartCubit() : super(const CartState()) {
    _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return;
      final list = jsonDecode(raw) as List<dynamic>;
      final items = list
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
      emit(CartState(items: items));
    } catch (_) {}
  }

  Future<void> _save(List<CartItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  Future<void> addItem(CartItem newItem) async {
    final items = List<CartItem>.from(state.items);
    final idx =
        items.indexWhere((i) => i.variantId == newItem.variantId);
    if (idx >= 0) {
      items[idx] =
          items[idx].copyWith(quantity: items[idx].quantity + newItem.quantity);
    } else {
      items.add(newItem);
    }
    emit(state.copyWith(items: items));
    await _save(items);
  }

  Future<void> updateQuantity(String variantId, int quantity) async {
    final items = List<CartItem>.from(state.items);
    final idx = items.indexWhere((i) => i.variantId == variantId);
    if (idx < 0) return;
    if (quantity <= 0) {
      items.removeAt(idx);
    } else {
      items[idx] = items[idx].copyWith(quantity: quantity);
    }
    emit(state.copyWith(items: items));
    await _save(items);
  }

  Future<void> removeItem(String variantId) async {
    final items =
        state.items.where((i) => i.variantId != variantId).toList();
    emit(state.copyWith(items: items));
    await _save(items);
  }

  Future<void> clear() async {
    emit(const CartState());
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}