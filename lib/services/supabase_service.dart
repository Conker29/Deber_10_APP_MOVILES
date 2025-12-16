import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models/producto.dart';

class SupabaseService {
  static SupabaseClient? _client;

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: SupabaseConfig.supabaseUrl,
      anonKey: SupabaseConfig.supabaseAnonKey,
    );
    _client = Supabase.instance.client;
  }

  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase no ha sido inicializado');
    }
    return _client!;
  }

  // CRUD de Productos
  static Future<List<Producto>> obtenerProductos() async {
    try {
      final response = await client
          .from('productos')
          .select()
          .eq('disponible', true)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => Producto.fromJson(json))
          .toList();
    } catch (e) {
      print('Error al obtener productos: $e');
      // Si hay error, devolver productos de ejemplo
      return Producto.obtenerProductosEjemplo();
    }
  }

  static Future<Producto?> obtenerProductoPorId(String id) async {
    try {
      final response = await client
          .from('productos')
          .select()
          .eq('id', id)
          .single();

      return Producto.fromJson(response);
    } catch (e) {
      print('Error al obtener producto: $e');
      return null;
    }
  }

  static Future<bool> crearProducto(Producto producto) async {
    try {
      await client.from('productos').insert({
        'nombre': producto.nombre,
        'descripcion': producto.descripcion,
        'precio': producto.precio,
        'imagen': producto.imagen,
        'categoria': producto.categoria,
        'disponible': producto.disponible,
      });
      return true;
    } catch (e) {
      print('Error al crear producto: $e');
      return false;
    }
  }

  static Future<bool> actualizarProducto(Producto producto) async {
    try {
      await client.from('productos').update({
        'nombre': producto.nombre,
        'descripcion': producto.descripcion,
        'precio': producto.precio,
        'imagen': producto.imagen,
        'categoria': producto.categoria,
        'disponible': producto.disponible,
      }).eq('id', producto.id);
      return true;
    } catch (e) {
      print('Error al actualizar producto: $e');
      return false;
    }
  }

  static Future<bool> eliminarProducto(String id) async {
    try {
      await client.from('productos').delete().eq('id', id);
      return true;
    } catch (e) {
      print('Error al eliminar producto: $e');
      return false;
    }
  }

  // CRUD de Pedidos
  static Future<String?> crearPedido(Map<String, dynamic> pedidoData) async {
    try {
      final user = client.auth.currentUser;
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await client.from('pedidos').insert({
        'user_id': user.id,
        'subtotal': pedidoData['subtotal'],
        'impuesto': pedidoData['impuesto'],
        'costo_envio': pedidoData['costo_envio'],
        'total': pedidoData['total'],
        'metodo_pago': pedidoData['metodo_pago'],
        'direccion_entrega': pedidoData['direccion_entrega'],
        'para_llevar': pedidoData['para_llevar'],
        'notas_especiales': pedidoData['notas_especiales'],
        'estado': 'pendiente',
      }).select().single();

      return response['id'];
    } catch (e) {
      print('Error al crear pedido: $e');
      return null;
    }
  }

  static Future<bool> crearItemsPedido(
      String pedidoId, List<Map<String, dynamic>> items) async {
    try {
      final itemsData = items.map((item) {
        return {
          'pedido_id': pedidoId,
          'producto_id': item['producto_id'],
          'cantidad': item['cantidad'],
          'precio_unitario': item['precio_unitario'],
          'extras': item['extras'],
          'notas': item['notas'],
        };
      }).toList();

      await client.from('pedido_items').insert(itemsData);
      return true;
    } catch (e) {
      print('Error al crear items del pedido: $e');
      return false;
    }
  }

  static Future<List<Map<String, dynamic>>> obtenerPedidosUsuario() async {
    try {
      final user = client.auth.currentUser;
      if (user == null) {
        throw Exception('Usuario no autenticado');
      }

      final response = await client
          .from('pedidos')
          .select('*, pedido_items(*)')
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      print('Error al obtener pedidos: $e');
      return [];
    }
  }

  // Autenticación
  static Future<bool> signIn(String email, String password) async {
    try {
      await client.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return true;
    } catch (e) {
      print('Error al iniciar sesión: $e');
      return false;
    }
  }

  static Future<bool> signUp(String email, String password, String nombre) async {
    try {
      final response = await client.auth.signUp(
        email: email,
        password: password,
        data: {'nombre': nombre},
      );
      return response.user != null;
    } catch (e) {
      print('Error al registrar usuario: $e');
      return false;
    }
  }

  static Future<void> signOut() async {
    try {
      await client.auth.signOut();
    } catch (e) {
      print('Error al cerrar sesión: $e');
    }
  }

  static Future<bool> resetPassword(String email) async {
    try {
      await client.auth.resetPasswordForEmail(email);
      return true;
    } catch (e) {
      print('Error al enviar email de restablecimiento: $e');
      return false;
    }
  }

  static User? get currentUser => client.auth.currentUser;

  static bool get isAuthenticated => client.auth.currentUser != null;
  
}
