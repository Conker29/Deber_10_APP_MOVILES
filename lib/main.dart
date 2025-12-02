import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'models/pedido.dart';

void main() {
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
      
      // WIDGET #1: Tema de la aplicación
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          brightness: _modoOscuro ? Brightness.dark : Brightness.light,
        ),
        useMaterial3: true,
      ),
      
      home: HomeScreen(
        pedido: _pedidoActual,
        onPedidoActualizado: _actualizarPedido,
        modoOscuro: _modoOscuro,
        onToggleTema: _toggleTema,
      ),
    );
  }
}