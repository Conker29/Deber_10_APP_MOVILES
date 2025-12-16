import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/pedido.dart';
import '../widgets/producto_card.dart';
import '../services/supabase_service.dart';

class MenuScreen extends StatefulWidget {
  final Pedido pedido;
  final VoidCallback onPedidoActualizado;

  const MenuScreen({
    super.key,
    required this.pedido,
    required this.onPedidoActualizado,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  List<Producto> _todosLosProductos = [];
  List<Producto> _productosFiltrados = [];
  String _categoriaSeleccionada = 'Todas';
  final TextEditingController _busquedaController = TextEditingController();
  bool _vistaGrid = true;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  Future<void> _cargarProductos() async {
    setState(() => _isLoading = true);
    
    try {
      final productos = await SupabaseService.obtenerProductos();
      setState(() {
        _todosLosProductos = productos;
        _productosFiltrados = productos;
        _isLoading = false;
      });
    } catch (e) {
      print('Error al cargar productos: $e');
      // Si falla, usar productos de ejemplo
      setState(() {
        _todosLosProductos = Producto.obtenerProductosEjemplo();
        _productosFiltrados = _todosLosProductos;
        _isLoading = false;
      });
    }
  }

  void _filtrarProductos(String query) {
    setState(() {
      if (query.isEmpty) {
        if (_categoriaSeleccionada == 'Todas') {
          _productosFiltrados = _todosLosProductos;
        } else {
          _productosFiltrados = _todosLosProductos
              .where((p) => p.categoria == _categoriaSeleccionada)
              .toList();
        }
      } else {
        var productosPorCategoria = _categoriaSeleccionada == 'Todas'
            ? _todosLosProductos
            : _todosLosProductos
                .where((p) => p.categoria == _categoriaSeleccionada)
                .toList();

        _productosFiltrados = productosPorCategoria
            .where((p) =>
                p.nombre.toLowerCase().contains(query.toLowerCase()) ||
                p.descripcion.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
  }

  void _seleccionarCategoria(String categoria) {
    setState(() {
      _categoriaSeleccionada = categoria;
      _busquedaController.clear();
      _filtrarProductos('');
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Cargando productos...'),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Barra de búsqueda y botón de actualizar
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // TextField de búsqueda
              Expanded(
                child: TextField(
                  controller: _busquedaController,
                  decoration: InputDecoration(
                    hintText: 'Buscar productos...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _busquedaController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _busquedaController.clear();
                              _filtrarProductos('');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    filled: true,
                    fillColor: Colors.grey.shade100,
                  ),
                  onChanged: _filtrarProductos,
                ),
              ),
              const SizedBox(width: 8),
              // Botón refrescar
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: _cargarProductos,
                tooltip: 'Actualizar productos',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.green.shade50,
                ),
              ),
              // Botón cambiar vista
              IconButton(
                icon: Icon(_vistaGrid ? Icons.view_list : Icons.grid_view),
                onPressed: () {
                  setState(() {
                    _vistaGrid = !_vistaGrid;
                  });
                },
                tooltip: _vistaGrid ? 'Vista Lista' : 'Vista Grid',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.orange.shade50,
                ),
              ),
            ],
          ),
        ),

        // ListView horizontal con categorías
        SizedBox(
          height: 50,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: Producto.obtenerCategorias().length,
            itemBuilder: (context, index) {
              final categoria = Producto.obtenerCategorias()[index];
              final seleccionada = _categoriaSeleccionada == categoria;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(categoria),
                  selected: seleccionada,
                  onSelected: (_) => _seleccionarCategoria(categoria),
                  backgroundColor: Colors.grey.shade200,
                  selectedColor: Colors.orange,
                  labelStyle: TextStyle(
                    color: seleccionada ? Colors.white : Colors.black,
                    fontWeight:
                        seleccionada ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 8),

        // Grid o Lista de productos
        Expanded(
          child: _productosFiltrados.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.search_off,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        'No se encontraron productos',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                )
              : _vistaGrid
                  ? _construirVistaGrid()
                  : _construirVistaLista(),
        ),
      ],
    );
  }

  Widget _construirVistaGrid() {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: _productosFiltrados.length,
      itemBuilder: (context, index) {
        return ProductoCard(
          producto: _productosFiltrados[index],
          onAgregarAlCarrito: () {
            _mostrarDetalleProducto(_productosFiltrados[index]);
          },
          onTap: () {
            _mostrarDetalleProducto(_productosFiltrados[index]);
          },
        );
      },
    );
  }

  Widget _construirVistaLista() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _productosFiltrados.length,
      itemBuilder: (context, index) {
        return ProductoCardLista(
          producto: _productosFiltrados[index],
          onAgregarAlCarrito: () {
            _mostrarDetalleProducto(_productosFiltrados[index]);
          },
          onTap: () {
            _mostrarDetalleProducto(_productosFiltrados[index]);
          },
        );
      },
    );
  }

  void _mostrarDetalleProducto(Producto producto) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _DetalleProductoSheet(
        producto: producto,
        onAgregar: (itemPedido) {
          setState(() {
            widget.pedido.items.add(itemPedido);
          });
          widget.onPedidoActualizado();
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('${producto.nombre} agregado al carrito'),
              duration: const Duration(seconds: 2),
              action: SnackBarAction(
                label: 'Ver Carrito',
                onPressed: () {},
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }
}

// Sheet de detalle del producto (mismo código que antes)
class _DetalleProductoSheet extends StatefulWidget {
  final Producto producto;
  final Function(ItemPedido) onAgregar;

  const _DetalleProductoSheet({
    required this.producto,
    required this.onAgregar,
  });

  @override
  State<_DetalleProductoSheet> createState() => _DetalleProductoSheetState();
}

class _DetalleProductoSheetState extends State<_DetalleProductoSheet> {
  int _cantidad = 1;
  final List<String> _extrasSeleccionados = [];
  final TextEditingController _notasController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final precioTotal = (widget.producto.precio +
            (_extrasSeleccionados.length * 0.5)) *
        _cantidad;

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(20),
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      widget.producto.imagen,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    widget.producto.nombre,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.producto.descripcion,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (widget.producto.extras.isNotEmpty) ...[
                    const Text(
                      'Extras (+\$0.50 c/u)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...widget.producto.extras.map((extra) {
                      return CheckboxListTile(
                        title: Text(extra),
                        value: _extrasSeleccionados.contains(extra),
                        onChanged: (value) {
                          setState(() {
                            if (value == true) {
                              _extrasSeleccionados.add(extra);
                            } else {
                              _extrasSeleccionados.remove(extra);
                            }
                          });
                        },
                      );
                    }),
                    const SizedBox(height: 16),
                  ],

                  const Text(
                    'Cantidad',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: _cantidad > 1
                            ? () => setState(() => _cantidad--)
                            : null,
                        icon: const Icon(Icons.remove_circle_outline),
                        iconSize: 32,
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.orange),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$_cantidad',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _cantidad++),
                        icon: const Icon(Icons.add_circle_outline),
                        iconSize: 32,
                        color: Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: _notasController,
                    decoration: InputDecoration(
                      labelText: 'Notas especiales',
                      hintText: 'Ej: Sin cebolla, extra salsa...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          '\$${precioTotal.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: () {
                        final itemPedido = ItemPedido(
                          producto: widget.producto,
                          cantidad: _cantidad,
                          extrasSeleccionados: List.from(_extrasSeleccionados),
                          notas: _notasController.text.isEmpty
                              ? null
                              : _notasController.text,
                        );
                        widget.onAgregar(itemPedido);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Agregar al carrito',
                        style: TextStyle(fontSize: 16),
                      ),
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

  @override
  void dispose() {
    _notasController.dispose();
    super.dispose();
  }
}