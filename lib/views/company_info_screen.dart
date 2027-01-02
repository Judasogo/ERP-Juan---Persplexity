import 'package:flutter/material.dart';

const _companyInk = Color(0xFFF1F4F8);
const _companyMuted = Color(0xFF9AA8B8);
const _companyBlue = Color(0xFF82AFFF);
const _companyTeal = Color(0xFF47C9A2);
const _companySurface = Color(0xFF151D28);
const _companyBackground = Color(0xFF101720);
const _companyBorder = Color(0xFF283442);

class CompanyInfoScreen extends StatelessWidget {
  const CompanyInfoScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Información de empresa'),
        ),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _CompanyHero(),
                      const SizedBox(height: 22),
                      Text(
                        'Identidad y actividad',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'La información esencial del entorno de trabajo.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 14),
                      const _CompanyDetails(),
                      const SizedBox(height: 16),
                      const _OperatingPrinciple(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _CompanyHero extends StatelessWidget {
  const _CompanyHero();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF253C4C), Color(0xFF182630), Color(0xFF16212B)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFF405665)),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -38,
              top: -58,
              child: Container(
                width: 164,
                height: 164,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: .045), width: 24),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.business_center_outlined, color: _companyTeal, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      'PERFIL COMERCIAL',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: _companyTeal,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.25,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 23),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: _companyBlue.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: _companyBlue.withValues(alpha: .34)),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'J',
                        style: TextStyle(
                          color: _companyBlue,
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 15),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ERP Juan',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  fontSize: 29,
                                  letterSpacing: -.7,
                                ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'Gestión empresarial móvil',
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                  color: _companyMuted,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Una visión clara del negocio, desde las operaciones diarias hasta el control del inventario.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: _companyInk.withValues(alpha: .86),
                        height: 1.5,
                      ),
                ),
              ],
            ),
          ],
        ),
      );
}

class _CompanyDetails extends StatelessWidget {
  const _CompanyDetails();

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: _companySurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _companyBorder),
        ),
        child: const Column(
          children: [
            _CompanyDetailRow(
              icon: Icons.storefront_outlined,
              label: 'Actividad',
              value: 'Compras, ventas e inventario',
              color: _companyBlue,
            ),
            _CompanyDetailRow(
              icon: Icons.cloud_off_outlined,
              label: 'Funcionamiento',
              value: 'Local y sin conexión',
              color: _companyTeal,
              showDivider: false,
            ),
            _CompanyDetailRow(
              icon: Icons.euro_rounded,
              label: 'Moneda',
              value: 'Euro (€)',
              color: _companyBlue,
            ),
            _CompanyDetailRow(
              icon: Icons.percent_rounded,
              label: 'Fiscalidad',
              value: 'IVA fijo del 21%',
              color: Color(0xFFE7B665),
              showDivider: false,
            ),
          ],
        ),
      );
}

class _CompanyDetailRow extends StatelessWidget {
  const _CompanyDetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final bool showDivider;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: color, size: 19),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(label, style: const TextStyle(color: _companyMuted, fontSize: 13)),
                ),
                Flexible(
                  child: Text(
                    value,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: _companyInk,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            if (showDivider) ...[
              const SizedBox(height: 14),
              const Divider(height: 1, color: _companyBorder),
            ],
          ],
        ),
      );
}

class _OperatingPrinciple extends StatelessWidget {
  const _OperatingPrinciple();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: _companyBackground,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _companyBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.verified_user_outlined, color: _companyTeal, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Stock validado en cada venta',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Antes de confirmar una venta se comprueban existencias; cada movimiento queda registrado para su trazabilidad.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}
