class Producto {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final String imagen;
  final String categoria;
  final List<String> extras;
  bool disponible;

  Producto({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.imagen,
    required this.categoria,
    this.extras = const [],
    this.disponible = true,
  });

  // Convertir desde JSON (Supabase)
  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      precio: (json['precio'] is String)
          ? double.parse(json['precio'])
          : (json['precio'] ?? 0.0).toDouble(),
      imagen: json['imagen'] ?? 'https://picsum.photos/200/200',
      categoria: json['categoria'] ?? 'General',
      disponible: json['disponible'] ?? true,
      extras: json['extras'] != null
          ? List<String>.from(json['extras'])
          : _obtenerExtrasPorCategoria(json['categoria'] ?? 'General'),
    );
  }

  // Convertir a JSON (para Supabase)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'imagen': imagen,
      'categoria': categoria,
      'disponible': disponible,
    };
  }

  // Obtener extras por categoría
  static List<String> _obtenerExtrasPorCategoria(String categoria) {
    switch (categoria) {
      case 'Hamburguesas':
        return ['Queso extra', 'Bacon', 'Doble carne'];
      case 'Pizzas':
        return ['Borde relleno', 'Extra queso', 'Champiñones'];
      case 'Hot Dogs':
        return ['Queso cheddar', 'Jalapeños', 'Bacon'];
      case 'Pollo':
        return ['Salsa BBQ', 'Salsa Ranch', 'Salsa Honey Mustard'];
      case 'Acompañamientos':
        return ['Tamaño grande', 'Queso fundido', 'Bacon bits'];
      default:
        return [];
    }
  }

  // Datos de ejemplo (para cuando no hay conexión a Supabase)
  static List<Producto> obtenerProductosEjemplo() {
    return [
      Producto(
        id: '1',
        nombre: 'Hamburguesa Clásica',
        descripcion: 'Carne de res, lechuga, tomate, queso y salsa especial',
        precio: 5.99,
        imagen: 'https://picsum.photos/200/200?random=1',
        categoria: 'Hamburguesas',
        extras: ['Queso extra', 'Bacon', 'Doble carne'],
      ),
      Producto(
        id: '2',
        nombre: 'Pizza Margarita',
        descripcion: 'Salsa de tomate, mozzarella y albahaca fresca',
        precio: 8.99,
        imagen: 'https://picsum.photos/200/200?random=2',
        categoria: 'Pizzas',
        extras: ['Borde relleno', 'Extra queso', 'Champiñones'],
      ),
      Producto(
        id: '3',
        nombre: 'Hot Dog Especial',
        descripcion: 'Salchicha premium con cebolla caramelizada',
        precio: 3.99,
        imagen: 'https://picsum.photos/200/200?random=3',
        categoria: 'Hot Dogs',
        extras: ['Queso cheddar', 'Jalapeños', 'Bacon'],
      ),
      Producto(
        id: '4',
        nombre: 'Papas Fritas',
        descripcion: 'Papas crujientes con sal',
        precio: 2.99,
        imagen: 'https://picsum.photos/200/200?random=4',
        categoria: 'Acompañamientos',
        extras: ['Tamaño grande', 'Queso fundido', 'Bacon bits'],
      ),
      Producto(
        id: '5',
        nombre: 'Coca Cola',
        descripcion: 'Bebida refrescante 500ml',
        precio: 1.99,
        imagen: 'https://picsum.photos/200/200?random=5',
        categoria: 'Bebidas',
      ),
      Producto(
        id: '6',
        nombre: 'Nuggets de Pollo',
        descripcion: '10 piezas de pollo empanizado',
        precio: 4.99,
        imagen: 'https://picsum.photos/200/200?random=6',
        categoria: 'Pollo',
        extras: ['Salsa BBQ', 'Salsa Ranch', 'Salsa Honey Mustard'],
      ),
    ];
  }

  static List<String> obtenerCategorias() {
    return [
      'Todas',
      'Hamburguesas',
      'Pizzas',
      'Hot Dogs',
      'Pollo',
      'Acompañamientos',
      'Bebidas',
    ];
  }
}