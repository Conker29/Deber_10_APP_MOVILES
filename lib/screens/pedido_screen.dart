import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../widgets/carrito_item.dart';
import '../services/pedido_service.dart';

class PedidoScreen extends StatefulWidget {
  final Pedido pedido;
  final VoidCallback onPedidoConfirmado;

  const PedidoScreen({
    super.key,
    required this.pedido,
    required this.onPedidoConfirmado,
  });

  @override
  State<PedidoScreen> createState() => _PedidoScreenState();
}

class _PedidoScreenState extends State<PedidoScreen> {
  // Radio
  String _metodoPagoSeleccionado = 'efectivo';
  
  // Switch
  bool _paraLlevar = false;
  
  // Checkbox
  bool _aceptarTerminos = false;
  bool _enviarFactura = false;

  // Controllers para TextFields
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _notasController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirmar Pedido'),
        elevation: 2,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resumen del pedido usando ResumenCarrito widget
              ResumenCarrito(pedido: widget.pedido),
              
              const SizedBox(height: 24),
              const Divider(),
              const SizedBox(height: 24),

              // Información de contacto
              const Text(
                'Información de Contacto',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _nombreController,
                decoration: InputDecoration(
                  labelText: 'Nombre completo *',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _telefonoController,
                decoration: InputDecoration(
                  labelText: 'Teléfono *',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 24),

              // Tipo de entrega
              const Text(
                'Tipo de Entrega',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // WIDGET #13: Switch
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Para llevar',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _paraLlevar
                                ? 'Recoger en local (Sin costo)'
                                : 'Entrega a domicilio (\$2.50)',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _paraLlevar,
                      onChanged: (value) {
                        setState(() {
                          _paraLlevar = value;
                          widget.pedido.paraLlevar = value;
                        });
                      },
                      activeColor: Colors.orange,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (!_paraLlevar) ...[
                TextField(
                  controller: _direccionController,
                  decoration: InputDecoration(
                    labelText: 'Dirección de entrega *',
                    prefixIcon: const Icon(Icons.location_on),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    helperText: 'Incluye referencias del lugar',
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 24),
              ] else
                const SizedBox(height: 8),

              // Método de pago
              const Text(
                'Método de Pago',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // WIDGET #13: Radio buttons
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    RadioListTile<String>(
                      title: const Row(
                        children: [
                          Icon(Icons.money, color: Colors.green),
                          SizedBox(width: 8),
                          Text('Efectivo'),
                        ],
                      ),
                      subtitle: const Text('Pago contra entrega'),
                      value: 'efectivo',
                      groupValue: _metodoPagoSeleccionado,
                      onChanged: (value) {
                        setState(() {
                          _metodoPagoSeleccionado = value!;
                        });
                      },
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Row(
                        children: [
                          Icon(Icons.credit_card, color: Colors.blue),
                          SizedBox(width: 8),
                          Text('Tarjeta de Crédito/Débito'),
                        ],
                      ),
                      subtitle: const Text('Pago seguro en línea'),
                      value: 'tarjeta',
                      groupValue: _metodoPagoSeleccionado,
                      onChanged: (value) {
                        setState(() {
                          _metodoPagoSeleccionado = value!;
                        });
                      },
                    ),
                    const Divider(height: 1),
                    RadioListTile<String>(
                      title: const Row(
                        children: [
                          Icon(Icons.account_balance_wallet,
                              color: Colors.orange),
                          SizedBox(width: 8),
                          Text('Transferencia'),
                        ],
                      ),
                      subtitle: const Text('Transferencia bancaria'),
                      value: 'transferencia',
                      groupValue: _metodoPagoSeleccionado,
                      onChanged: (value) {
                        setState(() {
                          _metodoPagoSeleccionado = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Notas adicionales
              const Text(
                'Notas Especiales',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _notasController,
                decoration: InputDecoration(
                  labelText: 'Instrucciones adicionales (opcional)',
                  hintText:
                      'Ej: Tocar el timbre, dejar en portería...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 24),

              // Opciones adicionales
              const Text(
                'Opciones Adicionales',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // WIDGET #13: Checkbox para factura
              CheckboxListTile(
                title: const Text('Enviar factura electrónica'),
                subtitle: const Text('Recibirás la factura por email'),
                value: _enviarFactura,
                onChanged: (value) {
                  setState(() {
                    _enviarFactura = value!;
                  });
                },
                secondary: const Icon(Icons.receipt_long),
              ),

              const SizedBox(height: 24),

              // WIDGET #13: Checkbox para términos
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: CheckboxListTile(
                  title: const Text(
                    'Acepto los términos y condiciones',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text('Obligatorio para continuar'),
                  value: _aceptarTerminos,
                  onChanged: (value) {
                    setState(() {
                      _aceptarTerminos = value!;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              const SizedBox(height: 24),

              // Botón de confirmar
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _aceptarTerminos ? _confirmarPedido : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    disabledBackgroundColor: Colors.grey.shade300,
                  ),
                  child: const Text(
                    'Confirmar Pedido',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  void _confirmarPedido() async {
    // Validaciones
    if (_nombreController.text.isEmpty) {
      _mostrarError('Por favor ingresa tu nombre');
      return;
    }
    if (_telefonoController.text.isEmpty) {
      _mostrarError('Por favor ingresa tu teléfono');
      return;
    }
    if (!_paraLlevar && _direccionController.text.isEmpty) {
      _mostrarError('Por favor ingresa la dirección de entrega');
      return;
    }

    // Actualizar datos del pedido
    widget.pedido.metodoPago = _metodoPagoSeleccionado;
    widget.pedido.direccionEntrega = _direccionController.text;
    widget.pedido.notasEspeciales = _notasController.text;

    // Mostrar indicador de carga
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    // Intentar guardar en Supabase
    final guardado = await PedidoService.guardarPedido(widget.pedido);
    
    if (!mounted) return;
    
    // Cerrar indicador de carga
    Navigator.pop(context);

    if (!guardado) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Advertencia: El pedido se procesó localmente'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
    }

    // Mostrar diálogo de confirmación
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 32),
            SizedBox(width: 12),
            Text('¡Pedido Confirmado!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(guardado 
              ? 'Tu pedido ha sido recibido exitosamente y guardado en nuestro sistema.'
              : 'Tu pedido ha sido recibido exitosamente.'),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text(
                        '\$${widget.pedido.total.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('Método de pago: ${_getNombreMetodoPago()}'),
                  if (_paraLlevar)
                    const Text('Tipo: Para recoger en local', style: TextStyle(color: Colors.blue))
                  else
                    const Text('Tipo: Entrega a domicilio', style: TextStyle(color: Colors.green)),
                  const SizedBox(height: 8),
                  Text(
                    _paraLlevar 
                      ? 'Estará listo en 20-30 minutos'
                      : 'Será entregado en 30-40 minutos',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              widget.onPedidoConfirmado();
              Navigator.of(context).popUntil((route) => route.isFirst);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(guardado 
                    ? '¡Pedido confirmado y guardado! Gracias por tu compra 🎉'
                    : '¡Pedido confirmado! Gracias por tu compra 🎉'),
                  backgroundColor: Colors.green,
                  duration: const Duration(seconds: 3),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            ),
            child: const Text('Aceptar', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  String _getNombreMetodoPago() {
    switch (_metodoPagoSeleccionado) {
      case 'efectivo':
        return 'Efectivo';
      case 'tarjeta':
        return 'Tarjeta';
      case 'transferencia':
        return 'Transferencia';
      default:
        return 'No especificado';
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    _direccionController.dispose();
    _notasController.dispose();
    super.dispose();
  }
}