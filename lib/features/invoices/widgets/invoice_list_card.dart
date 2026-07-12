import 'package:flutter/material.dart';

import '../../../shared/widgets/status_badge.dart';
import '../models/invoice_models.dart';

class InvoiceListCard extends StatelessWidget {
  const InvoiceListCard({
    super.key,
    required this.item,
    required this.onOpen,
  });

  final InvoiceListItem item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${item.roomName} · ${item.propertyName}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.tenantName ?? 'Khách thuê',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  StatusBadge(
                    label: item.statusLabel,
                    color: switch (item.status.toLowerCase()) {
                      'paid' => const Color(0xFF10B981),
                      'overdue' => const Color(0xFFEF4444),
                      'cancelled' || 'canceled' => const Color(0xFF6B594E),
                      _ => const Color(0xFFF59E0B),
                    },
                  ),
                  StatusBadge(
                    label: item.periodLabel,
                    icon: Icons.calendar_month_outlined,
                    color: const Color(0xFF0EA5E9),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Hạn TT: ${formatInvoiceDate(item.dueDate)}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Text(
                    formatInvoiceMoney(item.totalAmount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
