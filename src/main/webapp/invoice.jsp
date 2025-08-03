<%@ page import="com.biling.model.ShoppingCart" %>
<%@ page import="com.biling.model.Product" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    ShoppingCart cart = (ShoppingCart) session.getAttribute("cart");
    if (cart == null) {
        response.sendRedirect("index.jsp");
        return;
    }
    List<Product> items = cart.getItems();
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance();
%>
<html>
<head>
    <title>Your Invoice</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
</head>
<body>
    <div class="container invoice-container">
        <h1>Invoice</h1>
        <h3>Thank you for shopping with us!</h3>
        
        <table>
            <tr>
                <th>Product</th>
                <th>Price</th>
                <th>Qty</th>
                <th>Total</th>
            </tr>
            <% for (Product item : items) { %>
            <tr>
                <td><%= item.getName() %></td>
                <td><%= currencyFormatter.format(item.getPrice()) %></td>
                <td><%= item.getQuantity() %></td>
                <td><%= currencyFormatter.format(item.getPrice() * item.getQuantity()) %></td>
            </tr>
            <% } %>
        </table>
        
        <div class="totals">
            <p class="final-total"><strong>Total Due:</strong> <%= currencyFormatter.format(cart.calculateTotal()) %></p>
        </div>
        
        <a href="index.jsp" class="button">Start New Transaction</a>
    </div>
</body>
</html>