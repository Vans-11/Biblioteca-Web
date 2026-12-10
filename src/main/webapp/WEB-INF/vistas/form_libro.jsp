<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="pe.com.biblioteca.model.Libro, pe.com.biblioteca.model.Categoria, java.util.List" %>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); return;
    }
    Libro l = (Libro) request.getAttribute("libro");
    List<Categoria> listaCategorias = (List<Categoria>) request.getAttribute("listaCategorias");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | <%= (l == null) ? "Nuevo Libro" : "Editar Libro" %></title>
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
                        <i class="fas fa-book me-2 text-success"></i>
                        <%= (l == null) ? "Registrar Nuevo Libro" : "Editar Libro" %>
                    </h2>
                    <p class="text-muted mb-0 small">Complete todos los campos requeridos.</p>
                </div>
                <a href="<%= ctx %>/LibroServlet?accion=listar" class="btn btn-outline-secondary">
                    <i class="fas fa-arrow-left me-1"></i> Volver
                </a>
            </div>

            <div class="bg-white p-4 rounded-4 shadow-sm" style="max-width:720px">
                <form action="<%= ctx %>/LibroServlet" method="POST">
                    <input type="hidden" name="accion" value="guardar">
                    <input type="hidden" name="txtId" value="<%= (l != null) ? l.getIdLibro() : "" %>">

                    <div class="mb-3">
                        <label class="form-label fw-semibold">Título del Libro</label>
                        <input type="text" name="txtTitulo" class="form-control"
                               value="<%= (l != null) ? l.getTitulo() : "" %>" required>
                    </div>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Autor</label>
                            <input type="text" name="txtAutor" class="form-control"
                                   value="<%= (l != null) ? l.getAutor() : "" %>" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">ISBN</label>
                            <input type="text" name="txtIsbn" class="form-control"
                                   value="<%= (l != null) ? l.getIsbn() : "" %>">
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Año</label>
                            <input type="number" name="txtAnio" class="form-control"
                                   value="<%= (l != null && l.getAnioPublicacion() != 0) ? l.getAnioPublicacion() : "" %>" required>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Stock</label>
                            <input type="number" name="txtStock" class="form-control"
                                   value="<%= (l != null) ? l.getStock() : "" %>" required>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Categoría</label>
                            <select name="cboCategoria" class="form-select" required>
                                <option value="" disabled <%= (l == null) ? "selected" : "" %>>-- Seleccione --</option>
                                <% if (listaCategorias != null) { for (Categoria cat : listaCategorias) { %>
                                <option value="<%= cat.getIdCategoria() %>"
                                    <%= (l != null && l.getCategoria().getIdCategoria() == cat.getIdCategoria()) ? "selected" : "" %>>
                                    <%= cat.getNombreCategoria() %>
                                </option>
                                <% } } %>
                            </select>
                        </div>
                    </div>

                    <div class="d-flex justify-content-end gap-2 mt-3 border-top pt-3">
                        <a href="<%= ctx %>/LibroServlet?accion=listar" class="btn btn-secondary px-4">Cancelar</a>
                        <button type="submit" class="btn btn-success px-4">
                            <i class="fas fa-save me-1"></i>Guardar Cambios
                        </button>
                    </div>
                </form>
            </div>
        </main>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>
