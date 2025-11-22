import { useState, useEffect } from "react";
import { supabase } from "@/integrations/supabase/client";
import { Input } from "@/components/ui/input";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Search } from "lucide-react";
import { toast } from "sonner";
import { Database } from "@/integrations/supabase/types";
import { format } from "date-fns";
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from "@/components/ui/select";

type StockMove = Database["public"]["Tables"]["stock_moves"]["Row"] & {
  product?: { name: string; sku: string };
};

const History = () => {
  const [moves, setMoves] = useState<StockMove[]>([]);
  const [searchTerm, setSearchTerm] = useState("");
  const [filterType, setFilterType] = useState<string>("all");

  useEffect(() => {
    fetchMoves();
  }, []);

  const fetchMoves = async () => {
    const { data, error } = await supabase
      .from("stock_moves")
      .select("*, product:products(name, sku)")
      .order("created_at", { ascending: false })
      .limit(100);

    if (error) {
      toast.error("Failed to load movement history");
      return;
    }

    setMoves(data || []);
  };

  const filteredMoves = moves.filter((move) => {
    const matchesSearch =
      move.reference.toLowerCase().includes(searchTerm.toLowerCase()) ||
      (move.product?.name || "").toLowerCase().includes(searchTerm.toLowerCase()) ||
      (move.product?.sku || "").toLowerCase().includes(searchTerm.toLowerCase());

    const matchesType = filterType === "all" || move.movement_type === filterType;

    return matchesSearch && matchesType;
  });

  const getMovementTypeLabel = (type: string) => {
    const labels: Record<string, string> = {
      receipt: "Receipt",
      delivery: "Delivery",
      transfer: "Transfer",
      adjustment: "Adjustment",
    };
    return labels[type] || type;
  };

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-3xl font-bold tracking-tight">Stock Movement History</h1>
        <p className="text-muted-foreground">Complete ledger of all inventory movements</p>
      </div>

      <div className="flex items-center gap-4">
        <div className="relative flex-1 max-w-sm">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground w-4 h-4" />
          <Input
            placeholder="Search by product, SKU, or reference..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="pl-10"
          />
        </div>
        <Select value={filterType} onValueChange={setFilterType}>
          <SelectTrigger className="w-48">
            <SelectValue placeholder="Filter by type" />
          </SelectTrigger>
          <SelectContent>
            <SelectItem value="all">All Types</SelectItem>
            <SelectItem value="receipt">Receipts</SelectItem>
            <SelectItem value="delivery">Deliveries</SelectItem>
            <SelectItem value="transfer">Transfers</SelectItem>
            <SelectItem value="adjustment">Adjustments</SelectItem>
          </SelectContent>
        </Select>
      </div>

      <div className="border rounded-lg">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Date/Time</TableHead>
              <TableHead>Product</TableHead>
              <TableHead>Type</TableHead>
              <TableHead>Reference</TableHead>
              <TableHead className="text-right">Quantity</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {filteredMoves.length === 0 ? (
              <TableRow>
                <TableCell colSpan={5} className="text-center text-muted-foreground">
                  No movements found
                </TableCell>
              </TableRow>
            ) : (
              filteredMoves.map((move) => (
                <TableRow key={move.id}>
                  <TableCell>
                    {format(new Date(move.created_at), "MMM dd, yyyy HH:mm")}
                  </TableCell>
                  <TableCell>
                    <div>
                      <div className="font-medium">{move.product?.name || "—"}</div>
                      <div className="text-sm text-muted-foreground">
                        {move.product?.sku || "—"}
                      </div>
                    </div>
                  </TableCell>
                  <TableCell>
                    <span className="capitalize">
                      {getMovementTypeLabel(move.movement_type)}
                    </span>
                  </TableCell>
                  <TableCell>{move.reference}</TableCell>
                  <TableCell className="text-right font-medium">
                    {move.quantity}
                  </TableCell>
                </TableRow>
              ))
            )}
          </TableBody>
        </Table>
      </div>
    </div>
  );
};

export default History;
