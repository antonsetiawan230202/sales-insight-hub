import { fmtIdrCompact, fmtInt, fmtPct } from "@/lib/format";
import type { QuotationRow } from "@/lib/parse-quotations";
import type { EiRow } from "@/lib/parse-ei-report";
import { TrendingUp, Trophy, Timer, Circle as XCircle, Coins, ChartLine as LineChart } from "lucide-react";
import type { LucideIcon } from "lucide-react";
import { cn } from "@/lib/utils";
import { idrOnly } from "@/lib/financial-utils";

function Kpi({
  label,
  value,
  sub,
  icon: Icon,
  tone = "default",
}: {
  label: string;
  value: string;
  sub?: string;
  icon: LucideIcon;
  tone?: "default" | "success" | "warning" | "danger";
}) {
  const toneClass =
    tone === "success"
      ? "text-emerald-600 dark:text-emerald-400 bg-emerald-500/10"
      : tone === "warning"
        ? "text-amber-600 dark:text-amber-400 bg-amber-500/10"
        : tone === "danger"
          ? "text-red-600 dark:text-red-400 bg-red-500/10"
          : "text-primary bg-primary/10";
  return (
    <div className="rounded-xl border bg-card p-4">
      <div className="flex items-start justify-between gap-3">
        <div className="min-w-0">
          <p className="text-xs font-medium uppercase tracking-wide text-muted-foreground">
            {label}
          </p>
          <p className="mt-1.5 text-2xl font-semibold tabular-nums text-foreground">
            {value}
          </p>
          {sub && (
            <p className="mt-1 text-xs text-muted-foreground truncate">{sub}</p>
          )}
        </div>
        <div className={cn("flex h-9 w-9 shrink-0 items-center justify-center rounded-lg", toneClass)}>
          <Icon className="h-4.5 w-4.5" />
        </div>
      </div>
    </div>
  );
}

export function KpiCards({
  quotations,
  ei,
}: {
  quotations: QuotationRow[];
  ei: EiRow[];
}) {
  // Only IDR quotations (rows with idr > 0)
  const idrQuotes = quotations.filter((q) => q.idr > 0 || q.actualIdr > 0);
  const total = idrQuotes.length;
  const won = idrQuotes.filter((q) => q.status === "Won");
  const active = idrQuotes.filter((q) => q.status === "Active");
  const lost = idrQuotes.filter((q) => q.status === "Lost");
  const sum = (rs: QuotationRow[], key: "idr" | "actualIdr" = "idr") =>
    rs.reduce((a, r) => a + (r[key] || 0), 0);
  const winRate = total > 0 ? won.length / total : 0;
  const weightedPipeline = active.reduce((a, r) => a + r.idr * r.probability, 0);

  // EI: IDR only
  const idrEi = idrOnly(ei);
  const ytdBilled = idrEi
    .filter((r) => r.invoiceDate)
    .reduce((a, r) => a + r.billedExcl, 0);

  return (
    <div className="grid grid-cols-2 gap-3 md:grid-cols-3 xl:grid-cols-7">
      <Kpi
        label="Total quotes"
        value={fmtInt(total)}
        sub={fmtIdrCompact(sum(idrQuotes))}
        icon={TrendingUp}
      />
      <Kpi
        label="Won"
        value={fmtInt(won.length)}
        sub={fmtIdrCompact(sum(won, "actualIdr") || sum(won))}
        icon={Trophy}
        tone="success"
      />
      <Kpi
        label="Active"
        value={fmtInt(active.length)}
        sub={fmtIdrCompact(sum(active))}
        icon={Timer}
        tone="warning"
      />
      <Kpi
        label="Lost"
        value={fmtInt(lost.length)}
        sub={fmtIdrCompact(sum(lost))}
        icon={XCircle}
        tone="danger"
      />
      <Kpi
        label="Win rate"
        value={fmtPct(winRate, 0)}
        sub={`${won.length} won / ${total} total`}
        icon={TrendingUp}
      />
      <Kpi
        label="Weighted pipeline"
        value={fmtIdrCompact(weightedPipeline)}
        sub="Active × Probability"
        icon={Coins}
      />
      <Kpi
        label="YTD billed (IDR)"
        value={fmtIdrCompact(ytdBilled)}
        sub="From EI report, excl. tax"
        icon={LineChart}
        tone="success"
      />
    </div>
  );
}
