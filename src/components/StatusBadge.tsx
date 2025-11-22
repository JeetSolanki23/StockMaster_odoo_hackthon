import { Badge } from "@/components/ui/badge";
import { Database } from "@/integrations/supabase/types";

type DocumentStatus = Database["public"]["Enums"]["document_status"];

interface StatusBadgeProps {
  status: DocumentStatus;
}

const statusConfig: Record<DocumentStatus, { label: string; className: string }> = {
  draft: { label: "Draft", className: "bg-status-draft text-foreground" },
  waiting: { label: "Waiting", className: "bg-status-waiting text-warning-foreground" },
  ready: { label: "Ready", className: "bg-status-ready text-info-foreground" },
  done: { label: "Done", className: "bg-status-done text-success-foreground" },
  canceled: { label: "Canceled", className: "bg-status-canceled text-foreground" },
};

export const StatusBadge = ({ status }: StatusBadgeProps) => {
  const config = statusConfig[status];
  
  return (
    <Badge className={config.className}>
      {config.label}
    </Badge>
  );
};
