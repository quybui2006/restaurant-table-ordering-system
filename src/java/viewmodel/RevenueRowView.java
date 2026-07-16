package viewmodel;

import java.math.BigDecimal;

/**
 * RevenueRowView - a read-only display row for the Admin sales statistics page.
 *
 * Represents one bucket of paid revenue (a single day or a single month),
 * carrying the bucket label, how many invoices fell into it and the summed
 * revenue. Totals are computed in the servlet from OrderDetail, so the JSP only
 * has to render the values.
 */
public class RevenueRowView {

    private final String label;      // e.g. "2026-07-16" (day) or "2026-07" (month)
    private final int invoiceCount;
    private final BigDecimal revenue;

    public RevenueRowView(String label, int invoiceCount, BigDecimal revenue) {
        this.label = label;
        this.invoiceCount = invoiceCount;
        this.revenue = revenue;
    }

    public String getLabel() {
        return label;
    }

    public int getInvoiceCount() {
        return invoiceCount;
    }

    public BigDecimal getRevenue() {
        return revenue;
    }
}
