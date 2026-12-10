<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | Iniciar Sesi&oacute;n</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="css/estilos.css">
</head>
<body class="d-flex align-items-center py-4 bg-light" style="min-height: 100vh;">

<div class="container">
    <div class="row justify-content-center">
        <div class="col-md-4">
            <div class="card shadow-lg border-0 p-4">
                <div class="text-center mb-4">
                    <div class="icon-lg text-primary" style="font-size: 3rem;">
                        <i class="fas fa-book-reader"></i>
                    </div>
                    <h3 class="fw-bold text-dark">BiblioTech</h3>
                    <p class="text-muted">Ingresa tus credenciales</p>
                </div>

                <% String error = request.getParameter("error"); %>
                <% if ("1".equals(error)) { %>
                <div class="alert alert-danger small text-center mb-3">
                    Usuario o contrase&ntilde;a incorrectos.
                </div>
                <% } %>

                <form method="post" action="<%= request.getContextPath() %>/UsuarioServlet">
                    <input type="hidden" name="action" value="login">
                    <div class="mb-3">
                        <label class="form-label fw-bold small">USUARIO</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0"><i class="fas fa-user text-muted"></i></span>
                            <input type="text" name="usuario" class="form-control border-start-0" placeholder="Ej: admin" required autofocus>
                        </div>
                    </div>
                    <div class="mb-4">
                        <label class="form-label fw-bold small">CONTRASE&Ntilde;A</label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0"><i class="fas fa-lock text-muted"></i></span>
                            <input type="password" name="password" class="form-control border-start-0" placeholder="&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;&#8226;" required>
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary w-100 py-2 fw-bold shadow-sm">
                        INGRESAR <i class="fas fa-sign-in-alt ms-2"></i>
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>

</body>
</html>