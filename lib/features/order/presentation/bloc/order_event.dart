// order_event.dart — Jado Lite Customer App
import '../../domain/usecases/create_order_usecase.dart';
import '../../../cart/cart_item.dart';

abstract class OrderEvent {}

class OrderLoadAllRequested extends OrderEvent {
  final String? actorId;
  OrderLoadAllRequested({this.actorId});
}

class OrderLoadOneRequested extends OrderEvent {
  final String id;
  OrderLoadOneRequested(this.id);
}

class OrderCreateRequested extends OrderEvent {
  final CreateOrderParams params;
  OrderCreateRequested(this.params);
}

/// Places an order with multiple items — adds each to basket then checks out.
class OrderCreateMultipleRequested extends OrderEvent {
  final List<CartItem> items;
  final String? notes;
  OrderCreateMultipleRequested({required this.items, this.notes});
}

class OrderFormReset extends OrderEvent {}

class OrderDeliverRequested extends OrderEvent {
  final String id;
  OrderDeliverRequested(this.id);
}

class OrderCancelRequested extends OrderEvent {
  final String id;
  OrderCancelRequested(this.id);
}