// Check-in form. Uses real API fields only.
// Customer picker: dropdown (≤5) or searchable list (>5).
// Photo picker: camera or gallery, shown as thumbnails before check-in.
// GPS: auto-captured when form opens; officer can retry manually.

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../../customer/domain/entities/customer_entity.dart';
import '../../../customer/presentation/bloc/customer_bloc.dart';
import '../../../customer/presentation/bloc/customer_event.dart';
import '../../../customer/presentation/bloc/customer_state.dart';
import '../enums/visit_form_node.dart';
import '../bloc/visit_bloc.dart';
import '../bloc/visit_event.dart';
import '../bloc/visit_state.dart';
import '../../domain/usecases/visit_usecases.dart';

class VisitFormPage extends StatefulWidget {
  final VisitFormNode mode;
  final String? id;

  const VisitFormPage({super.key, this.mode = VisitFormNode.create, this.id});

  @override
  State<VisitFormPage> createState() => _VisitFormPageState();
}

class _VisitFormPageState extends State<VisitFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _objectiveCtrl = TextEditingController();
  final _searchCtrl = TextEditingController();

  String _visitType = 'routine';
  CustomerEntity? _selectedCustomer;
  String _searchQuery = '';
  final List<File> _pendingPhotos = [];
  final _imagePicker = ImagePicker();

  // GPS state
  double? _latitude;
  double? _longitude;
  int? _gpsAccuracy;
  bool _gpsLoading = false;
  String? _gpsError;

  static const _visitTypes = [
    ('routine', 'Routine'),
    ('follow_up', 'Follow-up'),
    ('promotional', 'Promotional'),
    ('collection', 'Collection'),
    ('urgent', 'Urgent'),
  ];

  @override
  void initState() {
    super.initState();
    // Auto-capture GPS when the form opens
    WidgetsBinding.instance.addPostFrameCallback((_) => _captureGps());
  }

  @override
  void dispose() {
    _objectiveCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String? get _officerActorId {
    final auth = context.read<AuthBloc>().state;
    return auth is AuthAuthenticated ? auth.activeSession.user.actorId : null;
  }

  // ── GPS capture ───────────────────────────────────────────────────────────
  Future<void> _captureGps() async {
    if (!mounted) return;
    setState(() {
      _gpsLoading = true;
      _gpsError = null;
    });
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) setState(() => _gpsError = 'Location services disabled.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(
            () => _gpsError = permission == LocationPermission.deniedForever
                ? 'Location permission permanently denied. Enable in settings.'
                : 'Location permission denied.',
          );
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 20),
      );

      if (mounted) {
        setState(() {
          _latitude = position.latitude;
          _longitude = position.longitude;
          _gpsAccuracy = position.accuracy.round();
          _gpsError = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(
          () => _gpsError =
              'GPS unavailable. Check-in will proceed without location.',
        );
      }
    } finally {
      if (mounted) setState(() => _gpsLoading = false);
    }
  }

  // ── Submit ────────────────────────────────────────────────────────────────
  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a customer')));
      return;
    }
    context.read<VisitBloc>().add(
          VisitCheckInRequested(
            params: CheckInParams(
              customerId: _selectedCustomer!.id,
              visitType: _visitType,
              objective: _objectiveCtrl.text.trim().isNotEmpty
                  ? _objectiveCtrl.text.trim()
                  : null,
              latitude: _latitude,
              longitude: _longitude,
              gpsAccuracyMeters: _gpsAccuracy,
            ),
            pendingPhotos: List.unmodifiable(_pendingPhotos),
          ),
        );
  }

  // ── Photo picker ──────────────────────────────────────────────────────────
  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await _imagePicker.pickImage(
      source: source,
      imageQuality: 70, // ← was 85
      maxWidth: 1280, // ← was 1920
      maxHeight: 1280, // ← add this
    );
    if (picked != null) {
      setState(() => _pendingPhotos.add(File(picked.path)));
    }
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickPhoto(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Check In')),
      body: BlocListener<VisitBloc, VisitState>(
        listener: (c, s) {
          if (s is VisitOperationSuccess) {
            ScaffoldMessenger.of(
              c,
            ).showSnackBar(SnackBar(content: Text(s.message)));
            Navigator.of(c).pop();
          }
          if (s is VisitFailure) {
            ScaffoldMessenger.of(c).showSnackBar(
              SnackBar(content: Text(s.message), backgroundColor: scheme.error),
            );
          }
        },
        child: BlocBuilder<VisitBloc, VisitState>(
          builder: (c, visitState) {
            if (visitState is VisitLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── GPS status banner ─────────────────────────
                    _gpsBanner(scheme),
                    const SizedBox(height: 24),

                    // ── Customer picker ───────────────────────────
                    BlocBuilder<CustomerBloc, CustomerState>(
                      builder: (_, custState) =>
                          _customerPicker(scheme, custState),
                    ),
                    const SizedBox(height: 16),

                    // ── Visit Type ────────────────────────────────
                    DropdownButtonFormField<String>(
                      initialValue: _visitType,
                      decoration: const InputDecoration(
                        labelText: 'Visit Type',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: _visitTypes
                          .map(
                            (t) => DropdownMenuItem(
                              value: t.$1,
                              child: Text(t.$2),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _visitType = v!),
                    ),
                    const SizedBox(height: 16),

                    // ── Objective ─────────────────────────────────
                    TextFormField(
                      controller: _objectiveCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Objective (optional)',
                        hintText: 'Purpose of this visit...',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),

                    // ── Photos ────────────────────────────────────
                    _photoPicker(scheme),
                    const SizedBox(height: 32),

                    // ── Submit ────────────────────────────────────
                    FilledButton.icon(
                      onPressed: _submit,
                      icon: const Icon(Icons.login),
                      label: const Text('Check In'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── GPS banner ────────────────────────────────────────────────────────────
  Widget _gpsBanner(ColorScheme scheme) {
    final hasGps = _latitude != null && _longitude != null;

    if (_gpsLoading) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: scheme.primary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Capturing GPS location...',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer),
            ),
          ],
        ),
      );
    }

    if (hasGps) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            const Icon(Icons.gps_fixed, color: Colors.green, size: 18),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'GPS captured (±${_gpsAccuracy ?? '?'}m)',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.green.shade700),
              ),
            ),
            TextButton.icon(
              onPressed: _captureGps,
              icon: const Icon(Icons.refresh, size: 14),
              label: const Text('Retry'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                foregroundColor: Colors.green.shade700,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
      );
    }

    // GPS failed or not available
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: (_gpsError != null ? Colors.orange : scheme.primaryContainer)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: (_gpsError != null ? Colors.orange : scheme.primary)
              .withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _gpsError != null ? Icons.gps_not_fixed : Icons.gps_fixed,
            color: _gpsError != null ? Colors.orange : scheme.primary,
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              _gpsError ?? 'GPS location will be recorded at check-in.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _gpsError != null
                        ? Colors.orange.shade800
                        : scheme.onPrimaryContainer,
                  ),
            ),
          ),
          if (_gpsError != null)
            TextButton.icon(
              onPressed: _captureGps,
              icon: const Icon(Icons.refresh, size: 14),
              label: const Text('Retry'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                foregroundColor: Colors.orange.shade800,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
        ],
      ),
    );
  }

  Widget _photoPicker(ColorScheme scheme) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.photo_library_outlined,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                'Photos',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: _showPickerOptions,
                icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                label: const Text('Add Photo'),
              ),
            ],
          ),
          if (_pendingPhotos.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _pendingPhotos.length,
                itemBuilder: (_, i) => _photoThumb(scheme, i),
              ),
            ),
          ] else
            Text(
              'You can also add photos after check-in.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant.withValues(alpha: 0.7),
                  ),
            ),
        ],
      );

  Widget _photoThumb(ColorScheme scheme, int i) => Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.file(
                _pendingPhotos[i],
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => setState(() => _pendingPhotos.removeAt(i)),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.all(3),
                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      );

  // ── Customer picker ───────────────────────────────────────────────────────
  Widget _customerPicker(ColorScheme scheme, CustomerState state) {
    if (state is CustomerLoading || state is CustomerInitial) {
      return InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Customer',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.store_outlined),
        ),
        child: const SizedBox(
          height: 20,
          child: Center(child: LinearProgressIndicator()),
        ),
      );
    }

    if (state is CustomerFailure) {
      return InputDecorator(
        decoration: InputDecoration(
          labelText: 'Customer',
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.store_outlined),
          errorText: 'Failed to load — tap to retry',
          suffix: IconButton(
            icon: const Icon(Icons.refresh, size: 18),
            onPressed: () =>
                context.read<CustomerBloc>().add(CustomerLoadAllRequested()),
          ),
        ),
        child: const SizedBox.shrink(),
      );
    }

    final List<CustomerEntity> all =
        state is CustomerListLoaded ? state.items : <CustomerEntity>[];

    final actorId = _officerActorId;
    final customers = (actorId != null && actorId.isNotEmpty)
        ? all
            .where(
              (c) =>
                  c.assignedOfficerId == actorId || c.assignedOfficerId == null,
            )
            .toList()
        : all;

    if (customers.isEmpty) {
      return InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Customer',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.store_outlined),
        ),
        child: Text(
          'No customers assigned to you.',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final filtered = _searchQuery.isEmpty
        ? customers
        : customers.where((c) {
            final q = _searchQuery.toLowerCase();
            return c.name.toLowerCase().contains(q) ||
                c.id.toLowerCase().contains(q) ||
                (c.code?.toLowerCase().contains(q) ?? false);
          }).toList();

    if (customers.length > 5) {
      return _searchablePicker(scheme, filtered);
    }

    return DropdownButtonFormField<CustomerEntity>(
      decoration: const InputDecoration(
        labelText: 'Customer *',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.store_outlined),
      ),
      hint: const Text('Select customer'),
      items: customers
          .map(
            (c) => DropdownMenuItem(
              value: c,
              child: Text(c.displayName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (v) => setState(() => _selectedCustomer = v),
      validator: (_) =>
          _selectedCustomer == null ? 'Customer is required' : null,
    );
  }

  Widget _searchablePicker(ColorScheme scheme, List<CustomerEntity> filtered) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _searchCtrl,
          decoration: InputDecoration(
            labelText: 'Search Customer *',
            hintText: 'Name, code, or ID...',
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 18),
                    onPressed: () {
                      _searchCtrl.clear();
                      setState(() => _searchQuery = '');
                    },
                  )
                : null,
          ),
          onChanged: (v) => setState(() => _searchQuery = v),
        ),
        if (_selectedCustomer != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: scheme.primary, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _selectedCustomer!.displayName,
                        style: TextStyle(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      if (_selectedCustomer!.code != null)
                        Text(
                          _selectedCustomer!.code!,
                          style: TextStyle(
                            fontSize: 10,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () => setState(() => _selectedCustomer = null),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (_selectedCustomer == null || _searchQuery.isNotEmpty) ...[
          const SizedBox(height: 4),
          Container(
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              border: Border.all(color: scheme.outline.withValues(alpha: 0.5)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: filtered.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'No customers found.',
                      style: TextStyle(color: scheme.onSurfaceVariant),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final c = filtered[i];
                      final selected = _selectedCustomer?.id == c.id;
                      return ListTile(
                        dense: true,
                        selected: selected,
                        selectedTileColor: scheme.primaryContainer.withValues(
                          alpha: 0.3,
                        ),
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundColor: scheme.surfaceContainerHighest,
                          child: Text(
                            c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.primary,
                            ),
                          ),
                        ),
                        title: Text(
                          c.displayName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text(
                          [
                            if (c.code != null) c.code!,
                            if (c.city != null) c.city!,
                          ].join(' · ').isNotEmpty
                              ? [
                                  if (c.code != null) c.code!,
                                  if (c.city != null) c.city!,
                                ].join(' · ')
                              : c.id,
                          style: TextStyle(
                            fontSize: 10,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                        onTap: () => setState(() {
                          _selectedCustomer = c;
                          _searchQuery = '';
                          _searchCtrl.clear();
                        }),
                      );
                    },
                  ),
          ),
        ],
      ],
    );
  }
}
