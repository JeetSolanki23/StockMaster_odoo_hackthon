import { useEffect, useState } from "react";
import { supabase } from "@/integrations/supabase/client";
import { KPICard } from "@/components/dashboard/KPICard";
import { Package, AlertTriangle, XCircle, Clock, Truck, ArrowLeftRight } from "lucide-react";
import { Card, CardContent, CardDescription, CardHeader, CardTitle } from "@/components/ui/card";

interface KPIData {
  totalProducts: number;
  lowStock: number;
  outOfStock: number;
  pendingReceipts: number;
  pendingDeliveries: number;
  scheduledTransfers: number;
}

const Dashboard = () => {
  const [kpis, setKpis] = useState<KPIData>({
    totalProducts: 0,
    lowStock: 0,
    outOfStock: 0,
    pendingReceipts: 0,
    pendingDeliveries: 0,
    scheduledTransfers: 0,
  });

  useEffect(() => {
    fetchKPIs();
  }, []);

  const fetchKPIs = async () => {
    try {
      // Fetch total products
      const { count: totalProducts } = await supabase
        .from("products")
        .select("*", { count: "exact", head: true })
        .eq("is_active", true);

      // Fetch pending receipts
      const { count: pendingReceipts } = await supabase
        .from("receipts")
        .select("*", { count: "exact", head: true })
        .in("status", ["draft", "waiting", "ready"]);

      // Fetch pending deliveries
      const { count: pendingDeliveries } = await supabase
        .from("deliveries")
        .select("*", { count: "exact", head: true })
        .in("status", ["draft", "waiting", "ready"]);

      // Fetch scheduled transfers
      const { count: scheduledTransfers } = await supabase
        .from("internal_transfers")
        .select("*", { count: "exact", head: true })
        .in("status", ["draft", "waiting", "ready"]);

      // Fetch stock quantities for low/out of stock
      const { data: stockData } = await supabase
        .from("stock_quants")
        .select("quantity, product:products(reorder_point)");

      let lowStock = 0;
      let outOfStock = 0;

      stockData?.forEach((item) => {
        if (item.quantity === 0) {
          outOfStock++;
        } else if (item.product && item.quantity <= item.product.reorder_point) {
          lowStock++;
        }
      });

      setKpis({
        totalProducts: totalProducts || 0,
        lowStock,
        outOfStock,
        pendingReceipts: pendingReceipts || 0,
        pendingDeliveries: pendingDeliveries || 0,
        scheduledTransfers: scheduledTransfers || 0,
      });
    } catch (error) {
      console.error("Error fetching KPIs:", error);
    }
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl font-bold tracking-tight">Dashboard</h1>
        <p className="text-muted-foreground">Real-time overview of your inventory operations</p>
      </div>

      <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
        <KPICard
          title="Total Products"
          value={kpis.totalProducts}
          icon={Package}
          description="Active products in system"
        />
        <KPICard
          title="Low Stock Items"
          value={kpis.lowStock}
          icon={AlertTriangle}
          description="Products below reorder point"
        />
        <KPICard
          title="Out of Stock"
          value={kpis.outOfStock}
          icon={XCircle}
          description="Products with zero quantity"
        />
        <KPICard
          title="Pending Receipts"
          value={kpis.pendingReceipts}
          icon={Clock}
          description="Incoming stock operations"
        />
        <KPICard
          title="Pending Deliveries"
          value={kpis.pendingDeliveries}
          icon={Truck}
          description="Outgoing stock operations"
        />
        <KPICard
          title="Scheduled Transfers"
          value={kpis.scheduledTransfers}
          icon={ArrowLeftRight}
          description="Internal movements pending"
        />
      </div>

      <Card>
        <CardHeader>
          <CardTitle>Quick Actions</CardTitle>
          <CardDescription>
            Common operations to manage your inventory
          </CardDescription>
        </CardHeader>
        <CardContent>
          <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-4">
            <a href="/products" className="p-4 border rounded-lg hover:bg-accent transition-colors cursor-pointer">
              <Package className="w-8 h-8 mb-2 text-primary" />
              <h3 className="font-semibold">Manage Products</h3>
              <p className="text-sm text-muted-foreground">Add or update products</p>
            </a>
            <a href="/receipts" className="p-4 border rounded-lg hover:bg-accent transition-colors cursor-pointer">
              <Clock className="w-8 h-8 mb-2 text-primary" />
              <h3 className="font-semibold">New Receipt</h3>
              <p className="text-sm text-muted-foreground">Record incoming stock</p>
            </a>
            <a href="/deliveries" className="p-4 border rounded-lg hover:bg-accent transition-colors cursor-pointer">
              <Truck className="w-8 h-8 mb-2 text-primary" />
              <h3 className="font-semibold">New Delivery</h3>
              <p className="text-sm text-muted-foreground">Process outgoing stock</p>
            </a>
            <a href="/history" className="p-4 border rounded-lg hover:bg-accent transition-colors cursor-pointer">
              <ArrowLeftRight className="w-8 h-8 mb-2 text-primary" />
              <h3 className="font-semibold">View History</h3>
              <p className="text-sm text-muted-foreground">Check stock movements</p>
            </a>
          </div>
        </CardContent>
      </Card>
    </div>
  );
};

export default Dashboard;
