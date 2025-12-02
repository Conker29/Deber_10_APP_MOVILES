import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../widgets/carrito_item.dart';
import 'pedido_screen.dart';

class CarritoScreen extends StatefulWidget {
  final Pedido pedido;
  final VoidCallback onPedidoActualizado;

  const CarritoScreen({
    super.key,
    required this.pedido,
    required this.onPedidoActualizado,
  });

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  @override
  Widget build(BuildContext context) {
    if (widget.pedido.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 100,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 16),
            Text(
              'Tu carrito está vacío',
              style: TextStyle(
                fontSize: 20,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Agrega productos del menú',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Encabezado con cantidad de items
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.orange.shade50,
          child: Row(
            children: [
              Icon(Icons.shopping_cart, color: Colors.orange.shade700),
              const SizedBox(width: 12),
              Text(
                '${widget.pedido.cantidadItems} ${widget.pedido.cantidadItems == 1 ? "producto" : "productos"} en el carrito',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange.shade700,
                ),
              ),
            ],
          ),
        ),

        // ListView con items del carrito - USANDO CarritoItem
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: widget.pedido.items.length,
            itemBuilder: (context, index) {
              final item = widget.pedido.items[index];
              return CarritoItem(
                item: item,
                onCantidadCambiada: (nuevaCantidad) {
                  setState(() {
                    if (nuevaCantidad > 0) {
                      item.cantidad = nuevaCantidad;
                    } else {
                      widget.pedido.items.removeAt(index);
                    }
                  });
                  widget.onPedidoActualizado();
                },
                onEliminar: () {
                  setState(() {
                    widget.pedido.items.removeAt(index);
                  });
                  widget.onPedidoActualizado();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${item.producto.nombre} eliminado del carrito'),
                      duration: const Duration(seconds: 2),
                      action: SnackBarAction(
                        label: 'Deshacer',
                        onPressed: () {
                          setState(() {
                            widget.pedido.items.insert(index, item);
                          });
                          widget.onPedidoActualizado();
                        },
                      ),
                    ),
                  );
                },
                onEditar: () {
                  _mostrarDialogoEditar(context, item);
                },
              );
            },
          ),
        ),

        // Resumen y botón de pedido
        _ResumenPedido(
          pedido: widget.pedido,
          onConfirmarPedido: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PedidoScreen(
                  pedido: widget.pedido,
                  onPedidoConfirmado: () {
                    setState(() {
                      widget.pedido.items.clear();
                    });
                    widget.onPedidoActualizado();
                  },
                ),
              ),
            );
          },
          onVaciarCarrito: () {
            _mostrarDialogoVaciar(context);
          },
        ),
      ],
    );
  }

  void _mostrarDialogoEditar(BuildContext context, ItemPedido item) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Editar ${item.producto.nombre}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Cantidad:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('${item.cantidad} unidades'),
            const SizedBox(height: 8),
            if (item.extrasSeleccionados.isNotEmpty) ...[
              const Text('Extras:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(item.extrasSeleccionados.join(', ')),
              const SizedBox(height: 8),
            ],
            if (item.notas != null) ...[
              const Text('Notas:', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(item.notas!),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoVaciar(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vaciar carrito'),
        content: const Text(
          '¿Estás seguro de que deseas eliminar todos los productos del carrito?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                widget.pedido.items.clear();
              });
              widget.onPedidoActualizado();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Carrito vaciado'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Vaciar'),
          ),
        ],
      ),
    );
  }
}

class _ResumenPedido extends StatelessWidget {
  final Pedido pedido;
  final VoidCallback onConfirmarPedido;
  final VoidCallback onVaciarCarrito;

  const _ResumenPedido({
    required this.pedido,
    required this.onConfirmarPedido,
    required this.onVaciarCarrito,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _FilaResumen('Subtotal', pedido.subtotal),
          _FilaResumen('Impuesto (12%)', pedido.impuesto),
          _FilaResumen('Envío', pedido.costoEnvio),
          const Divider(height: 24),
          _FilaResumen(
            'Total',
            pedido.total,
            esTotal: true,
          ),
          const SizedBox(height: 16),

          // Botón principal - Proceder al pago
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onConfirmarPedido,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Proceder al Pago',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Botón secundario - Vaciar carrito
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onVaciarCarrito,
              icon: const Icon(Icons.delete_outline),
              label: const Text('Vaciar Carrito'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaResumen extends StatelessWidget {
  final String etiqueta;
  final double monto;
  final bool esTotal;

  const _FilaResumen(
    this.etiqueta,
    this.monto, {
    this.esTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            etiqueta,
            style: TextStyle(
              fontSize: esTotal ? 18 : 14,
              fontWeight: esTotal ? FontWeight.bold : FontWeight.normal,
              color: esTotal ? Colors.black : Colors.grey.shade700,
            ),
          ),
          Text(
            '\$${monto.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: esTotal ? 20 : 16,
              fontWeight: FontWeight.bold,
              color: esTotal ? Colors.orange : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}