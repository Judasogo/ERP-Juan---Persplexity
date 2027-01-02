import 'package:flutter/material.dart';

import 'controllers/erp_controller.dart';
import 'models/contact.dart';
import 'models/product.dart';
import 'models/sale_line_item.dart';
import 'models/transaction_model.dart';
import 'utils/money.dart';
import 'views/company_info_screen.dart';
import 'views/operation_mode_selector.dart';
import 'views/quick_operation_sheet.dart';

void main() => runApp(const ErpJuanApp());

const _background = Color(0xFF0D1219);
const _surface = Color(0xFF151D28);
const _surfaceAlt = Color(0xFF101720);
const _outline = Color(0xFF283442);
const _blue = Color(0xFF82AFFF);
const _teal = Color(0xFF47C9A2);
const _muted = Color(0xFF9AA8B8);
const _red = Color(0xFFF07878);
const _amber = Color(0xFFE7B665);
const _heading = Color(0xFFF1F4F8);

class ErpJuanApp extends StatelessWidget {
  const ErpJuanApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'ERP Juan',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: _background,
          colorScheme: const ColorScheme.dark(
            primary: _blue,
            secondary: _teal,
            surface: _surface,
            error: _red,
          ),
          useMaterial3: true,
          appBarTheme: const AppBarTheme(
            backgroundColor: _background,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          dividerColor: _outline,
          textTheme: const TextTheme(
            headlineSmall: TextStyle(
              color: _heading,
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: -.45,
            ),
            titleLarge: TextStyle(
              color: _heading,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -.2,
            ),
            titleMedium: TextStyle(
              color: _heading,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
            bodyMedium: TextStyle(
              color: _heading,
              fontSize: 14,
              height: 1.4,
            ),
            bodySmall: TextStyle(
              color: _muted,
              fontSize: 12,
              height: 1.35,
            ),
          ),
          navigationBarTheme: NavigationBarThemeData(
            height: 72,
            backgroundColor: _surface,
            indicatorColor: _blue.withValues(alpha: .13),
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return TextStyle(
                color: selected ? _blue : _muted,
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              );
            }),
            iconTheme: WidgetStateProperty.resolveWith((states) {
              final selected = states.contains(WidgetState.selected);
              return IconThemeData(color: selected ? _blue : _muted, size: 21);
            }),
          ),
          chipTheme: ChipThemeData(
            backgroundColor: _surfaceAlt,
            selectedColor: _blue.withValues(alpha: .15),
            side: const BorderSide(color: _outline),
            labelStyle: const TextStyle(color: _muted, fontSize: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 3),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: _surface,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            titleTextStyle: const TextStyle(
              color: _heading,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          snackBarTheme: SnackBarThemeData(
            backgroundColor: const Color(0xFF263343),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: _blue,
              foregroundColor: const Color(0xFF0C1420),
              textStyle: const TextStyle(fontWeight: FontWeight.w700),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: _surfaceAlt,
            hintStyle: const TextStyle(color: _muted),
            labelStyle: const TextStyle(color: _muted),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _outline),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _outline),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: _blue, width: 1.5),
            ),
          ),
        ),
        home: const MainShell(),
      );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _selectedIndex = 0;
  int _revision = 0;

  void _refresh() => setState(() => _revision++);

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      DashboardScreen(
        onNavigate: (index) => setState(() => _selectedIndex = index),
        onRefresh: _refresh,
        onCompanyInfo: _openCompanyInfo,
      ),
      OperationScreen(onChanged: _refresh),
      StockScreen(onChanged: _refresh),
      HistoryScreen(pendingOnly: true, onChanged: _refresh, key: ValueKey('cobros$_revision')),
      HistoryScreen(pendingOnly: false, onChanged: _refresh, key: ValueKey('kardex$_revision')),
      ContactsScreen(),
    ];
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: List.generate(
            pages.length,
            (index) => KeyedSubtree(key: ValueKey('$_revision-$index'), child: pages[index]),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.point_of_sale_rounded), label: 'Operar'),
          NavigationDestination(icon: Icon(Icons.sell_rounded), label: 'Stock'),
          NavigationDestination(icon: Icon(Icons.schedule_rounded), label: 'Cobros'),
          NavigationDestination(icon: Icon(Icons.swap_vert_rounded), label: 'Kardex'),
          NavigationDestination(icon: Icon(Icons.groups_rounded), label: 'Clientes'),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              heroTag: 'quick-operation-fab',
              onPressed: _openQuickOperation,
              icon: const Icon(Icons.flash_on_rounded),
              label: const Text('Operación rápida'),
            )
          : null,
    );
  }

  Future<void> _openQuickOperation() async {
    final registered = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const QuickOperationSheet(),
    );
    if (registered == true && mounted) _refresh();
  }

  Future<void> _openCompanyInfo() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const CompanyInfoScreen(),
      ),
    );
  }
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.onNavigate,
    required this.onRefresh,
    required this.onCompanyInfo,
    super.key,
  });

  final ValueChanged<int> onNavigate;
  final VoidCallback onRefresh;
  final VoidCallback onCompanyInfo;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Object>>(
        future: Future.wait<Object>([
          ErpController.instance.getProducts(),
          ErpController.instance.getTransactions(),
        ]),
        builder: (context, snapshot) {
          final products = snapshot.data?.first as List<Product>? ?? const [];
          final movements = snapshot.data?.last as List<TransactionModel>? ?? const [];
          final pending = movements.where((item) => item.isSale && !item.isPaid).toList();
          final income = movements
              .where((item) => item.isSale && item.isPaid && _sameMonth(item.date, DateTime.now()))
              .fold<double>(0, (sum, item) => sum + item.totalWithVat);
          final inventoryValue =
              products.fold<double>(0, (sum, item) => sum + item.stock * item.retailWithVat);
          final pendingTotal =
              pending.fold<double>(0, (sum, item) => sum + item.totalWithVat);
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      button: true,
                      label: 'Abrir información de la empresa ERP Juan',
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: onCompanyInfo,
                          borderRadius: BorderRadius.circular(16),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [_blue, Color(0xFF537ED0)],
                                    ),
                                    borderRadius: BorderRadius.circular(15),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _blue.withValues(alpha: .18),
                                        blurRadius: 18,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  alignment: Alignment.center,
                                  child: const Text(
                                    'J',
                                    style: TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF101925),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'ERP Juan',
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: -.3,
                                        ),
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Información de empresa',
                                        style: TextStyle(color: _muted, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios_rounded, color: _muted, size: 14),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filledTonal(
                    tooltip: 'Actualizar',
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                  ),
                  const SizedBox(width: 6),
                ],
              ),
              const SizedBox(height: 20),
              _DashboardHero(
                amount: fmtEuro(income),
              ),
              const SizedBox(height: 18),
              if (pending.isNotEmpty)
                _AlertCard(
                  title: '${pending.length} cobro(s) pendiente(s) · ${fmtEuro(pendingTotal)}',
                  onTap: () => onNavigate(3),
                ),
              if (pending.isNotEmpty) const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: 1.23,
                children: [
                  _MetricCard(
                    title: 'Por cobrar',
                    value: fmtEuro(pendingTotal),
                    detail: '${pending.length} pendientes',
                    icon: Icons.schedule_rounded,
                    color: _red,
                    onTap: () => onNavigate(3),
                  ),
                  _MetricCard(
                    title: 'Ingresos',
                    value: fmtEuro(income),
                    detail: 'Este mes',
                    icon: Icons.euro_rounded,
                    color: _teal,
                  ),
                  _MetricCard(
                    title: 'Valor stock',
                    value: fmtEuro(inventoryValue),
                    detail: 'A precio PVP',
                    icon: Icons.inventory_2_outlined,
                    color: _blue,
                    onTap: () => onNavigate(2),
                  ),
                  _MetricCard(
                    title: 'Stock bajo',
                    value: '${products.where((item) => item.isLowStock).length} prod.',
                    detail: 'Requieren revisión',
                    icon: Icons.error_outline_rounded,
                    color: _amber,
                    onTap: () => onNavigate(2),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: _amber.withValues(alpha: .12),
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: const Icon(Icons.notifications_none_rounded, color: _amber, size: 19),
                        ),
                        const SizedBox(width: 10),
                        const Expanded(
                          child: Text('Próximos cobros', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                        TextButton(onPressed: () => onNavigate(3), child: const Text('Ver todos')),
                      ],
                    ),
                    if (pending.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text('No hay cobros pendientes.', style: TextStyle(color: _muted)),
                      )
                    else
                      ...pending.take(4).map(
                            (item) => _ListRow(
                              title: '${item.contactName} · ${item.productName} (x${item.quantity})',
                              trailing: fmtEuro(item.totalWithVat),
                              trailingColor: _red,
                            ),
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _SectionHeading(
                      title: 'Rendimiento de ventas',
                      subtitle: 'Ingresos cobrados · IVA incluido',
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 170,
                      child: _SalesChart(
                        monthly: List.generate(6, (index) {
                          final month = DateTime.now().month - (5 - index);
                          return movements
                              .where((item) =>
                                  item.isSale &&
                                  item.isPaid &&
                                  item.date.month == ((month - 1) % 12) + 1)
                              .fold<double>(0, (sum, item) => sum + item.totalWithVat);
                        }),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      );
}

bool _sameMonth(DateTime first, DateTime second) =>
    first.year == second.year && first.month == second.month;

class _SalesChart extends StatelessWidget {
  const _SalesChart({required this.monthly});
  final List<double> monthly;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _ChartPainter(monthly),
        child: const SizedBox.expand(),
      );
}

class _ChartPainter extends CustomPainter {
  _ChartPainter(this.values);
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    const left = 34.0;
    const top = 12.0;
    const bottom = 28.0;
    final graphHeight = size.height - top - bottom;
    final maxValue = values.fold<double>(1, (max, value) => value > max ? value : max);
    final grid = Paint()
      ..color = _outline.withValues(alpha: .72)
      ..strokeWidth = 1;
    final line = Paint()
      ..color = _blue
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 4; i++) {
      final y = top + graphHeight * i / 3;
      canvas.drawLine(Offset(left, y), Offset(size.width, y), grid);
      if (i == 0 || i == 3) {
        _drawText(
          canvas,
          i == 0 ? fmtEuro(maxValue) : '0',
          Offset(0, y - 8),
        );
      }
    }
    if (values.isEmpty) return;
    final path = Path();
    final points = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = left + (size.width - left - 4) * i / (values.length - 1);
      final y = top + graphHeight * (1 - values[i] / maxValue);
      points.add(Offset(x, y));
      _drawText(canvas, _monthLabel(DateTime.now().month - 5 + i), Offset(x - 9, size.height - bottom + 6));
    }
    path.moveTo(points.first.dx, points.first.dy);
    for (var i = 1; i < points.length; i++) {
      final previous = points[i - 1];
      final current = points[i];
      final controlX = (previous.dx + current.dx) / 2;
      path.cubicTo(controlX, previous.dy, controlX, current.dy, current.dx, current.dy);
    }
    final area = Path.from(path)
      ..lineTo(points.last.dx, top + graphHeight)
      ..lineTo(points.first.dx, top + graphHeight)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_blue.withValues(alpha: .19), _blue.withValues(alpha: .005)],
        ).createShader(Rect.fromLTWH(left, top, size.width - left, graphHeight)),
    );
    canvas.drawPath(path, line);
    for (final point in points) {
      canvas.drawCircle(point, 4.5, Paint()..color = _blue);
      canvas.drawCircle(point, 2, Paint()..color = _surface);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) => oldDelegate.values != values;
}

String _monthLabel(int month) {
  const names = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
  return names[(month - 1) % 12 < 0 ? (month - 1) % 12 + 12 : (month - 1) % 12];
}

void _drawText(Canvas canvas, String value, Offset offset) {
  final painter = TextPainter(
    text: TextSpan(text: value, style: const TextStyle(color: _muted, fontSize: 10)),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(canvas, offset);
}

class OperationScreen extends StatefulWidget {
  const OperationScreen({required this.onChanged, super.key});
  final VoidCallback onChanged;

  @override
  State<OperationScreen> createState() => _OperationScreenState();
}

class _OperationScreenState extends State<OperationScreen> {
  List<Product> _products = [];
  List<Contact> _contacts = [];
  final List<SaleLineItem> _cart = [];
  int? _productId;
  int? _contactId;
  int _quantity = 1;
  bool _isSale = true;
  bool _paid = true;
  bool _partnerPrice = false;
  bool _freePrice = false;
  bool _loading = true;
  final TextEditingController _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final result = await Future.wait([
      ErpController.instance.getProducts(),
      ErpController.instance.getContacts(),
    ]);
    if (!mounted) return;
    setState(() {
      _products = result[0] as List<Product>;
      _contacts = result[1] as List<Contact>;
      _productId ??= _products.isEmpty ? null : _products.first.id;
      if (!_availableContacts.any((item) => item.id == _contactId)) {
        _contactId = _defaultContact()?.id;
      }
      _partnerPrice = _selectedContact?.type == 'COLABORADOR';
      _syncPriceField();
      _loading = false;
    });
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  Contact? _defaultContact() {
    for (final contact in _availableContacts) {
      if (_isSale && contact.type == 'CLIENTE') return contact;
      if (!_isSale) return contact;
    }
    return null;
  }

  void _changeMode(bool sale) {
    setState(() {
      _isSale = sale;
      _cart.clear();
      _contactId = _defaultContact()?.id;
      _partnerPrice = false;
      _freePrice = false;
      _syncPriceField();
    });
  }

  Product? get _selectedProduct {
    for (final item in _products) {
      if (item.id == _productId) return item;
    }
    return null;
  }

  Contact? get _selectedContact {
    for (final item in _contacts) {
      if (item.id == _contactId) return item;
    }
    return null;
  }

  double _price(Product product) =>
      !_isSale
          ? product.costWithVat
          : (_partnerPrice ? product.partnerWithVat : product.retailWithVat);

  double get _unitPrice {
    final product = _selectedProduct;
    if (product == null) return 0;
    return _freePrice ? parseEuro(_priceController.text) : _price(product);
  }

  void _syncPriceField({bool force = false}) {
    final product = _selectedProduct;
    if (product != null && (force || !_freePrice)) {
      _priceController.text = fmtEuro(_price(product)).replaceAll(' €', '');
    }
  }

  List<Contact> get _availableContacts => _contacts
      .where((contact) => _isSale ? contact.type != 'PROVEEDOR' : contact.type == 'PROVEEDOR')
      .toList();

  double get _total => _cart.fold<double>(0, (sum, item) => sum + item.subtotalWithVat);

  Future<void> _addToCart() async {
    final product = _selectedProduct;
    if (product == null) return;
    if (_isSale && product.stock < _quantity) {
      _message('Stock insuficiente para ${product.name}.');
      return;
    }
    final unitPrice = _unitPrice;
    if (!unitPrice.isFinite ||
        unitPrice < 0 ||
        (_freePrice && !isValidEuroInput(_priceController.text))) {
      _message('Introduce un precio unitario válido.');
      return;
    }
    setState(() {
      final index = _cart.indexWhere(
        (item) => item.product.id == product.id && item.unitPriceWithVat == unitPrice,
      );
      if (index >= 0) {
        _cart[index] = _cart[index].copyWith(quantity: _cart[index].quantity + _quantity);
      } else {
        _cart.add(SaleLineItem(
          product: product,
          quantity: _quantity,
          unitPriceWithVat: unitPrice,
        ));
      }
    });
  }

  Future<void> _confirm() async {
    try {
      await ErpController.instance.recordOperation(
        items: _cart,
        isSale: _isSale,
        contactName: _selectedContact?.name ?? '',
        paid: _paid,
      );
      if (!mounted) return;
      setState(_cart.clear);
      await _load();
      if (!mounted) return;
      widget.onChanged();
      _message(_isSale ? 'Venta registrada.' : 'Compra registrada.');
    } catch (error) {
      _message(error.toString().replaceFirst('Bad state: ', ''));
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        _PageHeader(
          title: 'Operaciones',
          subtitle: 'Ventas y compras · IVA 21%',
          action: _Tag(text: _isSale ? 'VENTA' : 'COMPRA', color: _isSale ? _teal : _blue),
        ),
        const SizedBox(height: 20),
        OperationModeSelector(
          isSale: _isSale,
          onSaleSelected: () => _changeMode(true),
          onPurchaseSelected: () => _changeMode(false),
        ),
        const SizedBox(height: 18),
        _Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(_isSale ? 'Cliente o colaborador' : 'Proveedor', style: const TextStyle(fontWeight: FontWeight.w700))),
                  if (_isSale)
                    TextButton.icon(
                      onPressed: _addContact,
                      icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                      label: const Text('Añadir'),
                    ),
                ],
              ),
              DropdownButtonFormField<int>(
                key: ValueKey(_isSale),
                initialValue: _contactId,
                decoration: InputDecoration(
                  labelText: _isSale ? 'Seleccionar cliente / colaborador' : 'Seleccionar proveedor',
                ),
                items: _availableContacts
                    .map((item) => DropdownMenuItem(
                          value: item.id,
                          child: Text('${item.name} · ${item.type.toLowerCase()}'),
                        ))
                    .toList(),
                onChanged: (value) => setState(() {
                  _contactId = value;
                  final contact = _availableContacts.where((item) => item.id == value);
                  if (_isSale && contact.isNotEmpty) {
                    _partnerPrice = contact.first.type == 'COLABORADOR';
                    _syncPriceField();
                  }
                }),
              ),
              const SizedBox(height: 18),
              const Text('Producto', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              DropdownButtonFormField<int>(
                initialValue: _productId,
                decoration: const InputDecoration(labelText: 'Seleccionar artículo'),
                items: _products
                    .map((item) => DropdownMenuItem(
                          value: item.id,
                          child: Text('${item.name} · Stock ${item.stock} · ${fmtEuro(_price(item))}'),
                        ))
                    .toList(),
                onChanged: (value) => setState(() {
                  _productId = value;
                  _syncPriceField(force: true);
                }),
              ),
              if (_selectedProduct case final product?) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Tag(text: 'Stock: ${product.stock}', color: product.isLowStock ? _red : _teal),
                    _Tag(text: 'PVP: ${fmtEuro(product.retailWithVat)}', color: _blue),
                    _Tag(text: 'Colab.: ${fmtEuro(product.partnerWithVat)}', color: _teal),
                    _Tag(text: 'Coste: ${fmtEuro(product.costWithVat)}', color: _amber),
                  ],
                ),
                if (_isSale)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tarifa colaborador'),
                    value: _partnerPrice,
                    onChanged: (value) => setState(() {
                      _partnerPrice = value;
                      _syncPriceField();
                    }),
                  ),
                if (_isSale) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Precio libre'),
                    subtitle: const Text('Define un precio unitario para esta venta'),
                    value: _freePrice,
                    onChanged: (value) => setState(() {
                      _freePrice = value;
                      _syncPriceField();
                    }),
                  ),
                  if (_freePrice)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TextField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Precio unitario (IVA incluido)',
                          hintText: '0,00',
                          prefixIcon: Icon(Icons.euro_rounded),
                        ),
                      ),
                    ),
                ],
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Cantidad'),
                  const Spacer(),
                  IconButton(
                    onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_quantity', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  IconButton(
                    onPressed: () => setState(() => _quantity++),
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.tonal(onPressed: _addToCart, child: const Text('Añadir')),
                ],
              ),
              if (_isSale)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Cobrado al contado'),
                  value: _paid,
                  onChanged: (value) => setState(() => _paid = value),
                ),
              const SizedBox(height: 8),
              if (_cart.isNotEmpty) ...[
                const Divider(color: _outline),
                Row(
                  children: [
                    Expanded(child: Text('Carrito (${_cart.length} líneas)', style: const TextStyle(fontWeight: FontWeight.bold))),
                    TextButton(onPressed: () => setState(_cart.clear), child: const Text('Vaciar')),
                  ],
                ),
                ..._cart.asMap().entries.map((entry) {
                  final item = entry.value;
                  return _ListRow(
                    title: '${item.product.name} × ${item.quantity}',
                    trailing: fmtEuro(item.subtotalWithVat),
                    leading: IconButton(
                      tooltip: 'Quitar',
                      onPressed: () => setState(() => _cart.removeAt(entry.key)),
                      icon: const Icon(Icons.close_rounded, color: _red),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _surfaceAlt,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _teal.withValues(alpha: .5)),
                ),
                child: Column(
                  children: [
                    _TotalRow(label: 'Base imponible (sin IVA)', amount: sinIva(_total)),
                    const SizedBox(height: 8),
                    _TotalRow(label: 'IVA incluido (21%)', amount: ivaDeTotal(_total)),
                    const Divider(color: _outline, height: 24),
                    _TotalRow(label: 'TOTAL ${_isSale ? 'VENTA' : 'COMPRA'}', amount: _total, emphasized: true),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: _cart.isEmpty ? null : _confirm,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text('Confirmar ${_isSale ? 'venta' : 'compra'}'),
                  style: FilledButton.styleFrom(
                    backgroundColor: _teal,
                    foregroundColor: Colors.black,
                    textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _addContact() async {
    final nameController = TextEditingController();
    var type = 'CLIENTE';
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Nuevo contacto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nombre')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: type,
                items: const [
                  DropdownMenuItem(value: 'CLIENTE', child: Text('Cliente final')),
                  DropdownMenuItem(value: 'COLABORADOR', child: Text('Colaborador')),
                  DropdownMenuItem(value: 'PROVEEDOR', child: Text('Proveedor')),
                ],
                onChanged: (value) => setDialogState(() => type = value ?? type),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () => Navigator.pop(context, (nameController.text, type)),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    if (result != null && result.$1.trim().isNotEmpty) {
      await ErpController.instance.saveContact(result.$1, result.$2);
      await _load();
    }
  }
}

class StockScreen extends StatefulWidget {
  const StockScreen({required this.onChanged, super.key});
  final VoidCallback onChanged;

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  bool _lowOnly = false;
  String _search = '';
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      widget.onChanged();
    } catch (error) {
      if (mounted) _showMessage(error.toString().replaceFirst('Bad state: ', ''));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Product>>(
        future: ErpController.instance.getProducts(),
        builder: (context, snapshot) {
          final all = snapshot.data ?? [];
          final products = all.where((item) {
            final matchesLow = !_lowOnly || item.isLowStock;
            final query = _search.toLowerCase();
            return matchesLow &&
                (item.name.toLowerCase().contains(query) ||
                    item.supplier.toLowerCase().contains(query));
          }).toList();
          final lowCount = all.where((item) => item.isLowStock).length;
          final stockValue = all.fold<double>(0, (sum, item) => sum + item.stock * item.retailWithVat);
          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 28),
                children: [
                  _PageHeader(
                    title: 'Catálogo',
                    subtitle: 'Inventario y precios · IVA incluido',
                    action: FilledButton.icon(
                      onPressed: () => _editProduct(),
                      icon: const Icon(Icons.add_rounded, size: 19),
                      label: const Text('Nuevo'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _Panel(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Stat(label: 'Artículos', value: '${all.length}', icon: Icons.inventory_2_outlined),
                        _Stat(label: 'Stock bajo', value: '$lowCount', color: _amber, icon: Icons.warning_amber_rounded),
                        _Stat(label: 'Valor PVP', value: fmtEuro(stockValue), color: _blue, icon: Icons.euro_rounded),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    children: [
                      FilterChip(
                        selected: !_lowOnly,
                        label: Text('Todos (${all.length})'),
                        onSelected: (_) => setState(() => _lowOnly = false),
                      ),
                      FilterChip(
                        selected: _lowOnly,
                        label: Text('Stock bajo ($lowCount)'),
                        onSelected: (_) => setState(() => _lowOnly = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Buscar producto o proveedor…',
                    ),
                    onChanged: (value) => setState(() => _search = value),
                  ),
                  const SizedBox(height: 14),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Center(child: CircularProgressIndicator())
                  else if (products.isEmpty)
                    const _EmptyState(text: 'No se encontraron productos.')
                  else
                    ...products.map((product) => _ProductCard(
                          product: product,
                          onEdit: () => _editProduct(product),
                          onReplenish: () => _run(() => ErpController.instance.replenishToMinimum(product)),
                          onDelete: () => _confirmDelete(product),
                        )),
                ],
              ),
              if (_busy)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Color(0x55000000),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          );
        },
      );

  Future<void> _editProduct([Product? product]) async {
    final result = await showDialog<Product>(
      context: context,
      builder: (context) => _ProductDialog(product: product),
    );
    if (result != null) {
      await _run(() async {
        await ErpController.instance.saveProduct(result);
      });
    }
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Quieres eliminar ${product.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Eliminar')),
        ],
      ),
    );
    if (confirmed == true) {
      await _run(() => ErpController.instance.deleteProduct(product));
    }
  }
}

class _ProductDialog extends StatefulWidget {
  const _ProductDialog({this.product});
  final Product? product;

  @override
  State<_ProductDialog> createState() => _ProductDialogState();
}

class _ProductDialogState extends State<_ProductDialog> {
  late final List<TextEditingController> _fields;

  @override
  void initState() {
    super.initState();
    final item = widget.product;
    _fields = [
      TextEditingController(text: item?.name ?? ''),
      TextEditingController(text: item?.supplier ?? ''),
      TextEditingController(text: '${item?.stock ?? 0}'),
      TextEditingController(text: '${item?.minimumStock ?? 0}'),
      TextEditingController(text: '${item?.costWithVat ?? 0}'),
      TextEditingController(text: '${item?.retailWithVat ?? 0}'),
      TextEditingController(text: '${item?.partnerWithVat ?? 0}'),
    ];
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
        title: Text(widget.product == null ? 'Nuevo producto' : 'Editar producto'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(0, 'Nombre'),
              _field(1, 'Proveedor'),
              _field(2, 'Stock', numeric: true),
              _field(3, 'Stock mínimo', numeric: true),
              _field(4, 'Coste con IVA', numeric: true),
              _field(5, 'PVP con IVA', numeric: true),
              _field(6, 'Colaborador con IVA', numeric: true),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () {
              if (_fields[0].text.trim().isEmpty) return;
              int integer(int index) => int.tryParse(_fields[index].text) ?? 0;
              double decimal(int index) => parseEuro(_fields[index].text);
              Navigator.pop(
                context,
                Product(
                  id: widget.product?.id ?? 0,
                  name: _fields[0].text.trim(),
                  supplier: _fields[1].text.trim(),
                  stock: integer(2),
                  minimumStock: integer(3),
                  costWithVat: decimal(4),
                  retailWithVat: decimal(5),
                  partnerWithVat: decimal(6),
                ),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      );

  Widget _field(int index, String label, {bool numeric = false}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: _fields[index],
          keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : null,
          decoration: InputDecoration(labelText: label),
        ),
      );
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({
    required this.pendingOnly,
    required this.onChanged,
    super.key,
  });

  final bool pendingOnly;
  final VoidCallback onChanged;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _type = 'TODOS';
  String _search = '';
  bool _busy = false;

  @override
  Widget build(BuildContext context) => FutureBuilder<List<TransactionModel>>(
        future: ErpController.instance.getTransactions(
          type: _type == 'TODOS' ? null : _type,
          pendingOnly: widget.pendingOnly,
          search: _search,
        ),
        builder: (context, snapshot) {
          final movements = snapshot.data ?? [];
          final total = movements.fold<double>(0, (sum, item) => sum + item.totalWithVat);
          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
                children: [
                  _PageHeader(
                    title: widget.pendingOnly ? 'Cobros' : 'Movimientos',
                    subtitle: widget.pendingOnly
                        ? 'Ventas pendientes de cobro'
                        : 'Trazabilidad · IVA 21% incluido',
                  ),
                  const SizedBox(height: 16),
                  _Panel(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _Stat(label: 'Movimientos', value: '${movements.length}'),
                        _Stat(label: 'Total filtro (IVA inc.)', value: fmtEuro(total), color: _blue),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    children: ['TODOS', 'VENTA', 'COMPRA'].map((type) {
                      final selected = _type == type;
                      return ChoiceChip(
                        label: Text(type),
                        selected: selected,
                        onSelected: (_) => setState(() => _type = type),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Buscar producto, contacto o estado…',
                    ),
                    onChanged: (value) => setState(() => _search = value),
                  ),
                  const SizedBox(height: 14),
                  if (snapshot.connectionState == ConnectionState.waiting)
                    const Center(child: CircularProgressIndicator())
                  else if (movements.isEmpty)
                    const _EmptyState(text: 'Todavía no hay movimientos para mostrar.')
                  else
                    ...movements.map((item) => _MovementCard(
                          movement: item,
                          onCollect: item.isSale && !item.isPaid
                              ? () => _run(() => ErpController.instance.collectPayment(item.id))
                              : null,
                          onDelete: () => _confirmDelete(item),
                        )),
                ],
              ),
              if (_busy)
                const Positioned.fill(
                  child: ColoredBox(
                    color: Color(0x55000000),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          );
        },
      );

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      widget.onChanged();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString().replaceFirst('Bad state: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDelete(TransactionModel item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Anular movimiento'),
        content: Text('¿Anular ${item.type.toLowerCase()} de ${item.productName} y corregir el stock?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Anular'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _run(() => ErpController.instance.deleteTransaction(item));
    }
  }
}

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Contact>>(
        future: ErpController.instance.getContacts(),
        builder: (context, snapshot) {
          final contacts = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
            children: [
              _PageHeader(
                title: 'Contactos',
                subtitle: 'Clientes, colaboradores y proveedores',
                action: IconButton.filled(
                  tooltip: 'Añadir contacto',
                  onPressed: _add,
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                ),
              ),
              const SizedBox(height: 16),
              _Panel(child: Text('${contacts.length} contactos guardados localmente')),
              const SizedBox(height: 12),
              if (snapshot.connectionState == ConnectionState.waiting)
                const Center(child: CircularProgressIndicator())
              else if (contacts.isEmpty)
                const _EmptyState(text: 'Añade tu primer contacto.')
              else
                ...contacts.map(
                  (contact) => _Panel(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: _blue.withValues(alpha: .18),
                          child: Text(contact.name.isEmpty ? '?' : contact.name[0].toUpperCase()),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(contact.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                              const SizedBox(height: 3),
                              Text(contact.type, style: const TextStyle(color: _muted, fontSize: 12)),
                            ],
                          ),
                        ),
                        _Tag(
                          text: contact.type == 'COLABORADOR' ? 'Colaborador' : contact.type.toLowerCase(),
                          color: contact.type == 'COLABORADOR' ? _teal : _blue,
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      );

  Future<void> _add() async {
    final nameController = TextEditingController();
    var type = 'CLIENTE';
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Añadir contacto'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nombre')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: type,
                items: const [
                  DropdownMenuItem(value: 'CLIENTE', child: Text('Cliente final')),
                  DropdownMenuItem(value: 'COLABORADOR', child: Text('Colaborador')),
                  DropdownMenuItem(value: 'PROVEEDOR', child: Text('Proveedor')),
                ],
                onChanged: (value) => setDialogState(() => type = value ?? type),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
            FilledButton(
              onPressed: () => Navigator.pop(context, (nameController.text, type)),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    if (result != null && result.$1.trim().isNotEmpty) {
      await ErpController.instance.saveContact(result.$1, result.$2);
      if (mounted) setState(() {});
    }
  }
}

class _DashboardHero extends StatelessWidget {
  const _DashboardHero({required this.amount});

  final String amount;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF203545), Color(0xFF17232F), Color(0xFF17232F)],
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFF344957)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: _teal.withValues(alpha: .13),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(Icons.account_balance_wallet_outlined, color: _teal, size: 18),
                ),
                const SizedBox(width: 10),
                const Text(
                  'INGRESOS DEL MES',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const Spacer(),
                const _Tag(text: 'EUR', color: _teal),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              amount,
              style: const TextStyle(
                color: _heading,
                fontSize: 34,
                height: 1.1,
                fontWeight: FontWeight.w700,
                letterSpacing: -.8,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.check_circle_outline_rounded, color: _teal, size: 16),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Ventas cobradas · ${_monthLabel(DateTime.now().month)}',
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ),
                const _Tag(text: 'IVA incluido', color: _teal),
              ],
            ),
          ],
        ),
      );
}

class _PageHeader extends StatelessWidget {
  const _PageHeader({
    required this.title,
    required this.subtitle,
    this.action,
  });

  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          if (action != null) ...[
            const SizedBox(width: 10),
            action!,
          ],
        ],
      );
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.detail,
    required this.icon,
    required this.color,
    this.onTap,
  });

  final String title;
  final String value;
  final String detail;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => _Panel(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(color: _muted, fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .11),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
              ],
            ),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700, letterSpacing: -.35),
            ),
            Text(detail, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _outline),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
    return Padding(
      padding: margin ?? EdgeInsets.zero,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(18),
              child: content,
            ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  const _AlertCard({required this.title, required this.onTap});
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFF241B20),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(color: _red.withValues(alpha: .28)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                const Icon(Icons.error_outline, color: _red),
                const SizedBox(width: 10),
                Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600))),
                const Icon(Icons.chevron_right, color: _blue),
              ],
            ),
          ),
        ),
      );
}

class _ListRow extends StatelessWidget {
  const _ListRow({
    required this.title,
    required this.trailing,
    this.trailingColor,
    this.leading,
  });
  final String title;
  final String trailing;
  final Color? trailingColor;
  final Widget? leading;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: _surfaceAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _outline.withValues(alpha: .7)),
          ),
          child: Row(
            children: [
              if (leading != null) leading!,
              Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis)),
              Text(trailing, style: TextStyle(color: trailingColor ?? Colors.white, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
      );
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: color.withValues(alpha: .22)),
        ),
        child: Text(
          text,
          style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
        ),
      );
}

class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.amount, this.emphasized = false});
  final String label;
  final double amount;
  final bool emphasized;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: emphasized ? Colors.white : _muted,
                fontWeight: emphasized ? FontWeight.bold : FontWeight.normal,
                fontSize: emphasized ? 16 : 13,
              ),
            ),
          ),
          Text(
            fmtEuro(amount),
            style: TextStyle(
              color: emphasized ? _teal : Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: emphasized ? 19 : 14,
            ),
          ),
        ],
      );
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({
    required this.product,
    required this.onEdit,
    required this.onReplenish,
    required this.onDelete,
  });
  final Product product;
  final VoidCallback onEdit;
  final VoidCallback onReplenish;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => _Panel(
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Text('Proveedor: ${product.supplier.isEmpty ? '—' : product.supplier}', style: const TextStyle(color: _muted, fontSize: 12)),
                    ],
                  ),
                ),
                _Tag(text: 'Stock ${product.stock} · mín ${product.minimumStock}', color: product.isLowStock ? _amber : _teal),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: [
                _Tag(text: 'PVP ${fmtEuro(product.retailWithVat)}', color: _blue),
                _Tag(text: 'Colab. ${fmtEuro(product.partnerWithVat)}', color: _teal),
                _Tag(text: 'Coste ${fmtEuro(product.costWithVat)}', color: _muted),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (product.isLowStock)
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: _amber,
                        foregroundColor: const Color(0xFF211A0E),
                        minimumSize: const Size(0, 42),
                      ),
                      onPressed: onReplenish,
                      icon: const Icon(Icons.add_box_outlined, size: 18),
                      label: Text('Reponer (+${product.minimumStock - product.stock})'),
                    ),
                  )
                else
                  const Spacer(),
                IconButton(onPressed: onEdit, tooltip: 'Editar', icon: const Icon(Icons.edit_outlined, color: _blue)),
                IconButton(onPressed: onDelete, tooltip: 'Eliminar', icon: const Icon(Icons.delete_outline, color: _red)),
              ],
            ),
          ],
        ),
      );
}

class _MovementCard extends StatelessWidget {
  const _MovementCard({
    required this.movement,
    required this.onCollect,
    required this.onDelete,
  });
  final TransactionModel movement;
  final VoidCallback? onCollect;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => _Panel(
        margin: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _Tag(text: movement.type, color: movement.isSale ? _teal : _blue),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    '${movement.productName} · x${movement.quantity}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  fmtEuro(movement.totalWithVat),
                  style: const TextStyle(color: _heading, fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${movement.contactName.isEmpty ? 'Sin contacto' : movement.contactName} · ${_formatDate(movement.date)} · Unit.: ${fmtEuro(movement.totalWithVat / (movement.quantity == 0 ? 1 : movement.quantity))}${movement.saleReference.isEmpty ? '' : ' · Ticket ${movement.saleReference}'}',
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _Tag(text: movement.isPaid ? 'Cobrado' : 'Pendiente', color: movement.isPaid ? _teal : _amber),
                const Spacer(),
                if (onCollect != null)
                  TextButton.icon(
                    onPressed: onCollect,
                    icon: const Icon(Icons.check_circle_outline, color: _teal),
                    label: const Text('Cobrar', style: TextStyle(color: _teal)),
                  ),
                IconButton(
                  onPressed: onDelete,
                  tooltip: 'Anular movimiento',
                  icon: const Icon(Icons.undo_rounded, color: _red),
                ),
              ],
            ),
          ],
        ),
      );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.color, this.icon});
  final String label;
  final String value;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: color ?? _muted, size: 14),
                  const SizedBox(width: 5),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _muted, fontSize: 10, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: color ?? _heading, fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => _Panel(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(text, style: const TextStyle(color: _muted)),
          ),
        ),
      );
}

String _formatDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
