import { NavLink } from "@/components/NavLink";
import { Package, LayoutDashboard, Warehouse, Settings, ArrowDownToLine, ArrowUpFromLine, ArrowLeftRight, FileEdit, History } from "lucide-react";
import { cn } from "@/lib/utils";

const navItems = [
  { icon: LayoutDashboard, label: "Dashboard", to: "/" },
  { icon: Package, label: "Products", to: "/products" },
  { icon: ArrowDownToLine, label: "Receipts", to: "/receipts" },
  { icon: ArrowUpFromLine, label: "Deliveries", to: "/deliveries" },
  { icon: ArrowLeftRight, label: "Transfers", to: "/transfers" },
  { icon: FileEdit, label: "Adjustments", to: "/adjustments" },
  { icon: History, label: "Move History", to: "/history" },
  { icon: Warehouse, label: "Warehouses", to: "/warehouses" },
  { icon: Settings, label: "Settings", to: "/settings" },
];

export const Sidebar = () => {
  return (
    <div className="w-64 bg-sidebar border-r border-sidebar-border flex flex-col">
      <div className="p-6 border-b border-sidebar-border">
        <div className="flex items-center gap-3">
          <div className="w-10 h-10 bg-sidebar-primary rounded-lg flex items-center justify-center">
            <Package className="w-5 h-5 text-sidebar-primary-foreground" />
          </div>
          <h1 className="text-xl font-bold text-sidebar-foreground">StockMaster</h1>
        </div>
      </div>
      
      <nav className="flex-1 p-4 space-y-1">
        {navItems.map((item) => (
          <NavLink
            key={item.to}
            to={item.to}
            className={cn(
              "flex items-center gap-3 px-3 py-2 rounded-lg text-sidebar-foreground/70 hover:bg-sidebar-accent hover:text-sidebar-accent-foreground transition-colors"
            )}
            activeClassName="bg-sidebar-accent text-sidebar-accent-foreground font-medium"
          >
            <item.icon className="w-5 h-5" />
            <span>{item.label}</span>
          </NavLink>
        ))}
      </nav>
    </div>
  );
};
