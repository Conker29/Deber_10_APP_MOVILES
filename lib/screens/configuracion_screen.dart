import 'package:flutter/material.dart';

// WIDGETS UTILIZADOS: #13: Switch adicionales

class ConfiguracionScreen extends StatefulWidget {
  final bool modoOscuro;
  final VoidCallback onToggleTema;

  const ConfiguracionScreen({
    super.key,
    required this.modoOscuro,
    required this.onToggleTema,
  });

  @override
  State<ConfiguracionScreen> createState() => _ConfiguracionScreenState();
}

class _ConfiguracionScreenState extends State<ConfiguracionScreen> {
  bool _notificacionesPedidos = true;
  bool _notificacionesPromociones = true;
  bool _guardarHistorial = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuración'),
        elevation: 2,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Sección Apariencia
          const Text(
            'Apariencia',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              title: const Text('Modo Oscuro'),
              subtitle: const Text('Cambiar tema de la aplicación'),
              secondary: Icon(
                widget.modoOscuro ? Icons.dark_mode : Icons.light_mode,
                color: Colors.orange,
              ),
              value: widget.modoOscuro,
              onChanged: (value) {
                widget.onToggleTema();
              },
            ),
          ),
          const SizedBox(height: 24),

          // Sección Notificaciones
          const Text(
            'Notificaciones',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Estado de pedidos'),
                  subtitle: const Text('Recibe actualizaciones de tus pedidos'),
                  secondary: const Icon(Icons.notifications_active,
                      color: Colors.orange),
                  value: _notificacionesPedidos,
                  onChanged: (value) {
                    setState(() {
                      _notificacionesPedidos = value;
                    });
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text('Promociones'),
                  subtitle: const Text('Recibe ofertas y descuentos'),
                  secondary:
                      const Icon(Icons.local_offer, color: Colors.orange),
                  value: _notificacionesPromociones,
                  onChanged: (value) {
                    setState(() {
                      _notificacionesPromociones = value;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Sección Privacidad
          const Text(
            'Privacidad y Datos',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              title: const Text('Guardar historial'),
              subtitle: const Text('Guardar historial de pedidos'),
              secondary: const Icon(Icons.history, color: Colors.orange),
              value: _guardarHistorial,
              onChanged: (value) {
                setState(() {
                  _guardarHistorial = value;
                });
              },
            ),
          ),
          const SizedBox(height: 24),

          // Sección Información
          const Text(
            'Información',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline, color: Colors.orange),
                  title: const Text('Acerca de'),
                  subtitle: const Text('Versión 1.0.0'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'Fast Food App',
                      applicationVersion: '1.0.0',
                      applicationIcon:
                          const Icon(Icons.fastfood, size: 48, color: Colors.orange),
                      children: const [
                        Text('Aplicación de pedidos de comida rápida'),
                        Text('Desarrollada con Flutter'),
                      ],
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.privacy_tip, color: Colors.orange),
                  title: const Text('Política de Privacidad'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Abriendo política...')),
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.description, color: Colors.orange),
                  title: const Text('Términos y Condiciones'),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Abriendo términos...')),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}