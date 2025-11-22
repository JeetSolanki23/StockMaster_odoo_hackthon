-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create enum for document status
CREATE TYPE document_status AS ENUM ('draft', 'waiting', 'ready', 'done', 'canceled');

-- Create enum for movement type
CREATE TYPE movement_type AS ENUM ('receipt', 'delivery', 'transfer', 'adjustment');

-- Categories table
CREATE TABLE categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  description TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Warehouses table
CREATE TABLE warehouses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  address TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Locations table (zones, racks, bins within warehouses)
CREATE TABLE locations (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  warehouse_id UUID NOT NULL REFERENCES warehouses(id) ON DELETE CASCADE,
  code TEXT NOT NULL,
  name TEXT NOT NULL,
  parent_location_id UUID REFERENCES locations(id),
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(warehouse_id, code)
);

-- Products table
CREATE TABLE products (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  sku TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  category_id UUID REFERENCES categories(id),
  unit_of_measure TEXT NOT NULL DEFAULT 'Units',
  description TEXT,
  reorder_point INTEGER DEFAULT 0,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Stock Quants (current stock per product per location)
CREATE TABLE stock_quants (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID NOT NULL REFERENCES products(id) ON DELETE CASCADE,
  location_id UUID NOT NULL REFERENCES locations(id) ON DELETE CASCADE,
  quantity DECIMAL(12,2) NOT NULL DEFAULT 0,
  reserved_quantity DECIMAL(12,2) NOT NULL DEFAULT 0,
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(product_id, location_id)
);

-- Suppliers table
CREATE TABLE suppliers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  address TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Customers table
CREATE TABLE customers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  code TEXT NOT NULL UNIQUE,
  name TEXT NOT NULL,
  email TEXT,
  phone TEXT,
  address TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Receipts (incoming stock)
CREATE TABLE receipts (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reference TEXT NOT NULL UNIQUE,
  supplier_id UUID REFERENCES suppliers(id),
  warehouse_id UUID NOT NULL REFERENCES warehouses(id),
  status document_status NOT NULL DEFAULT 'draft',
  scheduled_date TIMESTAMPTZ,
  notes TEXT,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Receipt lines
CREATE TABLE receipt_lines (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  receipt_id UUID NOT NULL REFERENCES receipts(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id),
  location_id UUID NOT NULL REFERENCES locations(id),
  quantity DECIMAL(12,2) NOT NULL,
  received_quantity DECIMAL(12,2) DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Deliveries (outgoing stock)
CREATE TABLE deliveries (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reference TEXT NOT NULL UNIQUE,
  customer_id UUID REFERENCES customers(id),
  warehouse_id UUID NOT NULL REFERENCES warehouses(id),
  status document_status NOT NULL DEFAULT 'draft',
  scheduled_date TIMESTAMPTZ,
  notes TEXT,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Delivery lines
CREATE TABLE delivery_lines (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  delivery_id UUID NOT NULL REFERENCES deliveries(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id),
  location_id UUID NOT NULL REFERENCES locations(id),
  quantity DECIMAL(12,2) NOT NULL,
  picked_quantity DECIMAL(12,2) DEFAULT 0,
  packed_quantity DECIMAL(12,2) DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Internal transfers
CREATE TABLE internal_transfers (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reference TEXT NOT NULL UNIQUE,
  from_warehouse_id UUID NOT NULL REFERENCES warehouses(id),
  to_warehouse_id UUID NOT NULL REFERENCES warehouses(id),
  status document_status NOT NULL DEFAULT 'draft',
  scheduled_date TIMESTAMPTZ,
  notes TEXT,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Internal transfer lines
CREATE TABLE internal_transfer_lines (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  transfer_id UUID NOT NULL REFERENCES internal_transfers(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id),
  from_location_id UUID NOT NULL REFERENCES locations(id),
  to_location_id UUID NOT NULL REFERENCES locations(id),
  quantity DECIMAL(12,2) NOT NULL,
  transferred_quantity DECIMAL(12,2) DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Stock adjustments
CREATE TABLE stock_adjustments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reference TEXT NOT NULL UNIQUE,
  warehouse_id UUID NOT NULL REFERENCES warehouses(id),
  status document_status NOT NULL DEFAULT 'draft',
  adjustment_date TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  reason TEXT,
  created_by UUID REFERENCES auth.users(id),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Stock adjustment lines
CREATE TABLE stock_adjustment_lines (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  adjustment_id UUID NOT NULL REFERENCES stock_adjustments(id) ON DELETE CASCADE,
  product_id UUID NOT NULL REFERENCES products(id),
  location_id UUID NOT NULL REFERENCES locations(id),
  counted_quantity DECIMAL(12,2) NOT NULL,
  system_quantity DECIMAL(12,2) NOT NULL,
  difference_quantity DECIMAL(12,2) GENERATED ALWAYS AS (counted_quantity - system_quantity) STORED,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Stock moves (ledger of all movements)
CREATE TABLE stock_moves (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  product_id UUID NOT NULL REFERENCES products(id),
  from_location_id UUID REFERENCES locations(id),
  to_location_id UUID REFERENCES locations(id),
  quantity DECIMAL(12,2) NOT NULL,
  movement_type movement_type NOT NULL,
  reference TEXT NOT NULL,
  document_id UUID,
  user_id UUID REFERENCES auth.users(id),
  notes TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE warehouses ENABLE ROW LEVEL SECURITY;
ALTER TABLE locations ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE stock_quants ENABLE ROW LEVEL SECURITY;
ALTER TABLE suppliers ENABLE ROW LEVEL SECURITY;
ALTER TABLE customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE receipt_lines ENABLE ROW LEVEL SECURITY;
ALTER TABLE deliveries ENABLE ROW LEVEL SECURITY;
ALTER TABLE delivery_lines ENABLE ROW LEVEL SECURITY;
ALTER TABLE internal_transfers ENABLE ROW LEVEL SECURITY;
ALTER TABLE internal_transfer_lines ENABLE ROW LEVEL SECURITY;
ALTER TABLE stock_adjustments ENABLE ROW LEVEL SECURITY;
ALTER TABLE stock_adjustment_lines ENABLE ROW LEVEL SECURITY;
ALTER TABLE stock_moves ENABLE ROW LEVEL SECURITY;

-- RLS Policies (authenticated users can access all data)
CREATE POLICY "Authenticated users can view categories" ON categories FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert categories" ON categories FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update categories" ON categories FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete categories" ON categories FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view warehouses" ON warehouses FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert warehouses" ON warehouses FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update warehouses" ON warehouses FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete warehouses" ON warehouses FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view locations" ON locations FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert locations" ON locations FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update locations" ON locations FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete locations" ON locations FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view products" ON products FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert products" ON products FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update products" ON products FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete products" ON products FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view stock_quants" ON stock_quants FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert stock_quants" ON stock_quants FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update stock_quants" ON stock_quants FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete stock_quants" ON stock_quants FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view suppliers" ON suppliers FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert suppliers" ON suppliers FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update suppliers" ON suppliers FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete suppliers" ON suppliers FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view customers" ON customers FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert customers" ON customers FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update customers" ON customers FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete customers" ON customers FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view receipts" ON receipts FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert receipts" ON receipts FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update receipts" ON receipts FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete receipts" ON receipts FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view receipt_lines" ON receipt_lines FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert receipt_lines" ON receipt_lines FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update receipt_lines" ON receipt_lines FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete receipt_lines" ON receipt_lines FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view deliveries" ON deliveries FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert deliveries" ON deliveries FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update deliveries" ON deliveries FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete deliveries" ON deliveries FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view delivery_lines" ON delivery_lines FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert delivery_lines" ON delivery_lines FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update delivery_lines" ON delivery_lines FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete delivery_lines" ON delivery_lines FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view internal_transfers" ON internal_transfers FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert internal_transfers" ON internal_transfers FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update internal_transfers" ON internal_transfers FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete internal_transfers" ON internal_transfers FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view internal_transfer_lines" ON internal_transfer_lines FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert internal_transfer_lines" ON internal_transfer_lines FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update internal_transfer_lines" ON internal_transfer_lines FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete internal_transfer_lines" ON internal_transfer_lines FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view stock_adjustments" ON stock_adjustments FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert stock_adjustments" ON stock_adjustments FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update stock_adjustments" ON stock_adjustments FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete stock_adjustments" ON stock_adjustments FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view stock_adjustment_lines" ON stock_adjustment_lines FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert stock_adjustment_lines" ON stock_adjustment_lines FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update stock_adjustment_lines" ON stock_adjustment_lines FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete stock_adjustment_lines" ON stock_adjustment_lines FOR DELETE TO authenticated USING (true);

CREATE POLICY "Authenticated users can view stock_moves" ON stock_moves FOR SELECT TO authenticated USING (true);
CREATE POLICY "Authenticated users can insert stock_moves" ON stock_moves FOR INSERT TO authenticated WITH CHECK (true);
CREATE POLICY "Authenticated users can update stock_moves" ON stock_moves FOR UPDATE TO authenticated USING (true);
CREATE POLICY "Authenticated users can delete stock_moves" ON stock_moves FOR DELETE TO authenticated USING (true);

-- Triggers for updated_at timestamps
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_categories_updated_at BEFORE UPDATE ON categories FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_warehouses_updated_at BEFORE UPDATE ON warehouses FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_locations_updated_at BEFORE UPDATE ON locations FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_products_updated_at BEFORE UPDATE ON products FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_stock_quants_updated_at BEFORE UPDATE ON stock_quants FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_suppliers_updated_at BEFORE UPDATE ON suppliers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_customers_updated_at BEFORE UPDATE ON customers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_receipts_updated_at BEFORE UPDATE ON receipts FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_deliveries_updated_at BEFORE UPDATE ON deliveries FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_internal_transfers_updated_at BEFORE UPDATE ON internal_transfers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_stock_adjustments_updated_at BEFORE UPDATE ON stock_adjustments FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Create indexes for performance
CREATE INDEX idx_products_sku ON products(sku);
CREATE INDEX idx_products_category ON products(category_id);
CREATE INDEX idx_stock_quants_product ON stock_quants(product_id);
CREATE INDEX idx_stock_quants_location ON stock_quants(location_id);
CREATE INDEX idx_stock_moves_product ON stock_moves(product_id);
CREATE INDEX idx_stock_moves_created ON stock_moves(created_at DESC);
CREATE INDEX idx_receipts_status ON receipts(status);
CREATE INDEX idx_deliveries_status ON deliveries(status);
CREATE INDEX idx_internal_transfers_status ON internal_transfers(status);
CREATE INDEX idx_locations_warehouse ON locations(warehouse_id);