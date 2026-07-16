package controller;

import dao.FoodItemDAO;
import dao.OrderDAO;
import dao.OrderDetailDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import model.FoodItem;
import model.OrderDetail;
import model.Orders;
import model.RestaurantTable;
import viewmodel.OrderLineView;

/**
 * OrderStatusServlet - shows the current active order for the customer's table:
 * its status, line items and computed total.
 *
 * URL: /order/status
 *
 * If the table has no active order (nothing submitted yet, or it was completed),
 * a friendly "no active order" state is shown. Requires a table context.
 */
@WebServlet(name = "OrderStatusServlet", urlPatterns = {"/order/status"})
public class OrderStatusServlet extends CustomerBaseServlet {

    private final OrderDAO orderDAO = new OrderDAO();
    private final OrderDetailDAO orderDetailDAO = new OrderDetailDAO();
    private final FoodItemDAO foodDAO = new FoodItemDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        RestaurantTable table = requireTable(request, response);
        if (table == null) {
            return;
        }

        Orders order = orderDAO.getActiveOrderByTable(table.getTableId());

        if (order != null) {
            List<OrderLineView> lines = new ArrayList<>();
            BigDecimal total = BigDecimal.ZERO;

            for (OrderDetail detail : orderDetailDAO.getOrderDetails(order.getOrderId())) {
                FoodItem food = foodDAO.getFoodById(detail.getFoodId());
                String name = (food != null) ? food.getFoodName() : ("#" + detail.getFoodId());
                OrderLineView line =
                        new OrderLineView(name, detail.getUnitPrice(), detail.getQuantity());
                lines.add(line);
                total = total.add(line.getLineTotal());
            }

            request.setAttribute("order", order);
            request.setAttribute("lines", lines);
            request.setAttribute("total", total);
        }

        request.getRequestDispatcher("/WEB-INF/views/customer/status.jsp")
                .forward(request, response);
    }
}
