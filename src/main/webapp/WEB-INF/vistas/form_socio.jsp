<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="pe.com.biblioteca.model.Socio" %>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); return;
    }
    Socio s  = (Socio) request.getAttribute("socio");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | <%= (s == null) ? "Nuevo Socio" : "Editar Socio" %></title>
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
                        <i class="fas fa-id-card me-2 text-info"></i>
                        <%= (s == null) ? "Registrar Socio" : "Editar Datos del Socio" %>
                    </h2>
                    <p class="text-muted mb-0 small">Complete todos los campos requeridos.</p>
                </div>
                <a href="<%= ctx %>/SocioServlet?accion=listar" class="btn btn-outline-secondary">
                    <i class="fas fa-arrow-left me-1"></i> Volver
                </a>
            </div>

            <div class="bg-white p-4 rounded-4 shadow-sm" style="max-width:720px">
                <form action="<%= ctx %>/SocioServlet" method="POST">
                    <input type="hidden" name="accion" value="guardar">
                    <% if (s != null) { %>
                    <input type="hidden" name="txtIdSocio" value="<%= s.getIdSocio() %>">
                    <% } %>

                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Nombres</label>
                            <input type="text" name="txtNombres" class="form-control"
                                   value="<%= (s != null) ? s.getNombres() : "" %>" required>
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Apellidos</label>
                            <input type="text" name="txtApellidos" class="form-control"
                                   value="<%= (s != null) ? s.getApellidos() : "" %>" required>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">DNI</label>
                            <input type="text" name="txtDni" class="form-control" maxlength="8"
                                   value="<%= (s != null) ? s.getDni() : "" %>" required>
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Teléfono</label>
                            <input type="text" name="txtTelefono" class="form-control"
                                   value="<%= (s != null && s.getTelefono() != null) ? s.getTelefono() : "" %>">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Correo Electrónico</label>
                            <input type="email" name="txtCorreo" class="form-control"
                                   value="<%= (s != null && s.getCorreo() != null) ? s.getCorreo() : "" %>">
                        </div>
                    </div>

                    <div class="mb-4">
                        <label class="form-label fw-semibold">Dirección Domiciliaria</label>
                        <textarea name="txtDireccion" class="form-control" rows="2"><%= (s != null && s.getDireccion() != null) ? s.getDireccion() : "" %></textarea>
                    </div>

                    <div class="d-flex justify-content-end gap-2 border-top pt-3">
                        <a href="<%= ctx %>/SocioServlet?accion=listar" class="btn btn-secondary px-4">Cancelar</a>
                        <button type="submit" class="btn btn-success px-4">
                            <i class="fas fa-save me-1"></i>
                            <%= (s == null) ? "Guardar Socio" : "Actualizar Información" %>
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
