import 'package:flutter/material.dart';

import '../controllers/erp_controller.dart';
import '../models/contact.dart';
import '../models/product.dart';
import '../models/sale_line_item.dart';
import '../utils/money.dart';
import 'operation_mode_selector.dart';

class QuickOperationSheet extends StatefulWidget {
  const QuickOperationSheet({super.key});

  @override
  State<QuickOperationSheet> createState() => _QuickOperationSheetState();
}

class _QuickOperationSheetState extends State<QuickOperationSheet> {
  List<Product> _products = [];
  List<Contact> _contacts = [];
  int? _productId;
  int? _contactId;
  int _quantity = 1;
  bool _isSale = true;
  bool _paid = true;
  bool _freePrice = false;
  bool _partnerPrice = false;
  bool _loading = true;
  bool _saving = false;
  String? _error;
  final TextEditingController _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final result = await Future.wait([
        ErpController.instance.getProducts(),
        ErpController.instance.getContacts(),
      ]);
      if (!mounted) return;
      setState(() {
        _products = result[0] as List<Product>;
        _contacts = result[1] as List<Contact>;
        _productId = _defaultProduct()?.id;
        _contactId = _defaultContact()?.id;
        _partnerPrice = _selectedContact?.type == 'COLABORADOR';
        _syncPriceField();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Bad state: ', '');
        _loading = false;
      });
    }
  }

  List<Contact> get _availableContacts => _contacts
      .where((contact) => _isSale ? contact.type != 'PROVEEDOR' : contact.type == 'PROVEEDOR')
      .toList();

  Product? get _selectedProduct {
    for (final product in _products) {
      if (product.id == _productId) return product;
    }
    return null;
  }

  Contact? get _selectedContact {
    for (final contact in _availableContacts) {
      if (contact.id == _contactId) return contact;
    }
    return null;
  }

  Contact? _defaultContact() {
    for (final contact in _availableContacts) {
      if (_isSale && contact.type == 'CLIENTE') return contact;
      if (!_isSale) return contact;
    }
    return _availableContacts.isEmpty ? null : _availableContacts.first;
  }

  Product? _defaultProduct() {
    for (final product in _products) {
      if (product.stock > 0) return product;
    }
    return _products.isEmpty ? null : _products.first;
  }

  double _suggestedPrice(Product product) {
    if (!_isSale) return product.costWithVat;
    return _partnerPrice ? product.partnerWithVat : product.retailWithVat;
  }

  double get _unitPrice {
    final product = _selectedProduct;
    if (product == null) return 0;
    return _freePrice ? parseEuro(_priceController.text) : _suggestedPrice(product);
  }

  double get _total => _unitPrice * _quantity;

  void _syncPriceField({bool force = false}) {
    final product = _selectedProduct;
    if (product != null && (force || !_freePrice)) {
      _priceController.text =
          fmtEuro(_suggestedPrice(product)).replaceAll(' €', '');
    }
  }

  void _changeMode(bool sale) {
    setState(() {
      _isSale = sale;
      _freePrice = false;
      _contactId = _defaultContact()?.id;
      _partnerPrice = _selectedContact?.type == 'COLABORADOR';
      _syncPriceField();
      _error = null;
    });
  }

  Future<void> _register() async {
    final product = _selectedProduct;
    final contact = _selectedContact;
    if (product == null || contact == null) {
      setState(() => _error = 'Selecciona un producto y un contacto existente.');
      return;
    }
    final unitPrice = _unitPrice;
    if (!unitPrice.isFinite ||
        unitPrice < 0 ||
        (_freePrice && !isValidEuroInput(_priceController.text))) {
      setState(() => _error = 'Introduce un precio unitario válido.');
      return;
    }
    if (_isSale && product.stock < _quantity) {
      setState(() => _error = 'Stock insuficiente para ${product.name}.');
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ErpController.instance.recordOperation(
        items: [
          SaleLineItem(
            product: product,
            quantity: _quantity,
            unitPriceWithVat: unitPrice,
          ),
        ],
        isSale: _isSale,
        contactName: contact.name,
        paid: _isSale && _paid,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (mounted) {
        setState(() => _error = error.toString().replaceFirst('Bad state: ', ''));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 180),
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .92),
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        child: _loading
            ? const SizedBox(
                height: 250,
                child: Center(child: CircularProgressIndicator()),
              )
            : _error != null && _products.isEmpty
                ? _LoadError(message: _error!, onRetry: _load)
                : _buildForm(context),
      ),
    );
  }

  Widget _buildForm(BuildContext context) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Operación rápida',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Elige contacto y producto; confirma y listo.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Cerrar',
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          OperationModeSelector(
            isSale: _isSale,
            onSaleSelected: () => _changeMode(true),
            onPurchaseSelected: () => _changeMode(false),
          ),
          const SizedBox(height: 18),
          DropdownButtonFormField<int>(
            key: ValueKey(_isSale),
            initialValue: _contactId,
            decoration: InputDecoration(
              labelText: _isSale ? 'Cliente o colaborador' : 'Proveedor',
              prefixIcon: const Icon(Icons.person_outline_rounded),
            ),
            items: _availableContacts
                .map(
                  (contact) => DropdownMenuItem(
                    value: contact.id,
                    child: Text(contact.name),
                  ),
                )
                .toList(),
            onChanged: _availableContacts.isEmpty
                ? null
                : (id) {
                    setState(() {
                      _contactId = id;
                      _partnerPrice = _selectedContact?.type == 'COLABORADOR';
                      _syncPriceField();
                    });
                  },
          ),
          if (_availableContacts.isEmpty) ...[
            const SizedBox(height: 7),
            const Text(
              'No hay contactos registrados para este tipo de operación. Añádelos desde Clientes.',
              style: TextStyle(color: Color(0xFF9AA8B8), fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _productId,
            decoration: const InputDecoration(
              labelText: 'Producto',
              prefixIcon: Icon(Icons.inventory_2_outlined),
            ),
            items: _products
                .map(
                  (product) => DropdownMenuItem(
                    value: product.id,
                    child: Text(
                      '${product.name} · Stock ${product.stock}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
            onChanged: _products.isEmpty
                ? null
                : (id) => setState(() {
                    _productId = id;
                    _syncPriceField(force: true);
                  }),
          ),
          if (_products.isEmpty) ...[
            const SizedBox(height: 7),
            const Text(
              'No hay productos disponibles en el catálogo.',
              style: TextStyle(color: Color(0xFF9AA8B8), fontSize: 12),
            ),
          ],
          if (_selectedProduct case final product?) ...[
            const SizedBox(height: 9),
            Row(
              children: [
                Icon(
                  product.stock > product.minimumStock
                      ? Icons.check_circle_outline_rounded
                      : Icons.warning_amber_rounded,
                  size: 16,
                  color: product.stock > product.minimumStock
                      ? Theme.of(context).colorScheme.secondary
                      : const Color(0xFFE7B665),
                ),
                const SizedBox(width: 6),
                Text(
                  '${product.stock} unidades disponibles',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const Spacer(),
                Text(
                  'Coste ${fmtEuro(product.costWithVat)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text('Cantidad', style: Theme.of(context).textTheme.titleMedium),
              ),
              IconButton(
                tooltip: 'Reducir cantidad',
                onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              SizedBox(
                width: 34,
                child: Text(
                  '$_quantity',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Aumentar cantidad',
                onPressed: () => setState(() => _quantity++),
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
          if (_isSale) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Precio libre'),
              subtitle: const Text('Usar un precio unitario personalizado'),
              value: _freePrice,
              onChanged: (value) => setState(() {
                _freePrice = value;
                _syncPriceField();
              }),
            ),
            if (_freePrice)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Precio unitario · IVA incluido',
                    hintText: '0,00',
                    prefixIcon: Icon(Icons.euro_rounded),
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Cobrado al contado'),
              value: _paid,
              onChanged: (value) => setState(() => _paid = value),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 6),
            _InlineError(message: _error!),
          ],
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Total ${_isSale ? 'venta' : 'compra'} · IVA incluido',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                Text(
                  fmtEuro(_total),
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 52,
            child: FilledButton.icon(
              onPressed: _saving || _selectedContact == null || _selectedProduct == null
                  ? null
                  : _register,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.check_rounded),
              label: Text('Registrar ${_isSale ? 'venta' : 'compra'}'),
            ),
          ),
        ],
      );
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          message,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 250,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      );
}
