import '../models/weekly_plan_model.dart';
import 'weekly_plan_remote_datasource.dart';

/// Officer-scoped mock — only returns plans belonging to the current officer.
/// Swap [_currentOfficerId] to match whatever auth/session provides in real integration.
class WeeklyPlanMockDataSource implements WeeklyPlanRemoteDataSource {
  static const String _currentOfficerId = 'off-001';

  static final List<Map<String, dynamic>> _store = [
    {
      'id': 'wp-001',
      'officer_id': 'off-001',
      'week_start': '2026-03-09T00:00:00.000Z',
      'week_end': '2026-03-15T23:59:59.000Z',
      'planned_customer_ids': ['cust-001', 'cust-003'],
      'planned_activities':
          'Visit Mbeya City Pharmacy for Q2 pricing review. Follow up Tukuyu Health Store on pending order.',
      'notes': 'Priority: close Paracetamol bulk deal',
      'status': 'submitted',
      'submitted_at': '2026-03-08T18:00:00.000Z',
      'reviewed_at': null,
      'review_notes': null,
      'created_at': '2026-03-07T10:00:00.000Z',
    },
    {
      'id': 'wp-004',
      'officer_id': 'off-001',
      'week_start': '2026-03-16T00:00:00.000Z',
      'week_end': '2026-03-22T23:59:59.000Z',
      'planned_customer_ids': ['cust-005', 'cust-006', 'cust-001'],
      'planned_activities':
          'Expand coverage to Igawa area. Collect pending payments from Soweto. Introduce supplements line to Mbeya City.',
      'notes': 'Aiming for 3 new orders this week',
      'status': 'draft',
      'submitted_at': null,
      'reviewed_at': null,
      'review_notes': null,
      'created_at': '2026-03-13T08:00:00.000Z',
    },
    {
      'id': 'wp-005',
      'officer_id': 'off-001',
      'week_start': '2026-03-23T00:00:00.000Z',
      'week_end': '2026-03-29T23:59:59.000Z',
      'planned_customer_ids': ['cust-002'],
      'planned_activities': 'Demo Hydrocortisone cream at Forest Hill Pharmacy.',
      'notes': 'Will try to add more targets before submission',
      'status': 'rejected',
      'submitted_at': '2026-03-22T16:00:00.000Z',
      'reviewed_at': '2026-03-23T09:00:00.000Z',
      'review_notes': 'Too few customers. Resubmit with at least 3 targets.',
      'created_at': '2026-03-20T11:00:00.000Z',
    },
  ];

  static int _idCounter = 6;

  Future<void> _simulateDelay() =>
      Future.delayed(const Duration(milliseconds: 400));

  @override
  Future<List<WeeklyPlanModel>> getAll() async {
    await _simulateDelay();
    return _store
        .where((e) => e['officer_id'] == _currentOfficerId)
        .map((e) => WeeklyPlanModel.fromJson(e))
        .toList();
  }

  @override
  Future<WeeklyPlanModel> getById(String id) async {
    await _simulateDelay();
    return WeeklyPlanModel.fromJson(
      _store.firstWhere(
        (e) => e['id'] == id && e['officer_id'] == _currentOfficerId,
        orElse: () => throw Exception('Plan not found'),
      ),
    );
  }

  @override
  Future<WeeklyPlanModel> create(Map<String, dynamic> data) async {
    await _simulateDelay();
    final id = _idCounter++;
    final n = {
      'id': 'wp-${id.toString().padLeft(3, '0')}',
      ...data,
      'officer_id': _currentOfficerId,
      'status': 'draft',
      'submitted_at': null,
      'reviewed_at': null,
      'review_notes': null,
      'created_at': DateTime.now().toIso8601String(),
    };
    _store.add(n);
    return WeeklyPlanModel.fromJson(n);
  }

  @override
  Future<WeeklyPlanModel> update(String id, Map<String, dynamic> data) async {
    await _simulateDelay();
    final i = _store.indexWhere(
        (e) => e['id'] == id && e['officer_id'] == _currentOfficerId);
    if (i == -1) throw Exception('Plan not found');
    _store[i] = {
      ..._store[i],
      ...data,
      'id': id,
      'officer_id': _currentOfficerId,
      'created_at': _store[i]['created_at'],
    };
    return WeeklyPlanModel.fromJson(_store[i]);
  }

  @override
  Future<void> delete(String id) async {
    await _simulateDelay();
    final entry = _store.firstWhere(
      (e) => e['id'] == id && e['officer_id'] == _currentOfficerId,
      orElse: () => throw Exception('Plan not found'),
    );
    if (entry['status'] != 'draft') {
      throw Exception('Only draft plans can be deleted');
    }
    _store.removeWhere((e) => e['id'] == id);
  }

  @override
  Future<WeeklyPlanModel> submit(String id) async {
    await _simulateDelay();
    final i = _store.indexWhere(
        (e) => e['id'] == id && e['officer_id'] == _currentOfficerId);
    if (i == -1) throw Exception('Plan not found');
    final currentStatus = _store[i]['status'] as String;
    if (currentStatus != 'draft' && currentStatus != 'rejected') {
      throw Exception('Only draft or rejected plans can be submitted');
    }
    _store[i] = {
      ..._store[i],
      'status': 'submitted',
      'submitted_at': DateTime.now().toIso8601String(),
    };
    return WeeklyPlanModel.fromJson(_store[i]);
  }
}