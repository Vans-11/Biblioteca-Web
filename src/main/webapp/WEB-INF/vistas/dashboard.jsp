<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="pe.com.biblioteca.model.Usuario, pe.com.biblioteca.model.DashboardStats" %>
<%
    // Se usa "usuario" para coincidir con tu LoginServlet
    Usuario _usuDash = (Usuario) session.getAttribute("usuario");
    if (_usuDash == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    DashboardStats stats = (DashboardStats) request.getAttribute("stats");
    String errorAcceso = (String) request.getAttribute("errorAcceso");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | Panel de Control</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
    <style>
        /* Fondo gris claro para el cuerpo, resaltando las cards blancas */
        body { background-color: #f8f9fa; }
        
        /* Estilo de Tarjetas Superiores (Fondo Blanco) */
        .stat-card-clean {
            background: #ffffff;
            border: none;
            border-radius: 20px;
            transition: all 0.3s ease;
        }
        .stat-card-clean:hover {
            transform: translateY(-5px);
            box-shadow: 0 10px 20px rgba(0,0,0,0.08) !important;
        }

        /* Contenedor de Iconos con bordes de colores suaves */
        .icon-circle {
            width: 60px;
            height: 60px;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 18px;
            margin: 0 auto 15px;
        }

        /* Botones Estilo Outline (como en tu imagen) */
        .btn-outline-custom {
            border-radius: 25px;
            font-weight: 600;
            padding: 8px 20px;
            transition: all 0.3s;
        }
        .btn-outline-info-custom { border: 2px solid #0dcaf0; color: #0dcaf0; }
        .btn-outline-info-custom:hover { background: #0dcaf0; color: white; }
        
        .btn-outline-success-custom { border: 2px solid #198754; color: #198754; }
        .btn-outline-success-custom:hover { background: #198754; color: white; }

        /* Badges estilizados */
        .badge-status {
            padding: 5px 12px;
            border-radius: 8px;
            font-weight: 500;
            font-size: 0.75rem;
        }
    </style>
</head>
<body>
<div class="container-fluid p-0">
    <div class="row g-0">

        <%@ include file="_sidebar.jspf" %>

        <main class="col-md-10 main-content">

            <% if (errorAcceso != null) { %>
            <div class="alert alert-warning alert-dismissible fade show border-0 shadow-sm" role="alert">
                <i class="fas fa-lock me-2"></i><%= errorAcceso %>
                <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
            </div>
            <% } %>

            <header class="d-flex justify-content-between align-items-center mb-4 bg-white p-4 shadow-sm rounded-4">
                <div>
                    <h2 class="fw-bold mb-0 text-dark">Bienvenido, <%= _usuDash.getNombreUsuario() %></h2>
                    <p class="text-muted mb-0">Resumen general del sistema de biblioteca.</p>
                </div>
                <div class="text-end">
                    <span class="badge bg-dark px-3 py-2 rounded-pill">Rol: <%= _usuDash.getRol() %></span>
                </div>
            </header>

            <!-- Fila de Tarjetas de Estadísticas -->
            <div class="row g-4 mb-4">
                <!-- Libros -->
                <div class="col-md-3">
                    <div class="card stat-card-clean shadow-sm p-4 text-center h-100">
                        <div class="icon-circle bg-primary bg-opacity-10">
                            <i class="fas fa-book text-primary fs-3"></i>
                        </div>
                        <h2 class="fw-bold mb-0"><%= stats != null ? stats.getTotalLibros() : 0 %></h2>
                        <p class="text-muted small mb-3">Libros en catálogo</p>
                        <div class="d-flex justify-content-center gap-1">
        				<a href="<%= request.getContextPath() %>/LibroServlet?accion=listar" 
                           class="btn btn-outline-custom btn-outline-primary btn-sm w-100">
                            Ver Libros
                        </a>
                        </div>
                    </div>
                </div>

                <!-- Socios -->
                <div class="col-md-3">
                    <div class="card stat-card-clean shadow-sm p-4 text-center h-100">
                        <div class="icon-circle bg-info bg-opacity-10">
                            <i class="fas fa-id-card text-info fs-3"></i>
                        </div>
                        <h2 class="fw-bold mb-0"><%= stats != null ? stats.getTotalSocios() : 0 %></h2>
                        <p class="text-muted small mb-3">Socios registrados</p>
                        <a href="<%= request.getContextPath() %>/SocioServlet?accion=listar" 
                           class="btn btn-outline-custom btn-outline-info-custom btn-sm w-100">
                            Ver Socios
                        </a>
                    </div>
                </div>

                <!-- Préstamos -->
                <div class="col-md-3">
                    <div class="card stat-card-clean shadow-sm p-4 text-center h-100">
                        <div class="icon-circle bg-warning bg-opacity-10">
                            <i class="fas fa-exchange-alt text-warning fs-3"></i>
                        </div>
                        <h2 class="fw-bold mb-0"><%= stats != null ? stats.getTotalPrestamos() : 0 %></h2>
                        <p class="text-muted small mb-3">Préstamos totales</p>
                        <div class="d-flex justify-content-center gap-1">
                         <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=listar" 
                           class="btn btn-outline-custom btn-outline-warning btn-sm w-100">
                            Ver Prestamos
                        </a>
                        </div>
                    </div>
                </div>

                <!-- Devoluciones -->
                <div class="col-md-3">
                    <div class="card stat-card-clean shadow-sm p-4 text-center h-100">
                        <div class="icon-circle bg-success bg-opacity-10">
                            <i class="fas fa-check-circle text-success fs-3"></i>
                        </div>
                        <h2 class="fw-bold mb-0"><%= stats != null ? stats.getPrestamosDevueltos() : 0 %></h2>
                        <p class="text-muted small mb-3">Devoluciones hechas</p>
                        <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=listar&estado=DEVUELTO" 
                           class="btn btn-outline-custom btn-outline-success-custom btn-sm w-100">
                            Ver reporte
                        </a>
                    </div>
                </div>
            </div>

            <!-- Fila Inferior (Accesos y Listas) -->
            <div class="row g-4">
                <div class="col-md-4">
                    <div class="card border-0 shadow-sm rounded-4 h-100">
                        <div class="card-body p-4">
                            <h6 class="fw-bold mb-3"><i class="fas fa-bolt me-2 text-warning"></i>Accesos Rápidos</h6>
                            <div class="d-grid gap-2">
                                <a href="<%= request.getContextPath() %>/LibroServlet?accion=listar" class="btn btn-light btn-sm text-start border"><i class="fas fa-book me-2"></i>Libros</a>
                                <a href="<%= request.getContextPath() %>/SocioServlet?accion=listar" class="btn btn-light btn-sm text-start border"><i class="fas fa-id-card me-2"></i>Socios</a>
                                <a href="<%= request.getContextPath() %>/UsuarioServlet?accion=listar" class="btn btn-light btn-sm text-start border"><i class="fas fa-user-shield me-2"></i>Usuarios</a>
                                <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=nuevo" class="btn btn-light btn-sm text-start border text-primary fw-bold"><i class="fas fa-plus me-2"></i>Nuevo Préstamo</a>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="col-md-4">
                    <div class="card border-0 shadow-sm rounded-4 h-100">
                        <div class="card-body p-4">
                            <h6 class="fw-bold mb-3"><i class="fas fa-star me-2 text-warning"></i>Más Prestados</h6>
                            <% if (stats != null && !stats.getTopLibros().isEmpty()) {
                               for (java.util.Map.Entry<String,Integer> e : stats.getTopLibros().entrySet()) { %>
                            <div class="d-flex justify-content-between align-items-center mb-2 border-bottom pb-1">
                                <span class="small text-truncate" style="max-width: 150px;"><%= e.getKey() %></span>
                                <span class="badge bg-primary rounded-pill"><%= e.getValue() %></span>
                            </div>
                            <% } } %>
                        </div>
                    </div>
                </div>

                <div class="col-md-4">
                    <div class="card border-0 shadow-sm rounded-4 h-100">
                        <div class="card-body p-4">
                            <h6 class="fw-bold mb-3"><i class="fas fa-tags me-2 text-info"></i>Categorías</h6>
                            <% if (stats != null && !stats.getLibrosPorCategoria().isEmpty()) {
                               for (java.util.Map.Entry<String,Integer> e : stats.getLibrosPorCategoria().entrySet()) { %>
                            <div class="d-flex justify-content-between align-items-center mb-2">
                                <span class="small text-muted"><%= e.getKey() %></span>
                                <span class="badge bg-secondary rounded-pill bg-opacity-25 text-dark"><%= e.getValue() %></span>
                            </div>
                            <% } } %>
                        </div>
                    </div>
                </div>
            </div>

        </main>
    </div>
</div>
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>