import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../properties/models/property_models.dart';
import '../../properties/view_models/properties_view_model.dart';
import '../../rooms/models/room_models.dart';
import '../../rooms/view_models/rooms_view_model.dart';
import '../view_models/tenants_view_model.dart';

class TenantsScreen extends ConsumerStatefulWidget {
  const TenantsScreen({super.key, this.propertyId});

  final int? propertyId;

  @override
  ConsumerState<TenantsScreen> createState() => _TenantsScreenState();
}

class _TenantsScreenState extends ConsumerState<TenantsScreen> {
  final _searchController = TextEditingController();
  TenantFilter _filter = TenantFilter.all;
  int? _selectedPropertyId;
  int? _selectedFloorNumber;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tenants = widget.propertyId == null
        ? ref.watch(tenantsProvider)
        : ref.watch(propertyTenantsProvider(widget.propertyId!));
    final properties = ref.watch(propertiesProvider);
    final activePropertyId = widget.propertyId ?? _selectedPropertyId;
    final activeRooms = activePropertyId == null
        ? null
        : ref.watch(roomsProvider(activePropertyId));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.propertyId == null
              ? 'Quản lý khách thuê'
              : 'Khách thuê khu trọ',
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => widget.propertyId == null
            ? ref.refresh(tenantsProvider.future)
            : ref.refresh(propertyTenantsProvider(widget.propertyId!).future),
        child: AsyncValueView<List<RoomTenant>>(
          value: tenants,
          data: (items) {
            final propertyOptions = _propertyOptions(
              properties.asData?.value.properties,
              items,
            );
            final floorOptions = _floorOptions(
              items,
              activeRooms?.asData?.value,
            );
            final filtered = _filtered(items, floorOptions);
            final primaryCount = items
                .where((tenant) => tenant.isPrimary)
                .length;
            final registeredCount = items
                .where((tenant) => tenant.isTemporaryResidenceRegistered)
                .length;
            final roomCount = items
                .map((tenant) => tenant.roomId)
                .whereType<int>()
                .toSet()
                .length;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GridView.extent(
                  maxCrossAxisExtent: 260,
                  mainAxisExtent: 72,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    MetricTile(
                      label: 'Tổng khách',
                      value: '${items.length}',
                      icon: Icons.people_outline,
                    ),
                    MetricTile(
                      label: 'Đại diện HĐ',
                      value: '$primaryCount',
                      icon: Icons.star_outline,
                      color: const Color(0xFFD46211),
                    ),
                    MetricTile(
                      label: 'Đã tạm trú',
                      value: '$registeredCount',
                      icon: Icons.verified_outlined,
                      color: const Color(0xFF10B981),
                    ),
                    MetricTile(
                      label: 'Phòng có khách',
                      value: '$roomCount',
                      icon: Icons.meeting_room_outlined,
                      color: const Color(0xFFF59E0B),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Tìm theo tên, SĐT, email, phòng',
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 12),
                _TenantFilterPanel(
                  showPropertyFilter: widget.propertyId == null,
                  propertyOptions: propertyOptions,
                  floorOptions: floorOptions,
                  selectedPropertyId: _selectedPropertyId,
                  selectedFloorNumber: _selectedFloorNumber,
                  onPropertyChanged: (value) {
                    setState(() {
                      _selectedPropertyId = value;
                      _selectedFloorNumber = null;
                    });
                  },
                  onFloorChanged: (value) {
                    setState(() => _selectedFloorNumber = value);
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<TenantFilter>(
                    segments: const [
                      ButtonSegment(
                        value: TenantFilter.all,
                        icon: Icon(Icons.people_outline),
                        label: Text('Tất cả'),
                      ),
                      ButtonSegment(
                        value: TenantFilter.primary,
                        icon: Icon(Icons.star_outline),
                        label: Text('Đại diện'),
                      ),
                      ButtonSegment(
                        value: TenantFilter.registered,
                        icon: Icon(Icons.verified_outlined),
                        label: Text('Tạm trú'),
                      ),
                      ButtonSegment(
                        value: TenantFilter.unregistered,
                        icon: Icon(Icons.info_outline),
                        label: Text('Chưa tạm trú'),
                      ),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (value) {
                      setState(() => _filter = value.first);
                    },
                  ),
                ),
                const SizedBox(height: 18),
                SectionHeader(
                  title: 'Danh sách khách thuê',
                  subtitle: '${filtered.length} kết quả',
                ),
                const SizedBox(height: 10),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(
                      child: Text(
                        'Chưa có khách thuê phù hợp. Khách thuê được tạo qua luồng Cho thuê phòng.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  for (final tenant in filtered) ...[
                    _TenantCard(
                      tenant: tenant,
                      onTap: () {
                        if (tenant.tenantId > 0) {
                          context.push('/app/tenants/${tenant.tenantId}');
                          return;
                        }
                        if (tenant.propertyId == null ||
                            tenant.roomId == null) {
                          return;
                        }
                        context.go(
                          '/app/properties/${tenant.propertyId}/rooms/${tenant.roomId}',
                        );
                      },
                    ),
                    const SizedBox(height: 10),
                  ],
              ],
            );
          },
        ),
      ),
    );
  }

  List<RoomTenant> _filtered(List<RoomTenant> tenants, List<int> floorOptions) {
    final query = _query.trim().toLowerCase();
    final activePropertyId = widget.propertyId ?? _selectedPropertyId;
    final activeFloorNumber = floorOptions.contains(_selectedFloorNumber)
        ? _selectedFloorNumber
        : null;
    return tenants.where((tenant) {
      final matchesFilter = switch (_filter) {
        TenantFilter.all => true,
        TenantFilter.primary => tenant.isPrimary,
        TenantFilter.registered => tenant.isTemporaryResidenceRegistered,
        TenantFilter.unregistered => !tenant.isTemporaryResidenceRegistered,
      };
      final matchesQuery =
          query.isEmpty ||
          tenant.fullName.toLowerCase().contains(query) ||
          (tenant.phone?.toLowerCase().contains(query) ?? false) ||
          (tenant.email?.toLowerCase().contains(query) ?? false) ||
          (tenant.roomName?.toLowerCase().contains(query) ?? false) ||
          (tenant.propertyName?.toLowerCase().contains(query) ?? false);
      final matchesProperty =
          activePropertyId == null || tenant.propertyId == activePropertyId;
      final matchesFloor =
          activeFloorNumber == null || tenant.floorNumber == activeFloorNumber;
      return matchesFilter && matchesQuery && matchesProperty && matchesFloor;
    }).toList();
  }

  List<_PropertyFilterOption> _propertyOptions(
    List<PropertyCard>? properties,
    List<RoomTenant> tenants,
  ) {
    final map = <int, String>{};
    for (final property in properties ?? const <PropertyCard>[]) {
      map[property.propertyId] = property.name;
    }
    for (final tenant in tenants) {
      final propertyId = tenant.propertyId;
      final propertyName = tenant.propertyName;
      if (propertyId != null && propertyName != null) {
        map[propertyId] = propertyName;
      }
    }

    final options =
        map.entries
            .map((entry) => _PropertyFilterOption(entry.key, entry.value))
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
    return options;
  }

  List<int> _floorOptions(
    List<RoomTenant> tenants,
    RoomManagementResponse? rooms,
  ) {
    if (rooms != null) {
      return rooms.floors
          .map((floor) => floor.floorNumber)
          .where((floor) => floor > 0)
          .toSet()
          .toList()
        ..sort();
    }

    final activePropertyId = widget.propertyId ?? _selectedPropertyId;
    final floors =
        tenants
            .where(
              (tenant) =>
                  activePropertyId == null ||
                  tenant.propertyId == activePropertyId,
            )
            .map((tenant) => tenant.floorNumber)
            .whereType<int>()
            .toSet()
            .toList()
          ..sort();
    return floors;
  }
}

class _TenantFilterPanel extends StatelessWidget {
  const _TenantFilterPanel({
    required this.showPropertyFilter,
    required this.propertyOptions,
    required this.floorOptions,
    required this.selectedPropertyId,
    required this.selectedFloorNumber,
    required this.onPropertyChanged,
    required this.onFloorChanged,
  });

  final bool showPropertyFilter;
  final List<_PropertyFilterOption> propertyOptions;
  final List<int> floorOptions;
  final int? selectedPropertyId;
  final int? selectedFloorNumber;
  final ValueChanged<int?> onPropertyChanged;
  final ValueChanged<int?> onFloorChanged;

  @override
  Widget build(BuildContext context) {
    final validPropertyId =
        propertyOptions.any((item) => item.propertyId == selectedPropertyId)
        ? selectedPropertyId
        : null;
    final validFloorNumber = floorOptions.contains(selectedFloorNumber)
        ? selectedFloorNumber
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fields = <Widget>[
          if (showPropertyFilter)
            DropdownButtonFormField<int?>(
              key: ValueKey('property-filter-$validPropertyId'),
              initialValue: validPropertyId,
              decoration: const InputDecoration(
                labelText: 'Khu trọ',
                prefixIcon: Icon(Icons.apartment_outlined),
              ),
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text('Tất cả khu trọ'),
                ),
                for (final option in propertyOptions)
                  DropdownMenuItem<int?>(
                    value: option.propertyId,
                    child: Text(option.name),
                  ),
              ],
              onChanged: onPropertyChanged,
            ),
          DropdownButtonFormField<int?>(
            key: ValueKey(
              'floor-filter-${validPropertyId ?? 'all'}-$validFloorNumber-${floorOptions.join(',')}',
            ),
            initialValue: validFloorNumber,
            decoration: const InputDecoration(
              labelText: 'Tầng',
              prefixIcon: Icon(Icons.layers_outlined),
            ),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Tất cả tầng'),
              ),
              for (final floor in floorOptions)
                DropdownMenuItem<int?>(
                  value: floor,
                  child: Text('Tầng $floor'),
                ),
            ],
            onChanged: onFloorChanged,
          ),
        ];

        if (constraints.maxWidth < 640) {
          return Column(
            children: [
              for (final field in fields) ...[
                field,
                if (field != fields.last) const SizedBox(height: 10),
              ],
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final field in fields) ...[
              Expanded(child: field),
              if (field != fields.last) const SizedBox(width: 10),
            ],
          ],
        );
      },
    );
  }
}

class _PropertyFilterOption {
  const _PropertyFilterOption(this.propertyId, this.name);

  final int propertyId;
  final String name;
}

class _TenantCard extends StatelessWidget {
  const _TenantCard({required this.tenant, required this.onTap});

  final RoomTenant tenant;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    child: Text(
                      tenant.fullName.isEmpty
                          ? '?'
                          : tenant.fullName.substring(0, 1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tenant.fullName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tenant.roomName == null
                              ? 'Chưa gán phòng'
                              : [
                                  if (tenant.propertyName != null)
                                    tenant.propertyName,
                                  if (tenant.floorNumber != null)
                                    'Tầng ${tenant.floorNumber}',
                                  tenant.roomName,
                                ].join(' - '),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusBadge(
                    label: tenant.isPrimary ? 'Đại diện' : 'Thành viên',
                    icon: tenant.isPrimary
                        ? Icons.star_outline
                        : Icons.person_outline,
                    color: tenant.isPrimary
                        ? const Color(0xFF0EA5E9)
                        : const Color(0xFF6B594E),
                  ),
                  StatusBadge(
                    label: tenant.isTemporaryResidenceRegistered
                        ? 'Đã tạm trú'
                        : 'Chưa tạm trú',
                    icon: tenant.isTemporaryResidenceRegistered
                        ? Icons.verified_outlined
                        : Icons.info_outline,
                    color: tenant.isTemporaryResidenceRegistered
                        ? const Color(0xFF10B981)
                        : const Color(0xFFF59E0B),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              if (tenant.contractId != null ||
                  tenant.contractStartDate != null ||
                  tenant.contractEndDate != null)
                Text(
                  [
                    if (tenant.contractId != null) 'HD #${tenant.contractId}',
                    if (tenant.contractStartDate != null)
                      tenant.contractStartDate,
                    if (tenant.contractEndDate != null) tenant.contractEndDate,
                  ].join(' - '),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              if (tenant.contractId != null ||
                  tenant.contractStartDate != null ||
                  tenant.contractEndDate != null)
                const SizedBox(height: 8),
              if (tenant.phone != null || tenant.email != null)
                Text(
                  [
                    if (tenant.phone != null) tenant.phone,
                    if (tenant.email != null) tenant.email,
                  ].join(' - '),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum TenantFilter { all, primary, registered, unregistered }
