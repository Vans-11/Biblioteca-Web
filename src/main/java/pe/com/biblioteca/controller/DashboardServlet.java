package pe.com.biblioteca.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.com.biblioteca.daoImlp.DashboardDaoImpl;
import pe.com.biblioteca.model.DashboardStats;
import java.io.IOException;

@WebServlet("/DashboardServlet")
public class DashboardServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("usuario") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String error = request.getParameter("error");
        if ("acceso".equals(error)) {
            request.setAttribute("errorAcceso", "No tiene permisos para acceder a esa secci\u00f3n.");
        }

        DashboardStats stats = new DashboardDaoImpl().obtenerEstadisticas();
        request.setAttribute("stats", stats);

        request.getRequestDispatcher("/WEB-INF/vistas/dashboard.jsp").forward(request, response);
    }
}
