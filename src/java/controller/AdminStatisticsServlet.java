package controller;

import dao.FoodItemDAO;
import dao.InvoiceDAO;
import dao.OrderDAO;
import dao.OrderDetailDAO;
import dao.RestaurantTableDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import model.FoodItem;
import model.Invoice;
import model.OrderDetail;
import model.Orders;
import model.RestaurantTable;
import viewmodel.NameQtyView;
import viewmodel.RevenueRowView;

/**
 * AdminStatisticsServlet - sales statistics for the Admin module.
 *
 * URL: /admin/statistics
 *
 * Reports revenue by day and by month, the number of completed orders,
 * best-selling food items, and how many tables are active (Occupied) versus
 * available. All figures are derived from the existing DAOs; because the schema
 * stores no totals, revenue and quantities are aggregated in Java from
 * OrderDetail over invoiced (paid) orders. Protected by AuthFilter (Admin role).
 */
@WebServlet(name = "AdminStatisticsServlet", urlPatterns = {"/admin/statistics"})
public class AdminStatisticsServlet extends AdminBaseServlet {

    private final InvoiceDAO invoiceDAO = new InvoiceDAO();
    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderDetailDAO orderDetailDAO = new OrderDetailDAO();
    private final FoodItemDAO foodDAO = new FoodItemDAO();
    private final RestaurantTableDAO tableDAO = new RestaurantTableDAO();

    private static final int TOP_SELLERS = 10;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Invoice> invoices = invoiceDAO.getInvoices();

        // Revenue by day and by month (TreeMap keeps labels in order).
        SimpleDateFormat dayFmt = new SimpleDateFormat("yyyy-MM-dd");
        SimpleDateFormat monthFmt = new SimpleDateFormat("yyyy-MM");
        Map<String, RevenueBucket> byDay = new TreeMap<>();
        Map<String, RevenueBucket> byMonth = new TreeMap<>();

        for (Invoice inv : invoices) {
            BigDecimal total = orderTotal(inv.getOrderId(), orderDetailDAO);
            if (inv.getCreatedAt() != null) {
                addTo(byDay, dayFmt.format(inv.getCreatedAt()), total);
                addTo(byMonth, monthFmt.format(inv.getCreatedAt()), total);
            }
        }
        request.setAttribute("revenueByDay", toRows(byDay));
        request.setAttribute("revenueByMonth", toRows(byMonth));

        // Best-selling food items (by quantity sold on paid orders).
        request.setAttribute("bestSellers", bestSellers(invoices));

        // Completed orders.
        int completed = 0;
        for (Orders o : orderDAO.getAllOrders()) {
            if ("Completed".equals(o.getStatus())) {
                completed++;
            }
        }
        request.setAttribute("completedOrders", completed);

        // Active (Occupied) vs available tables.
        int active = 0;
        int available = 0;
        for (RestaurantTable t : tableDAO.getAllTables()) {
            if ("Occupied".equals(t.getStatus())) {
                active++;
            } else if ("Available".equals(t.getStatus())) {
                available++;
            }
        }
        request.setAttribute("activeTables", active);
        request.setAttribute("availableTables", available);

        request.getRequestDispatcher("/WEB-INF/views/admin/statistics.jsp")
                .forward(request, response);
    }

    /** Add an invoice's total into the revenue bucket for a label. */
    private void addTo(Map<String, RevenueBucket> map, String label, BigDecimal total) {
        RevenueBucket bucket = map.get(label);
        if (bucket == null) {
            bucket = new RevenueBucket();
            map.put(label, bucket);
        }
        bucket.count++;
        bucket.revenue = bucket.revenue.add(total);
    }

    /** Convert buckets to display rows, most recent label first. */
    private List<RevenueRowView> toRows(Map<String, RevenueBucket> map) {
        List<RevenueRowView> rows = new ArrayList<>();
        // TreeMap is ascending; descendingMap gives most-recent-first.
        for (Map.Entry<String, RevenueBucket> e : ((TreeMap<String, RevenueBucket>) map).descendingMap().entrySet()) {
            rows.add(new RevenueRowView(e.getKey(), e.getValue().count, e.getValue().revenue));
        }
        return rows;
    }

    /** Aggregate quantity sold per food over paid orders, top N by quantity. */
    private List<NameQtyView> bestSellers(List<Invoice> invoices) {
        Map<Integer, Integer> qtyByFood = new LinkedHashMap<>();
        for (Invoice inv : invoices) {
            for (OrderDetail d : orderDetailDAO.getOrderDetails(inv.getOrderId())) {
                qtyByFood.merge(d.getFoodId(), d.getQuantity(), Integer::sum);
            }
        }

        List<NameQtyView> sellers = new ArrayList<>();
        for (Map.Entry<Integer, Integer> e : qtyByFood.entrySet()) {
            FoodItem food = foodDAO.getFoodById(e.getKey());
            String name = (food != null) ? food.getFoodName() : ("#" + e.getKey());
            sellers.add(new NameQtyView(name, e.getValue()));
        }
        sellers.sort(Comparator.comparingInt(NameQtyView::getQuantity).reversed());

        return sellers.size() > TOP_SELLERS ? sellers.subList(0, TOP_SELLERS) : sellers;
    }

    /** Mutable accumulator for one revenue bucket (a day or a month). */
    private static class RevenueBucket {
        int count = 0;
        BigDecimal revenue = BigDecimal.ZERO;
    }
}
