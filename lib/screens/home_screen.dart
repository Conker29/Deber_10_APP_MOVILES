import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/pedido.dart';
import '../widgets/custom_drawer.dart';
import 'menu_screen.dart';
import 'carrito_screen.dart';
import 'configuracion_screen.dart';

// WIDGETS UTILIZADOS EN ESTA PANTALLA:
// #1: Scaffold, #2: AppBar, #3: Drawer (via CustomDrawer)
// #4: Column/Row, #6: Expanded, #7: Container
// #8: Padding, Center, #9: SizedBox, #12: ElevatedButton

class HomeScreen extends StatefulWidget {
  final Pedido pedido;
  final VoidCallback onPedidoActualizado;
  final bool modoOscuro;
  final VoidCallback onToggleTema;

  const HomeScreen({
    super.key,
    required this.pedido,
    required this.onPedidoActualizado,
    required this.modoOscuro,
    required this.onToggleTema,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceSeleccionado = 0;

  @override
  Widget build(BuildContext context) {
    // Lista de pantallas
    final List<Widget> _pantallas = [
      _PantallaInicio(
        onVerMenu: () => setState(() => _indiceSeleccionado = 1),
        pedido: widget.pedido,
      ),
      MenuScreen(
        pedido: widget.pedido,
        onPedidoActualizado: widget.onPedidoActualizado,
      ),
      CarritoScreen(
        pedido: widget.pedido,
        onPedidoActualizado: widget.onPedidoActualizado,
      ),
    ];

    // WIDGET #1: Scaffold
    return Scaffold(
      // WIDGET #2: AppBar
      appBar: AppBar(
        title: const Text('Fast Food App'),
        centerTitle: true,
        elevation: 2,
        actions: [
          // Badge del carrito
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.shopping_cart),
                onPressed: () {
                  setState(() => _indiceSeleccionado = 2);
                },
              ),
              if (widget.pedido.cantidadItems > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 16,
                      minHeight: 16,
                    ),
                    child: Text(
                      '${widget.pedido.cantidadItems}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),

      // WIDGET #3: Drawer (menú lateral)
      drawer: CustomDrawer(
        onConfiguracionTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ConfiguracionScreen(
                modoOscuro: widget.modoOscuro,
                onToggleTema: widget.onToggleTema,
              ),
            ),
          );
        },
        onHistorialTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Historial de pedidos próximamente')),
          );
        },
        onAyudaTap: () {
          _mostrarDialogoAyuda(context);
        },
      ),

      body: _pantallas[_indiceSeleccionado],

      // BottomNavigationBar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceSeleccionado,
        onTap: (indice) => setState(() => _indiceSeleccionado = indice),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menú',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Carrito',
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoAyuda(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ayuda y Soporte'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('¿Necesitas ayuda?'),
            const SizedBox(height: 16),
            const Text('📞 Teléfono: (02) 123-4567'),
            const Text('📧 Email: soporte@fastfood.com'),
            const Text('🕒 Horario: 8:00 - 22:00'),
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
}

// Pantalla de inicio (Home)
class _PantallaInicio extends StatelessWidget {
  final VoidCallback onVerMenu;
  final Pedido pedido;

  const _PantallaInicio({
    required this.onVerMenu,
    required this.pedido,
  });

  @override
  Widget build(BuildContext context) {
    // WIDGET #4: Column con múltiples children
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner principal con Stack
          // WIDGET #5: Stack
          Stack(
            children: [
              // WIDGET #7: Container con decoración
              Container(
                height: 200,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.orange.shade400, Colors.deepOrange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
              // WIDGET #8: Padding y Center
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.fastfood,
                        size: 60,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        '¡Bienvenido!',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Tu comida favorita en minutos',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // WIDGET #8: Padding
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Categorías rápidas
                const Text(
                  'Categorías Populares',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // WIDGET #9: SizedBox para espaciado
                const SizedBox(height: 16),
                
                // WIDGET #4: Row con categorías
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _CategoriaCard(
                      icono: Icons.lunch_dining,
                      titulo: 'Hamburguesas',
                      color: Colors.red,
                    ),
                    _CategoriaCard(
                      icono: Icons.local_pizza,
                      titulo: 'Pizzas',
                      color: Colors.orange,
                    ),
                    _CategoriaCard(
                      icono: Icons.local_drink,
                      titulo: 'Bebidas',
                      color: Colors.blue,
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Promociones
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber, width: 2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.local_offer, color: Colors.amber, size: 40),
                      const SizedBox(width: 16),
                      // WIDGET #6: Expanded
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              '¡Oferta Especial!',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const Text(
                              '20% de descuento en tu primer pedido',
                              style: TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Estadísticas
                Row(
                  children: [
                    Expanded(
                      child: _EstadisticaCard(
                        icono: Icons.star,
                        valor: '4.8',
                        etiqueta: 'Rating',
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _EstadisticaCard(
                        icono: Icons.delivery_dining,
                        valor: '30 min',
                        etiqueta: 'Entrega',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // WIDGET #12: ElevatedButton
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: onVerMenu,
                    icon: const Icon(Icons.restaurant_menu),
                    label: const Text(
                      'Ver Menú Completo',
                      style: TextStyle(fontSize: 18),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoriaCard extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final Color color;

  const _CategoriaCard({
    required this.icono,
    required this.titulo,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 70,
          height: 70,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icono, size: 35, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          titulo,
          style: const TextStyle(fontSize: 12),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _EstadisticaCard extends StatelessWidget {
  final IconData icono;
  final String valor;
  final String etiqueta;

  const _EstadisticaCard({
    required this.icono,
    required this.valor,
    required this.etiqueta,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icono, color: Colors.orange, size: 30),
          const SizedBox(height: 8),
          Text(
            valor,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            etiqueta,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}