import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../models/Shop.dart';
import '../../../services/data_service.dart';
import '../../../themes/app_theme.dart';

/// One order, as a card - shared by My Profile's recent-orders section and
/// the dedicated Orders list, so both read identically. Resolves the
/// merchant's name from `shopId` via `DataService.getShopById` (session
/// cached, so this is free after the first order in a given shop).
class OrderCard extends StatelessWidget {
  final String orderId;
  final Map<String, dynamic> data;
  final VoidCallback onTap;

  const OrderCard({
    Key? key,
    required this.orderId,
    required this.data,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Timestamp? date = data['dateOfOrder'] as Timestamp?;
    final double total = (data['total'] as num?)?.toDouble() ?? 0;
    final String status = (data['status'] ?? 'placed').toString();
    final String shopId = data['shopId']?.toString() ?? '';

    return Material(
      color: Theme.of(context).cardColor,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Order #${orderId.substring(0, orderId.length > 8 ? 8 : orderId.length)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  _StatusBadge(status: status),
                ],
              ),
              const SizedBox(height: 4),
              if (shopId.isNotEmpty)
                FutureBuilder<Shop?>(
                  future: DataService.to.getShopById(shopId),
                  builder: (BuildContext context, AsyncSnapshot<Shop?> snapshot) {
                    final String? name = snapshot.data?.name;
                    if (name == null || name.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        name,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    );
                  },
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    date == null ? 'Processing'.tr : DateFormat.yMMMd().format(date.toDate()),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    '${total.toStringAsFixed(2)} ${data['currencyType'] ?? ''}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: Theme.of(context).colorScheme.primary,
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

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final String normal = status.toLowerCase();
    final bool delivered = normal.contains('deliver') && !normal.contains('out_for');
    final bool cancelled = normal.contains('cancel');
    final Color color = cancelled
        ? Theme.of(context).colorScheme.error
        : delivered
            ? AppTheme.brandSeed
            : AppTheme.amber;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        _titleCase(status),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}

String _titleCase(String value) {
  final String text = value.replaceAll('_', ' ');
  return text.isEmpty ? 'Placed' : '${text[0].toUpperCase()}${text.substring(1)}';
}
