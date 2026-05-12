import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/context/org_context.dart';
import '../../domain/entities/customer_entity.dart';
import '../../domain/usecases/create_customer_usecase.dart';
import '../../domain/usecases/delete_customer_usecase.dart';
import '../../domain/usecases/get_customer_usecase.dart';
import '../../domain/usecases/get_all_customer_usecase.dart';
import '../../domain/usecases/update_customer_usecase.dart';
import 'customer_event.dart';
import 'customer_state.dart';

class CustomerBloc extends Bloc<CustomerEvent, CustomerState> {
  final GetAllCustomerUseCase getAllUseCase;
  final GetCustomerUseCase getUseCase;
  final CreateCustomerUseCase createUseCase;
  final UpdateCustomerUseCase updateUseCase;
  final DeleteCustomerUseCase deleteUseCase;
  final OrgContext orgContext;

  CustomerBloc({
    required this.getAllUseCase,
    required this.getUseCase,
    required this.createUseCase,
    required this.updateUseCase,
    required this.deleteUseCase,
    required this.orgContext,
  }) : super(CustomerInitial()) {
    on<CustomerLoadAllRequested>(_onLoadAll);
    on<CustomerLoadOneRequested>(_onLoadOne);
    on<CustomerCreateRequested>(_onCreate);
    on<CustomerUpdateRequested>(_onUpdate);
    on<CustomerDeleteRequested>(_onDelete);
    on<CustomerFormReset>((_, emit) => emit(CustomerInitial()));
  }

  /// Load all customers for the org — no officer_id filter.
  ///
  /// The order form (order_form_page.dart) calls customerRepo.getAll() with
  /// no officerId and correctly shows all customers associated with the org.
  /// This bloc previously passed officerId: orgContext.actorId which caused
  /// the API to filter by assigned_officer_id only, missing customers that
  /// were created by this officer but assigned differently, or customers
  /// assigned via other mechanisms.
  ///
  /// Matching the order form pattern ensures the customer list page and the
  /// order form dropdown always show the same set of customers.
  Future<void> _onLoadAll(
    CustomerLoadAllRequested event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerLoading());
    final result = await getAllUseCase(const GetAllCustomerParams());
    result.fold(
      (f) => emit(CustomerFailure(f.message)),
      (paginated) => paginated.items.isEmpty
          ? emit(CustomerEmpty())
          : emit(CustomerListLoaded(paginated.items)),
    );
  }

  Future<void> _onLoadOne(
    CustomerLoadOneRequested event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerLoading());
    final result = await getUseCase(GetCustomerParams(id: event.id));
    result.fold(
      (f) => emit(CustomerFailure(f.message)),
      (item) => emit(CustomerDetailLoaded(item)),
    );
  }

  Future<void> _onCreate(
    CustomerCreateRequested event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerLoading());
    final params = event.params.copyWith(assignedOfficerId: orgContext.actorId);
    final result = await createUseCase(params);
    result.fold(
      (f) => emit(CustomerFailure(f.message)),
      (_) => emit(CustomerOperationSuccess('Customer created')),
    );
  }

  Future<void> _onUpdate(
    CustomerUpdateRequested event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerLoading());
    final result = await updateUseCase(
      UpdateCustomerParams(entity: event.entity),
    );
    result.fold(
      (f) => emit(CustomerFailure(f.message)),
      (_) => emit(CustomerOperationSuccess('Customer updated')),
    );
  }

  Future<void> _onDelete(
    CustomerDeleteRequested event,
    Emitter<CustomerState> emit,
  ) async {
    emit(CustomerLoading());
    final result = await deleteUseCase(DeleteCustomerParams(id: event.id));
    result.fold(
      (f) => emit(CustomerFailure(f.message)),
      (_) => emit(CustomerOperationSuccess('Customer deleted')),
    );
  }
}
