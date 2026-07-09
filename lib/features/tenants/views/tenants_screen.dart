import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/widgets/async_value_view.dart';
import '../../../shared/widgets/metric_tile.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../rooms/models/room_models.dart';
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

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.propertyId == null
              ? 'Quan ly khach thue'
              : 'Khach thue khu tro',
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => widget.propertyId == null
            ? ref.refresh(tenantsProvider.future)
            : ref.refresh(propertyTenantsProvider(widget.propertyId!).future),
        child: AsyncValueView<List<RoomTenant>>(
          value: tenants,
          data: (items) {
            final filtered = _filtered(items);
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
                      label: 'Tong khach',
                      value: '${items.length}',
                      icon: Icons.people_outline,
                    ),
                    MetricTile(
                      label: 'Dai dien HD',
                      value: '$primaryCount',
                      icon: Icons.star_outline,
                      color: const Color(0xFFD46211),
                    ),
                    MetricTile(
                      label: 'Da tam tru',
                      value: '$registeredCount',
                      icon: Icons.verified_outlined,
                      color: const Color(0xFF10B981),
                    ),
                    MetricTile(
                      label: 'Phong co khach',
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
                    labelText: 'Tim theo ten, SDT, email, phong',
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<TenantFilter>(
                    segments: const [
                      ButtonSegment(
                        value: TenantFilter.all,
                        icon: Icon(Icons.people_outline),
                        label: Text('Tat ca'),
                      ),
                      ButtonSegment(
                        value: TenantFilter.primary,
                        icon: Icon(Icons.star_outline),
                        label: Text('Dai dien'),
                      ),
                      ButtonSegment(
                        value: TenantFilter.registered,
                        icon: Icon(Icons.verified_outlined),
                        label: Text('Tam tru'),
                      ),
                      ButtonSegment(
                        value: TenantFilter.unregistered,
                        icon: Icon(Icons.info_outline),
                        label: Text('Chua tam tru'),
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
                  title: 'Danh sach khach thue',
                  subtitle: '${filtered.length} ket qua',
                ),
                const SizedBox(height: 10),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(
                      child: Text(
                        'Chua co khach thue phu hop. Khach thue duoc tao qua luong Cho thue phong.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  for (final tenant in filtered) ...[
                    _TenantCard(
                      tenant: tenant,
                      onTap: tenant.propertyId == null || tenant.roomId == null
                          ? null
                          : () => context.go(
                              '/app/properties/${tenant.propertyId}/rooms/${tenant.roomId}',
                            ),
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

  List<RoomTenant> _filtered(List<RoomTenant> tenants) {
    final query = _query.trim().toLowerCase();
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
      return matchesFilter && matchesQuery;
    }).toList();
  }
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
                              ? 'Chua gan phong'
                              : [
                                  if (tenant.propertyName != null)
                                    tenant.propertyName,
                                  if (tenant.floorNumber != null)
                                    'Tang ${tenant.floorNumber}',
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
                    label: tenant.isPrimary ? 'Dai dien' : 'Thanh vien',
                    icon: tenant.isPrimary
                        ? Icons.star_outline
                        : Icons.person_outline,
                    color: tenant.isPrimary
                        ? const Color(0xFF0EA5E9)
                        : const Color(0xFF6B594E),
                  ),
                  StatusBadge(
                    label: tenant.isTemporaryResidenceRegistered
                        ? 'Da tam tru'
                        : 'Chua tam tru',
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
