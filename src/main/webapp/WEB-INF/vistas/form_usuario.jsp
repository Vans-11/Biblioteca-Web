<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="pe.com.biblioteca.model.Usuario" %>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); return;
    }
    Usuario u  = (Usuario) request.getAttribute("userEdit");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | <%= (u == null) ? "Nuevo Usuario" : "Editar Usuario" %></title>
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
                        <i class="fas fa-user-shield me-2 text-success"></i>
                        <%= (u == null) ? "Registrar Usuario" : "Editar Usuario" %>
                    </h2>
                    <p class="text-muted mb-0 small">Personal con acceso al sistema.</p>
                </div>
                <a href="<%= ctx %>/UsuarioServlet?action=listar" class="btn btn-outline-secondary">
                    <i class="fas fa-arrow-left me-1"></i> Volver
                </a>
            </div>

            <div class="bg-white p-4 rounded-4 shadow-sm" style="max-width:560px">
                <form action="<%= ctx %>/UsuarioServlet" method="POST">
                    <input type="hidden" name="action" value="insertar">
                    <% if (u != null) { %>
                    <input type="hidden" name="idUsuario" value="<%= u.getIdUsuario() %>">
                    <% } %>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">Nombre de Usuario</label>
                        <input type="text" name="txtUser" class="form-control"
                               value="<%= (u != null) ? u.getNombreUsuario() : "" %>" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label fw-semibold">Contraseña</label>
                        <input type="password" name="txtPass" class="form-control"
                               placeholder="<%= (u != null) ? "Dejar en blanco para no cambiar" : "****" %>">
                    </div>

                    <div class="mb-4">
                        <label class="form-label fw-semibold">Rol</label>
                        <select name="txtRol" class="form-select" required>
                            <option value="" disabled <%= (u == null) ? "selected" : "" %>>-- Seleccione un Rol --</option>
                            <option value="Administrador"
                                <%= (u != null && "Administrador".equals(u.getRol())) ? "selected" : "" %>>
                                Administrador (Acceso total)
                            </option>
                            <option value="Bibliotecario"
                                <%= (u != null && "Bibliotecario".equals(u.getRol())) ? "selected" : "" %>>
                                Bibliotecario (Gestión de libros/préstamos)
                            </option>
                            <option value="Asistente"
                                <%= (u != null && "Asistente".equals(u.getRol())) ? "selected" : "" %>>
                                Asistente (Solo préstamos)
                            </option>
                        </select>
                    </div>

                    <div class="d-flex justify-content-end gap-2 border-top pt-3">
                        <a href="<%= ctx %>/UsuarioServlet?action=listar" class="btn btn-secondary px-4">Cancelar</a>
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
