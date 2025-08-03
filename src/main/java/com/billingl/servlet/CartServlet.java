package com.billingl.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.io.PrintWriter;
import java.text.NumberFormat;

import com.biling.model.Product;
import com.biling.model.ShoppingCart;

@WebServlet("/cart")
public class CartServlet extends HttpServlet {
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession();

        ShoppingCart cart = (ShoppingCart) session.getAttribute("cart");
        if (cart == null) {
            cart = new ShoppingCart();
            session.setAttribute("cart", cart);
        }

        if ("add".equals(action)) {
            String name = request.getParameter("name");
            double price = Double.parseDouble(request.getParameter("price"));
            int quantity = Integer.parseInt(request.getParameter("quantity"));
            cart.addItem(new Product(name, price, quantity));
        } else if ("remove".equals(action)) {
            int index = Integer.parseInt(request.getParameter("index"));
            cart.removeItem(index);
        }

        response.sendRedirect("index.jsp");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String action = request.getParameter("action");
        HttpSession session = request.getSession(false);
        
        if (session == null || session.getAttribute("cart") == null) {
            response.sendRedirect("index.jsp");
            return;
        }

        ShoppingCart cart = (ShoppingCart) session.getAttribute("cart");

        if ("generateInvoice".equals(action)) {
            request.getRequestDispatcher("/invoice.jsp").forward(request, response);
            cart.clearCart(); 
        } else if ("downloadInvoice".equals(action)) {
            generateAndDownloadInvoice(response, cart);
            cart.clearCart();
        } else {
            response.sendRedirect("index.jsp");
        }
    }

    private void generateAndDownloadInvoice(HttpServletResponse response, ShoppingCart cart) throws IOException {
        response.setContentType("text/plain");
        response.setHeader("Content-Disposition", "attachment; filename=\"invoice.txt\"");

        PrintWriter out = response.getWriter();
        NumberFormat currencyFormatter = NumberFormat.getCurrencyInstance();

        out.println("------ Bill Generated------");
        out.println("--------------------------------------------------");
        out.printf("%-20s %10s %5s %15s\n", "Product", "Price", "Qty", "Total");
        out.println("--------------------------------------------------");
        for (Product item : cart.getItems()) {
            out.printf("%-20s %10s %5d %15s\n", 
                item.getName(), 
                currencyFormatter.format(item.getPrice()), 
                item.getQuantity(), 
                currencyFormatter.format(item.getPrice() * item.getQuantity()));
        }
        out.println("--------------------------------------------------");
        out.printf("Total: %s\n", currencyFormatter.format(cart.calculateTotal()));
        out.println("--------------------------------------------------");
        out.println("Thank you for your purchase!");
        
        out.flush();
        out.close();
    }
}