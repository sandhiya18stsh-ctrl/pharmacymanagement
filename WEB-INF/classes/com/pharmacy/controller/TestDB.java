package com.pharmacy.controller;

import com.pharmacy.util.DBConnection;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;

@WebServlet("/testdb")
public class TestDB extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html");
        PrintWriter out = response.getWriter();
        
        out.println("<html><body>");
        out.println("<h2>Database Connection Test</h2>");
        
        try {
            Connection conn = DBConnection.getConnection();
            if (conn != null) {
                out.println("<p style='color:green'>✅ Database connected successfully!</p>");
                
                // Test query
                String sql = "SELECT username, full_name, role FROM users WHERE username = 'admin'";
                PreparedStatement ps = conn.prepareStatement(sql);
                ResultSet rs = ps.executeQuery();
                
                if (rs.next()) {
                    out.println("<p>✅ Found admin user:</p>");
                    out.println("<ul>");
                    out.println("<li>Username: " + rs.getString("username") + "</li>");
                    out.println("<li>Full Name: " + rs.getString("full_name") + "</li>");
                    out.println("<li>Role: " + rs.getString("role") + "</li>");
                    out.println("</ul>");
                } else {
                    out.println("<p style='color:red'>❌ Admin user not found in database!</p>");
                }
                
                rs.close();
                ps.close();
                conn.close();
            } else {
                out.println("<p style='color:red'>❌ Database connection failed!</p>");
            }
        } catch (Exception e) {
            out.println("<p style='color:red'>❌ Error: " + e.getMessage() + "</p>");
            out.println("<pre>");
            e.printStackTrace(out);
            out.println("</pre>");
        }
        
        out.println("</body></html>");
    }
}