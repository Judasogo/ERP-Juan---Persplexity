import 'package:flutter/material.dart';

class OperationModeSelector extends StatelessWidget {
  const OperationModeSelector({
    required this.isSale,
    required this.onSaleSelected,
    required this.onPurchaseSelected,
    super.key,
  });

  final bool isSale;
  final VoidCallback onSaleSelected;
  final VoidCallback onPurchaseSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.dividerColor),
        borderRadius: BorderRadius.circular(19),
      ),
      child: Row(
        children: [
          Expanded(
            child: _ModeButton(
              label: 'Nueva Venta',
              subtitle: 'Clientes y colaboradores',
              icon: Icons.point_of_sale_rounded,
              active: isSale,
              color: theme.colorScheme.secondary,
              onTap: onSaleSelected,
            ),
          ),
          Expanded(
            child: _ModeButton(
              label: 'Nueva Compra',
              subtitle: 'Solo proveedores',
              icon: Icons.add_shopping_cart_rounded,
              active: !isSale,
              color: theme.colorScheme.primary,
              onTap: onPurchaseSelected,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  const _ModeButton({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.active,
    required this.color,
    required this.onTap,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: active,
        label: '$label. $subtitle',
        child: Material(
          color: active ? color.withValues(alpha: .12) : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(14),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  color: active ? color.withValues(alpha: .65) : Colors.transparent,
                ),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: active ? color.withValues(alpha: .16) : const Color(0xFF101720),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, color: active ? color : const Color(0xFF9AA8B8), size: 19),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: active ? const Color(0xFFF1F4F8) : const Color(0xFF9AA8B8),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: active ? color : const Color(0xFF9AA8B8),
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (active) Icon(Icons.check_circle_rounded, color: color, size: 16),
                ],
              ),
            ),
          ),
        ),
      );
}
