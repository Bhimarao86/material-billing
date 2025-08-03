<%@ page import="com.biling.model.ShoppingCart" %>
<%@ page import="com.biling.model.Product" %>
<%@ page import="java.util.List" %>
<%@ page import="java.text.NumberFormat" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    ShoppingCart cart = (ShoppingCart) session.getAttribute("cart");
    if (cart == null) {
        cart = new ShoppingCart();
        session.setAttribute("cart", cart);
    }
    List<Product> items = cart.getItems();
    NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance();
%>
<html>
<head>
    <title> Billing System</title>
    <link rel="stylesheet" type="text/css" href="css/style.css">
</head>
<body>
    <div class="container">
        <h1>Billing Section</h1>

        <div class="card">
            <h2>1. Add Item to Cart</h2>
            <form action="cart" method="post">
                <input type="hidden" name="action" value="add">
                <input type="text" name="name" placeholder="Product Name" required>
                <input type="number" name="price" placeholder="Price" step="0.01" min="0" required>
                <input type="number" name="quantity" placeholder="Quantity" min="1" required>
                <button type="submit">Add Item</button>
            </form>
        </div>

        <div class="card">
            <h2>2. View Cart</h2>
            <% if (items.isEmpty()) { %>
                <p>Your cart is empty.</p>
            <% } else { %>
                <table>
                    <tr>
                        <th>#</th>
                        <th>Product</th>
                        <th>Price</th>
                        <th>Qty</th>
                        <th>Subtotal</th>
                        <th>Action</th>
                    </tr>
                    <% for (int i = 0; i < items.size(); i++) {
                        Product item = items.get(i);
                    %>
                    <tr>
                        <td><%= i + 1 %></td>
                        <td><%= item.getName() %></td>
                        <td><%= currencyFormatter.format(item.getPrice()) %></td>
                        <td><%= item.getQuantity() %></td>
                        <td><%= currencyFormatter.format(item.getPrice() * item.getQuantity()) %></td>
                        <td>
                            <form action="cart" method="post" style="display:inline;">
                                <input type="hidden" name="action" value="remove">
                                <input type="hidden" name="index" value="<%= i %>">
                                <button type="submit" class="remove-btn">Remove</button>
                            </form>
                        </td>
                    </tr>
                    <% } %>
                </table>
                <div class="totals">
                    <p class="final-total"><strong>Total:</strong> <%= currencyFormatter.format(cart.calculateTotal()) %></p>
                </div>
            <% } %>
        </div>

        <% if (!items.isEmpty()) { %>
        <div class="card">
            <h2>3. Generate/Download Invoice</h2>
            <a href="cart?action=generateInvoice" class="button">Generate Invoice</a>
            <a href="cart?action=downloadInvoice" class="button">Download Invoice</a>
            <p><small>(Note: Generating or downloading an invoice will clear the cart.)</small></p>
        </div>
        <% } %>
    </div>
</body>
</html>