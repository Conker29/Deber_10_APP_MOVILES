import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'models/pedido.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Supabase
  try {
    await SupabaseService.initialize();
    print('✅ Supabase inicializado correctamente');
  } catch (e) {
    print('⚠️ Error al inicializar Supabase: $e');
    print('La app funcionará con datos locales');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Estado global del carrito
  final Pedido _pedidoActual = Pedido(items: []);
  bool _modoOscuro = false;

  void _actualizarPedido() {
    setState(() {});
  }

  void _toggleTema() {
    setState(() {
      _modoOscuro = !_modoOscuro;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fast Food App',
      
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: _modoOscuro ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      ),
      
      // Pantalla inicial basada en si hay sesión activa
      home: _buildInitialScreen(),
    );
  }

  Widget _buildInitialScreen() {
    // Verificar si hay sesión activa
    final isAuthenticated = SupabaseService.isAuthenticated;
    
    if (isAuthenticated) {
      // Si hay sesión, ir directo a Home
      return HomeScreen(
        pedido: _pedidoActual,
        onPedidoActualizado: _actualizarPedido,
        modoOscuro: _modoOscuro,
        onToggleTema: _toggleTema,
      );
    } else {
      // Si no hay sesión, mostrar Login
      return LoginScreen(
        pedido: _pedidoActual,
        onPedidoActualizado: _actualizarPedido,
        modoOscuro: _modoOscuro,
        onToggleTema: _toggleTema,
      );
    }
  }
}