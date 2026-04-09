import '../models/daily_report_model.dart';
import 'daily_report_remote_datasource.dart';

class DailyReportMockDataSource implements DailyReportRemoteDataSource {
  static int _idCounter = 100;

  // Scoped to the authenticated officer (off-001) — officer app only sees own reports
  final List<Map<String, dynamic>> _store = [
    {
      'id': 'dr-001',
      'officer_id': 'off-001',
      'officer_name': 'Amina Juma',
      'officer_email': 'amina.juma@barick.co.tz',
      'officer_phone': '+255 712 345 678',
      'officer_role': 'Senior Marketing Officer',
      'officer_status': 'active',
      'report_number': 'RPT-2026-001',
      'report_date': '2026-03-10',
      'submitted_at': '2026-03-10T17:30:00.000Z',
      'reviewed_at': '2026-03-11T09:15:00.000Z',
      'visited_customers': [
        {
          'customerBusinessName': 'Mbeya Dawa Centre',
          'customerOwnerName': 'Hassan Mwenda',
          'customerOfficeName': 'Mbeya Dawa Centre Ltd',
          'customerPhone': '+255 713 111 222',
          'customerContactPerson': 'Sarah Mwenda',
          'customerContactPhone': '+255 713 111 333',
          'customerAddress': 'Mbeya CBD, Kariakoo Street',
          'customerGpsLat': '-8.9094',
          'customerGpsLng': '33.4607',
          'visitTime': '09:30',
          'promotedProducts': ['Paracetamol 500mg', 'Amoxicillin 250mg'],
          'discussionSummary':
              'Discussed new antibiotic range and bulk pricing. Customer expressed interest in monthly supply agreement.',
          'visitNotes': 'Follow up on pricing proposal by Friday.',
          'visitImageUrls': [],
          'visitDocumentUrls': [],
        },
      ],
      'key_outcomes':
          'Secured 2 potential supply agreements.',
      'challenges_faced': 'Traffic delays in CBD caused 30 minute delay.',
      'next_day_plan': 'Visit 3 pharmacies in Uyole area.',
      'custom_body': null,
      'is_customized': false,
      'reviewed_by_name': 'Dr. Joseph Barick',
      'reviewed_by_role': 'Head Marketing Officer',
      'admin_feedback':
          'Excellent work Amina. The supply agreement follow-up is critical.',
      'review_decision': 'approved',
      'status': 'approved',
      'created_at': '2026-03-10T17:00:00.000Z',
    },
    {
      'id': 'dr-004',
      'officer_id': 'off-001',
      'officer_name': 'Amina Juma',
      'officer_email': 'amina.juma@barick.co.tz',
      'officer_phone': '+255 712 345 678',
      'officer_role': 'Senior Marketing Officer',
      'officer_status': 'active',
      'report_number': 'RPT-2026-004',
      'report_date': '2026-03-12',
      'submitted_at': null,
      'reviewed_at': null,
      'visited_customers': [],
      'key_outcomes': null,
      'challenges_faced': null,
      'next_day_plan': null,
      'custom_body': null,
      'is_customized': false,
      'reviewed_by_name': null,
      'reviewed_by_role': null,
      'admin_feedback': null,
      'review_decision': null,
      'status': 'draft',
      'created_at': '2026-03-12T08:00:00.000Z',
    },
  ];

  Future<void> _delay() => Future.delayed(const Duration(milliseconds: 400));

  @override
  Future<List<DailyReportModel>> getAll() async {
    await _delay();
    return _store.map((e) => DailyReportModel.fromJson(Map.from(e))).toList();
  }

  @override
  Future<DailyReportModel> getById(String id) async {
    await _delay();
    final item = _store.firstWhere(
      (e) => e['id'] == id,
      orElse: () => throw Exception('DailyReport not found'),
    );
    return DailyReportModel.fromJson(Map.from(item));
  }

  @override
  Future<DailyReportModel> create(Map<String, dynamic> data) async {
    await _delay();
    final id = 'dr-${_idCounter.toString().padLeft(3, '0')}';
    _idCounter++;
    final newItem = {
      'id': id,
      'officer_id': data['officer_id'] ?? '',
      'officer_name': data['officer_name'],
      'officer_email': data['officer_email'],
      'officer_phone': data['officer_phone'],
      'officer_role': data['officer_role'],
      'officer_status': data['officer_status'],
      'report_number': 'RPT-2026-${_idCounter.toString().padLeft(3, '0')}',
      'report_date':
          data['report_date'] ??
          DateTime.now().toIso8601String().substring(0, 10),
      'submitted_at': null,
      'reviewed_at': null,
      'visited_customers': data['visited_customers'] ?? [],
      'key_outcomes': data['key_outcomes'],
      'challenges_faced': data['challenges_faced'],
      'next_day_plan': data['next_day_plan'],
      'custom_body': data['custom_body'],
      'is_customized': data['is_customized'] ?? false,
      'reviewed_by_name': null,
      'reviewed_by_role': null,
      'admin_feedback': null,
      'review_decision': null,
      'status': 'draft',
      'created_at': DateTime.now().toIso8601String(),
    };
    _store.add(newItem);
    return DailyReportModel.fromJson(newItem);
  }

  @override
  Future<DailyReportModel> update(String id, Map<String, dynamic> data) async {
    await _delay();
    final index = _store.indexWhere((e) => e['id'] == id);
    if (index == -1) throw Exception('DailyReport not found');
    _store[index] = {..._store[index], ...data};
    return DailyReportModel.fromJson(Map.from(_store[index]));
  }

  @override
  Future<void> delete(String id) async {
    await _delay();
    _store.removeWhere((e) => e['id'] == id);
  }

  @override
  Future<DailyReportModel> submit(String id) async {
    await _delay();
    final index = _store.indexWhere((e) => e['id'] == id);
    if (index == -1) throw Exception('DailyReport not found');
    _store[index] = {
      ..._store[index],
      'status': 'submitted',
      'submitted_at': DateTime.now().toIso8601String(),
    };
    return DailyReportModel.fromJson(Map.from(_store[index]));
  }
}