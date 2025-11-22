import { useState, useEffect } from "react";
import { supabase } from "@/integrations/supabase/client";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from "@/components/ui/table";
import { Plus, Search } from "lucide-react";
import { toast } from "sonner";
import { StatusBadge } from "@/components/StatusBadge";
import { Database } from "@/integrations/supabase/types";
import { format } from "date-fns";

type StockAdjustment = Database["public"]["Tables"]["stock_adjustments"]["Row"];

const Adjustments = () => {
  const [adjustments, setAdjustments] = useState<StockAdjustment[]>([]);
  const [searchTerm, setSearchTerm] = useState("");

  useEffect(() => {
    fetchAdjustments();
  }, []);

  const fetchAdjustments = async () => {
    const { data, error } = await supabase
      .from("stock_adjustments")
      .select("*")
      .order("created_at", { ascending: false });

    if (error) {
      toast.error("Failed to load adjustments");
      return;
    }

    setAdjustments(data || []);
  };

  const filteredAdjustments = adjustments.filter((adjustment) =>
    adjustment.reference.toLowerCase().includes(searchTerm.toLowerCase())
  );

  return (
    <div className="space-y-6">
      <div className="flex justify-between items-center">
        <div>
          <h1 className="text-3xl font-bold tracking-tight">Stock Adjustments</h1>
          <p className="text-muted-foreground">Reconcile physical inventory counts</p>
        </div>
        <Button>
          <Plus className="w-4 h-4 mr-2" />
          New Adjustment
        </Button>
      </div>

      <div className="flex items-center gap-4">
        <div className="relative flex-1 max-w-sm">
          <Search className="absolute left-3 top-1/2 transform -translate-y-1/2 text-muted-foreground w-4 h-4" />
          <Input
            placeholder="Search by reference..."
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            className="pl-10"
          />
        </div>
      </div>

      <div className="border rounded-lg">
        <Table>
          <TableHeader>
            <TableRow>
              <TableHead>Reference</TableHead>
              <TableHead>Status</TableHead>
              <TableHead>Adjustment Date</TableHead>
              <TableHead>Reason</TableHead>
              <TableHead className="text-right">Actions</TableHead>
            </TableRow>
          </TableHeader>
          <TableBody>
            {filteredAdjustments.length === 0 ? (
              <TableRow>
                <TableCell colSpan={5} className="text-center text-muted-foreground">
                  No adjustments found
                </TableCell>
              </TableRow>
            ) : (
              filteredAdjustments.map((adjustment) => (
                <TableRow key={adjustment.id}>
                  <TableCell className="font-medium">{adjustment.reference}</TableCell>
                  <TableCell>
                    <StatusBadge status={adjustment.status} />
                  </TableCell>
                  <TableCell>
                    {format(new Date(adjustment.adjustment_date), "MMM dd, yyyy")}
                  </TableCell>
                  <TableCell>{adjustment.reason || "—"}</TableCell>
                  <TableCell className="text-right">
                    <Button variant="ghost" size="sm">
                      View
                    </Button>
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

export default Adjustments;
