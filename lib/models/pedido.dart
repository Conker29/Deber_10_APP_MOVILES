import 'producto.dart';

class ItemPedido {
  final Producto producto;
  int cantidad;
  final List<String> extrasSeleccionados;
  String? notas;

  ItemPedido({
    required this.producto,
    this.cantidad = 1,
    this.extrasSeleccionados = const [],
    this.notas,
  });

  double get subtotal {
    double precioBase = producto.precio * cantidad;
    double precioExtras = extrasSeleccionados.length * 0.5 * cantidad;
    return precioBase + precioExtras;
  }
}

class Pedido {
  final List<ItemPedido> items;
  String? metodoPago;
  String? direccionEntrega;
  bool paraLlevar;
  String? notasEspeciales;

  Pedido({
    this.items = const [],
    this.metodoPago,
    this.direccionEntrega,
    this.paraLlevar = false,
    this.notasEspeciales,
  });

  double get subtotal {
    return items.fold(0, (sum, item) => sum + item.subtotal);
  }

  double get impuesto {
    return subtotal * 0.12; // 12% de IVA
  }

  double get costoEnvio {
    return paraLlevar ? 0 : 2.50;
  }

  double get total {
    return subtotal + impuesto + costoEnvio;
  }

  int get cantidadItems {
    return items.fold(0, (sum, item) => sum + item.cantidad);
  }
}