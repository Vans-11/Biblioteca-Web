<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, pe.com.biblioteca.model.DetallePrestamo" %>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); return;
    }
    List<DetallePrestamo> detalles = (List<DetallePrestamo>) request.getAttribute("listaDetalles");
    int idPrestamo = (Integer) request.getAttribute("idPrestamo");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | Detalle Préstamo #<%= idPrestamo %></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
</head>
<body>
<div class="container-fluid p-0">
    <div class="row g-0">
        <%@ include file="_sidebar.jspf" %>
        <main class="col-md-10 main-content">
            <div class="d-flex justify-content-between align-items-center mb-4 bg-white p-4 shadow-sm rounded-4">
                <div>
                    <h2 class="fw-bold mb-0">
                        <i class="fas fa-file-alt me-2 text-warning"></i>Detalle del Préstamo #<%= idPrestamo %>
                    </h2>
                </div>
                <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=listar" class="btn btn-outline-secondary">
                    <i class="fas fa-arrow-left me-1"></i> Volver
                </a>
            </div>
            <div class="bg-white p-4 rounded-4 shadow-sm">
                <table class="table table-bordered table-hover align-middle">
                    <thead class="table-dark">
                        <tr>
                            <th>#</th><th>Título</th><th>Autor</th><th class="text-center">Cantidad</th>
                        </tr>
                    </thead>
                    <tbody>
                    <% if (detalles != null && !detalles.isEmpty()) {
                        int n = 1;
                        for (DetallePrestamo d : detalles) { %>
                        <tr>
                            <td><%= n++ %></td>
                            <td class="fw-semibold"><%= d.getTituloLibro() != null ? d.getTituloLibro() : "—" %></td>
                            <td><%= d.getAutorLibro() != null ? d.getAutorLibro() : "—" %></td>
                            <td class="text-center fw-bold"><%= d.getCantidad() %></td>
                        </tr>
                    <% } } else { %>
                        <tr><td colspan="4" class="text-center text-muted py-4">Sin libros registrados.</td></tr>
                    <% } %>
                    </tbody>
                </table>
            </div>
        </main>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
