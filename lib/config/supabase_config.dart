class SupabaseConfig {
  // IMPORTANTE: Reemplaza estos valores con tus propias credenciales de Supabase
  // Obtén estas credenciales desde: https://app.supabase.com
  // Project Settings > API
  
  static const String supabaseUrl = 'https://iqoiryyqjydadcqepcka.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Imlxb2lyeXlxanlkYWRjcWVwY2thIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjU4OTkwNjEsImV4cCI6MjA4MTQ3NTA2MX0.n88n7UsWmPLdyjhWiXuvOweW64qR6O0Vp6JXBXUv4I8';
  
  // Ejemplo:
  // static const String supabaseUrl = 'https://xyzcompany.supabase.co';
  // static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
}

/*
INSTRUCCIONES PARA CONFIGURAR SUPABASE:

1. Crear cuenta en Supabase:
   - Ve a https://supabase.com
   - Crea una cuenta gratuita
   - Crea un nuevo proyecto

2. Crear las tablas en Supabase:
   - Ve a SQL Editor en tu proyecto de Supabase
   - Ejecuta el siguiente SQL:

-- Tabla de productos
CREATE TABLE productos (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  nombre TEXT NOT NULL,
  descripcion TEXT,
  precio DECIMAL(10,2) NOT NULL,
  imagen TEXT,
  categoria TEXT NOT NULL,
  disponible BOOLEAN DEFAULT true,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabla de pedidos
CREATE TABLE pedidos (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  user_id UUID REFERENCES auth.users(id),
  subtotal DECIMAL(10,2) NOT NULL,
  impuesto DECIMAL(10,2) NOT NULL,
  costo_envio DECIMAL(10,2) NOT NULL,
  total DECIMAL(10,2) NOT NULL,
  metodo_pago TEXT,
  direccion_entrega TEXT,
  para_llevar BOOLEAN DEFAULT false,
  notas_especiales TEXT,
  estado TEXT DEFAULT 'pendiente',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabla de items de pedido
CREATE TABLE pedido_items (
  id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
  pedido_id UUID REFERENCES pedidos(id) ON DELETE CASCADE,
  producto_id UUID REFERENCES productos(id),
  cantidad INTEGER NOT NULL,
  precio_unitario DECIMAL(10,2) NOT NULL,
  extras TEXT[],
  notas TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Habilitar RLS (Row Level Security)
ALTER TABLE productos ENABLE ROW LEVEL SECURITY;
ALTER TABLE pedidos ENABLE ROW LEVEL SECURITY;
ALTER TABLE pedido_items ENABLE ROW LEVEL SECURITY;

-- Políticas de acceso
CREATE POLICY "Productos son públicos" ON productos FOR SELECT USING (true);
CREATE POLICY "Solo admins pueden insertar productos" ON productos FOR INSERT WITH CHECK (auth.role() = 'authenticated');

CREATE POLICY "Usuarios pueden ver sus pedidos" ON pedidos FOR SELECT USING (auth.uid() = user_id);
CREATE POLICY "Usuarios pueden crear pedidos" ON pedidos FOR INSERT WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Usuarios pueden ver items de sus pedidos" ON pedido_items FOR SELECT 
  USING (pedido_id IN (SELECT id FROM pedidos WHERE user_id = auth.uid()));

3. Insertar productos de ejemplo:

INSERT INTO productos (nombre, descripcion, precio, imagen, categoria, disponible)
VALUES 
  ('Hamburguesa Clásica', 'Carne de res, lechuga, tomate, queso y salsa especial', 5.99, 'https://picsum.photos/200/200?random=1', 'Hamburguesas', true),
  ('Pizza Margarita', 'Salsa de tomate, mozzarella y albahaca fresca', 8.99, 'https://picsum.photos/200/200?random=2', 'Pizzas', true),
  ('Hot Dog Especial', 'Salchicha premium con cebolla caramelizada', 3.99, 'https://picsum.photos/200/200?random=3', 'Hot Dogs', true),
  ('Papas Fritas', 'Papas crujientes con sal', 2.99, 'https://picsum.photos/200/200?random=4', 'Acompañamientos', true),
  ('Coca Cola', 'Bebida refrescante 500ml', 1.99, 'https://picsum.photos/200/200?random=5', 'Bebidas', true),
  ('Nuggets de Pollo', '10 piezas de pollo empanizado', 4.99, 'https://picsum.photos/200/200?random=6', 'Pollo', true);

4. Configurar Autenticación:
   - Ve a Authentication > Providers
   - Habilita "Email" como proveedor
   - Configura las URLs de redirección según tus necesidades

5. Obtener credenciales:
   - Ve a Project Settings > API
   - Copia la URL y la Anon Key
   - Pégalas en este archivo (supabase_config.dart)
*/