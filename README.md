# Sistema de Gestión de Ventas – Cafetería SENA
- Aprendiz: Ruth Nelly Guaca Losada.
- Ficha: 3410385.
- Unidad productiva: Cafetería.
## 1. Descripción del proyecto

Aplicación móvil desarrollada con Flutter para apoyar la gestión de productos, inventario y ventas de una cafetería. Utiliza una base de datos local SQLite para almacenar la información y permitir su consulta desde la aplicación.

El proyecto se desarrolla como parte de la actividad EA2, aplicando conceptos de desarrollo móvil, persistencia de datos y organización del código.

## 2. Objetivo

Desarrollar una aplicación que permita administrar los productos de la cafetería, registrar las ventas realizadas y controlar automáticamente las existencias del inventario.

## 3. Funcionalidades

### Inicio
- Visualización del resumen general.
- Consulta de productos activos.
- Identificación de productos con stock bajo o agotados.
- Consulta del total vendido durante el día.

### Gestión de productos
- Registrar productos.
- Consultar productos registrados.
- Buscar productos.
- Filtrar por categoría.
- Editar información.
- Desactivar productos.
- Controlar las existencias.

### Registro de ventas
- Seleccionar productos disponibles.
- Consultar precio y stock.
- Ingresar cantidades.
- Seleccionar el medio de pago.
- Calcular automáticamente el total.
- Guardar las ventas.
- Descontar automáticamente las unidades vendidas del inventario.
- Validar que la cantidad solicitada no supere las existencias.

### Historial de ventas
- Consultar las ventas realizadas.
- Visualizar el nombre del producto.
- Consultar cantidades, precios y totales.
- Consultar el medio de pago.
- Consultar la fecha y hora de cada venta.
- Visualizar el total vendido durante el día.

## 4. Tecnologías utilizadas

- **Flutter:** desarrollo de la interfaz de la aplicación.
- **Dart:** lenguaje de programación.
- **SQLite:** almacenamiento local de la información.
- **sqflite:** conexión y operaciones con la base de datos.
- **Provider:** administración del estado de la aplicación.
- **intl:** formato de fechas, horas y valores monetarios.

## 5. Requisitos

Para ejecutar el proyecto se necesita:

- Flutter SDK.
- Dart SDK.
- Android Studio.
- Android SDK.
- Un emulador Android o dispositivo físico.
- Visual Studio Code o un editor compatible con Flutter.

## 6. Instalación y ejecución

Clonar el repositorio:

```bash
git clone https://github.com/ruthguaca1-create/ea2_ventas_cafeteria.git
```

Ingresar a la carpeta:

```bash
cd ea2_ventas_cafeteria
```

Instalar las dependencias:

```bash
flutter pub get
```

Verificar el proyecto:

```bash
flutter analyze
```

Ejecutar las pruebas:

```bash
flutter test
```

Iniciar la aplicación:

```bash
flutter run
```

## 7. Estructura del proyecto

```text
lib/
├── database/
│   └── database_helper.dart
├── models/
│   ├── producto.dart
│   └── venta.dart
├── providers/
│   ├── producto_provider.dart
│   └── venta_provider.dart
├── screens/
│   ├── inicio_page.dart
│   ├── productos_page.dart
│   ├── producto_form_page.dart
│   ├── registrar_venta_page.dart
│   └── historial_ventas_page.dart
├── utils/
├── widgets/
│   ├── etiqueta_stock.dart
│   └── tarjeta_resumen.dart
└── main.dart

docs/
├── bocetos/
└── capturas/
```

## 8. Base de datos

La aplicación utiliza SQLite mediante el paquete `sqflite`.

La base de datos local se denomina `ventas.db` y contiene las tablas principales:

- **productos:** almacena la información de los productos, precios, categorías, existencias, unidades de medida y estado.
- **ventas:** almacena los registros de ventas, producto asociado, cantidad, precio unitario, total, medio de pago y fecha.

El registro de una venta y la actualización del inventario se realizan dentro de una transacción para mantener la consistencia de los datos.

## 9. Pruebas

Se realizaron verificaciones mediante los siguientes comandos:

```bash
flutter analyze
flutter test
```

Resultados obtenidos durante la verificación del proyecto:

- Análisis estático: sin errores.
- Pruebas automatizadas: todas las pruebas existentes aprobadas.
- Prueba funcional de registro de ventas: exitosa.
- Cálculo automático del total: correcto.
- Descuento de existencias: correcto.
- Consulta del historial: correcta.

Los casos de prueba CP01–CP11 se documentan en las evidencias correspondientes del proyecto.

## 10. Evidencias

Las capturas de pantalla de las pruebas y del funcionamiento de la aplicación se almacenan en:

```text
docs/capturas/
```

Los diseños iniciales de las pantallas se encuentran en:

```text
docs/bocetos/
```

## 11. Autoría

Proyecto académico EA2 – Desarrollo de aplicación móvil con Flutter y SQLite.

**Repositorio:**  
https://github.com/ruthguaca1-create/ea2_ventas_cafeteria

## 12. Requerimientos funcionales

| Código | Requerimiento | Estado |
|---|---|---|
| RF01 | Mostrar el resumen de productos activos, stock bajo o agotado y total vendido hoy. | Cumplido |
| RF02 | Listar productos ordenados por nombre, con categoría, precio y existencias. | Cumplido |
| RF03 | Buscar productos por nombre. | Cumplido |
| RF04 | Filtrar productos por categoría. | Cumplido |
| RF05 | Registrar productos mediante formulario con validaciones. | Cumplido |
| RF06 | Editar productos utilizando el formulario. | Cumplido |
| RF07 | Eliminar productos previa confirmación. | Cumplido |
| RF08 | Registrar ventas seleccionando producto, cantidad y medio de pago, con cálculo automático. | Cumplido |
| RF09 | Consultar el historial de ventas con nombre del producto y total vendido. | Cumplido |
| RF10 | Navegar entre las pantallas desde el inicio y regresar mediante la flecha del AppBar. | Cumplido |

