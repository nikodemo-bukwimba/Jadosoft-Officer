// order_bloc.dart — Jado Lite Customer App
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/services/order_domain_service.dart';
import '../../domain/usecases/create_order_usecase.dart';
import '../../domain/usecases/get_order_usecase.dart';
import '../../domain/usecases/get_all_order_usecase.dart';
import '../../domain/repositories/order_repository.dart';
import 'order_event.dart';
import 'order_state.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final GetAllOrderUseCase getAllUseCase;
  final GetOrderUseCase getUseCase;
  final CreateOrderUseCase createUseCase;
  final OrderDomainService domainService;
  final OrderRepository repository;

  OrderBloc({
    required this.getAllUseCase,
    required this.getUseCase,
    required this.createUseCase,
    required this.domainService,
    required this.repository,
  }) : super(OrderInitial()) {
    on<OrderLoadAllRequested>(_onLoadAll);
    on<OrderLoadOneRequested>(_onLoadOne);
    on<OrderCreateRequested>(_onCreate);
    on<OrderCreateMultipleRequested>(_onCreateMultiple);
    on<OrderFormReset>((_, emit) => emit(OrderInitial()));
    on<OrderDeliverRequested>(_onDeliver);
    on<OrderCancelRequested>(_onCancel);
  }

  Future<void> _onLoadAll(
      OrderLoadAllRequested event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    final result = await getAllUseCase(
      GetAllOrderParams(actorId: event.actorId),
    );
    result.fold(
      (f) => emit(OrderFailure(f.message)),
      (items) => items.isEmpty
          ? emit(OrderEmpty())
          : emit(OrderListLoaded(items)),
    );
  }

  Future<void> _onLoadOne(
      OrderLoadOneRequested event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    final result = await getUseCase(GetOrderParams(id: event.id));
    result.fold(
      (f) => emit(OrderFailure(f.message)),
      (item) => emit(OrderDetailLoaded(item)),
    );
  }

  Future<void> _onCreate(
      OrderCreateRequested event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    final result = await createUseCase(event.params);
    result.fold(
      (f) => emit(OrderFailure(f.message)),
      (orders) => emit(OrderOperationSuccess(
        'Order placed successfully!',
        updatedItem: orders.isNotEmpty ? orders.first : null,
      )),
    );
  }

  /// Multi-item checkout: add each item to basket then checkout once.
  Future<void> _onCreateMultiple(
      OrderCreateMultipleRequested event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    try {
      // Step 1: Add all items to basket
      for (final item in event.items) {
        await repository.addItemToBasket(
          variantId: item.variantId,
          quantity: item.quantity,
        );
      }
      // Step 2: Checkout once
      final result = await repository.checkout(notes: event.notes);
      result.fold(
        (f) => emit(OrderFailure(f.message)),
        (orders) => emit(OrderOperationSuccess(
          'Order placed successfully!',
          updatedItem: orders.isNotEmpty ? orders.first : null,
        )),
      );
    } catch (e) {
      emit(OrderFailure(e.toString()));
    }
  }

  Future<void> _onDeliver(
      OrderDeliverRequested event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    final result = await getUseCase(GetOrderParams(id: event.id));
    result.fold(
      (f) => emit(OrderFailure(f.message)),
      (entity) => emit(OrderOperationSuccess(
        'Delivery confirmed. Thank you!',
        updatedItem: entity,
      )),
    );
  }

  Future<void> _onCancel(
      OrderCancelRequested event, Emitter<OrderState> emit) async {
    emit(OrderLoading());
    final result = await domainService.cancelOrder(event.id);
    result.fold(
      (f) => emit(OrderFailure(f.message)),
      (entity) => emit(OrderOperationSuccess(
        'Order cancelled successfully.',
        updatedItem: entity,
      )),
    );
  }
}