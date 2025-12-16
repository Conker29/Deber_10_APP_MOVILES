import '../models/pedido.dart';
import 'supabase_service.dart';

class PedidoService {
  static Future<bool> guardarPedido(Pedido pedido) async {
    try {
      // Verificar si el usuario está autenticado
      if (!SupabaseService.isAuthenticated) {
        print('Usuario no autenticado, no se puede guardar el pedido en Supabase');
        return true; // Retornar true para permitir pedidos de invitados
      }

      // Crear el pedido en Supabase
      final pedidoId = await SupabaseService.crearPedido({
        'subtotal': pedido.subtotal,
        'impuesto': pedido.impuesto,
        'costo_envio': pedido.costoEnvio,
        'total': pedido.total,
        'metodo_pago': pedido.metodoPago,
        'direccion_entrega': pedido.direccionEntrega,
        'para_llevar': pedido.paraLlevar,
        'notas_especiales': pedido.notasEspeciales,
      });

      if (pedidoId == null) {
        print('Error al crear pedido');
        return false;
      }

      // Crear los items del pedido
      final itemsData = pedido.items.map((item) {
        return {
          'producto_id': item.producto.id,
          'cantidad': item.cantidad,
          'precio_unitario': item.producto.precio,
          'extras': item.extrasSeleccionados,
          'notas': item.notas,
        };
      }).toList();

      final itemsCreados = await SupabaseService.crearItemsPedido(
        pedidoId,
        itemsData,
      );

      if (!itemsCreados) {
        print('Error al crear items del pedido');
        return false;
      }

      print('✅ Pedido guardado exitosamente en Supabase');
      return true;
    } catch (e) {
      print('❌ Error al guardar pedido: $e');
      return false;
    }
  }
}