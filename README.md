# ERP Juan

Aplicación Android de gestión empresarial offline, creada con Flutter y Dart a partir del documento funcional y las referencias visuales del proyecto. La base de datos SQLite `erp_juan.db` se guarda en el dispositivo; no requiere conexión para consultar el catálogo, registrar operaciones o revisar cobros.

## Funciones

- Inicio con resumen de cobros, ingresos y valor del inventario.
- Acceso desde la marca de Inicio a una ficha destacada con la identidad y los datos operativos configurados de ERP Juan.
- Botón flotante de operación rápida para registrar ventas o compras con contactos existentes, sin crear contactos durante el flujo.
- Ventas con carrito de varios productos, tarifa PVP o colaborador e IVA del 21%.
- Precio unitario libre para ventas normales y rápidas.
- Compras y reposición rápida hasta el stock mínimo.
- Validación atómica de existencias: una venta sin stock suficiente no modifica la base de datos.
- Catálogo, contactos, cobros pendientes e historial con anulación y ajuste de stock.
- Interfaz oscura refinada, adaptable a pantallas de teléfono, con controles de compra y venta claramente interactivos.

## Obtener un APK desde el móvil

El workflow **Build Android APK** analiza, prueba y compila el proyecto en GitHub Actions. Desde GitHub en el teléfono, abre **Actions**, ejecuta el workflow manualmente y descarga el artefacto `erp-juan-android` al finalizar. El archivo es `app-release.apk`.

## Desarrollo local

Con Flutter instalado, ejecuta:

```sh
flutter create --platforms=android --org com.erpjuan .
flutter pub get
flutter analyze --no-fatal-infos
flutter test
flutter build apk --release
```

El esquema se crea al iniciar la aplicación y se actualiza con migraciones no destructivas. El primer inicio agrega productos y contactos de ejemplo; a partir de ahí, los datos pertenecen a la instalación local.
