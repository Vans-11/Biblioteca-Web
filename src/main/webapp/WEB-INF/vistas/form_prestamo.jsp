<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, pe.com.biblioteca.model.Socio, pe.com.biblioteca.model.Libro" %>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); return;
    }
    List<Socio> socios = (List<Socio>) request.getAttribute("listaSocios");
    List<Libro> libros = (List<Libro>) request.getAttribute("listaLibros");
    String error = request.getParameter("error");
    java.time.LocalDate hoy      = java.time.LocalDate.now();
    java.time.LocalDate sugerida = hoy.plusDays(15);
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | Nuevo Préstamo</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
    <style>
        .libro-row td { vertical-align: middle; }
        #tblLibros thead th { background-color: #1a1d20; color: #fff; font-size: .85rem; }
        .step-label { font-size: .7rem; text-transform: uppercase; letter-spacing: .08em; color: #6c757d; }
        .step-title { font-size: 1rem; font-weight: 600; }
    </style>
</head>
<body>
<div class="container-fluid p-0">
    <div class="row g-0">

        <%@ include file="_sidebar.jspf" %>

        <main class="col-md-10 main-content">

            <div class="d-flex justify-content-between align-items-center mb-4 bg-white p-4 shadow-sm rounded-4">
                <div>
                    <h2 class="fw-bold mb-0"><i class="fas fa-plus-circle me-2 text-warning"></i>Nuevo Préstamo</h2>
                    <p class="text-muted mb-0 small">Registra la salida de uno o más libros para un socio.</p>
                </div>
                <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=listar"
                   class="btn btn-outline-secondary">
                    <i class="fas fa-arrow-left me-1"></i> Volver
                </a>
            </div>

            <% if ("sinlibros".equals(error)) { %>
            <div class="alert alert-warning"><i class="fas fa-exclamation-triangle me-2"></i>Debes agregar al menos un libro al préstamo.</div>
            <% } else if ("true".equals(error)) { %>
            <div class="alert alert-danger"><i class="fas fa-times-circle me-2"></i>Ocurrió un error al registrar el préstamo. Inténtalo nuevamente.</div>
            <% } %>

            <form action="<%= request.getContextPath() %>/PrestamoServlet" method="POST" id="frmPrestamo">
                <input type="hidden" name="accion" value="guardar">

                <div class="row g-4">

<div class="col-md-6">
                        <div class="card shadow-sm border-0 h-100">
                            <div class="card-body">
                                <p class="step-label mb-0">Paso 1</p>
                                <p class="step-title mb-3"><i class="fas fa-user-check me-2 text-info"></i>Seleccionar Socio</p>

                                <label class="form-label fw-semibold">Buscar socio por nombre o DNI</label>
                                <input type="text" id="txtFiltroSocio" class="form-control mb-2"
                                       placeholder="Escriba para filtrar..." oninput="filtrarSocios()">

                                <select name="cboSocio" id="cboSocio" class="form-select" size="8" required
                                        onchange="mostrarInfoSocio(this)">
                                    <% if (socios != null) { for (Socio s : socios) { %>
                                    <option value="<%= s.getIdSocio() %>"
                                            data-nombres="<%= s.getNombres() %> <%= s.getApellidos() %>"
                                            data-dni="<%= s.getDni() %>"
                                            data-telefono="<%= s.getTelefono() != null ? s.getTelefono() : "" %>"
                                            data-correo="<%= s.getCorreo() != null ? s.getCorreo() : "" %>">
                                        <%= s.getDni() %> — <%= s.getNombres() %> <%= s.getApellidos() %>
                                    </option>
                                    <% } } %>
                                </select>

                                <div id="infoSocio" class="mt-3 p-3 bg-light rounded d-none">
                                    <p class="mb-1 small"><strong>Nombre:</strong> <span id="socioNombre"></span></p>
                                    <p class="mb-1 small"><strong>DNI:</strong> <span id="socioDni"></span></p>
                                    <p class="mb-1 small"><strong>Tel.:</strong> <span id="socioTel"></span></p>
                                    <p class="mb-0 small"><strong>Correo:</strong> <span id="socioCorreo"></span></p>
                                </div>
                            </div>
                        </div>
                    </div>

<div class="col-md-6 d-flex flex-column gap-4">

                        <div class="card shadow-sm border-0">
                            <div class="card-body">
                                <p class="step-label mb-0">Paso 2</p>
                                <p class="step-title mb-3"><i class="fas fa-calendar-alt me-2 text-warning"></i>Fecha de Devolución</p>
                                <label class="form-label fw-semibold">Fecha estimada de devolución</label>
                                <input type="date" name="txtFechaDevolucion" id="txtFechaDevolucion"
                                       class="form-control"
                                       min="<%= hoy.plusDays(1) %>"
                                       value="<%= sugerida %>" required>
                                <div class="form-text">Se sugieren 15 días desde hoy.</div>
                            </div>
                        </div>

                        <div class="card shadow-sm border-0 flex-grow-1">
                            <div class="card-body">
                                <p class="step-label mb-0">Paso 3</p>
                                <p class="step-title mb-3"><i class="fas fa-book-open me-2 text-success"></i>Agregar Libros</p>

                                <div class="input-group mb-3">
                                    <select id="cboLibro" class="form-select">
                                        <% if (libros != null) { for (Libro lb : libros) { %>
                                        <option value="<%= lb.getIdLibro() %>"
                                                data-titulo="<%= lb.getTitulo() %>"
                                                data-autor="<%= lb.getAutor() %>"
                                                data-stock="<%= lb.getStock() %>">
                                            <%= lb.getTitulo() %> (<%= lb.getAutor() %>) — Stock: <%= lb.getStock() %>
                                        </option>
                                        <% } } %>
                                    </select>
                                    <input type="number" id="txtCantidad" class="form-control"
                                           style="max-width:80px" value="1" min="1">
                                    <button type="button" class="btn btn-success" onclick="agregarLibro()">
                                        <i class="fas fa-plus"></i>
                                    </button>
                                </div>

                                <div class="table-responsive" style="max-height:200px; overflow-y:auto">
                                    <table class="table table-sm table-bordered mb-0" id="tblLibros">
                                        <thead>
                                            <tr>
                                                <th>Título</th><th>Autor</th>
                                                <th class="text-center">Cant.</th>
                                                <th class="text-center">Quitar</th>
                                            </tr>
                                        </thead>
                                        <tbody id="tbodyLibros">
                                            <tr id="trVacio">
                                                <td colspan="4" class="text-center text-muted fst-italic">
                                                    Sin libros agregados
                                                </td>
                                            </tr>
                                        </tbody>
                                    </table>
                                </div>
                                <div id="hiddenInputs"></div>
                            </div>
                        </div>

                    </div>
                </div>

                <div class="d-flex justify-content-end gap-3 mt-4">
                    <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=listar"
                       class="btn btn-secondary px-4">Cancelar</a>
                    <button type="submit" class="btn btn-warning px-5 fw-bold"
                            onclick="return validarForm()">
                        <i class="fas fa-save me-2"></i>Registrar Préstamo
                    </button>
                </div>

            </form>
        </main>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script>
var allSocioOptions = Array.from(document.querySelectorAll('#cboSocio option'));

function filtrarSocios() {
    var q   = document.getElementById('txtFiltroSocio').value.toLowerCase();
    var sel = document.getElementById('cboSocio');
    sel.innerHTML = '';
    allSocioOptions
        .filter(function (o) { return o.textContent.toLowerCase().indexOf(q) >= 0; })
        .forEach(function (o) { sel.appendChild(o.cloneNode(true)); });
}

function mostrarInfoSocio(sel) {
    var opt = sel.options[sel.selectedIndex];
    if (!opt) return;
    document.getElementById('socioNombre').textContent = opt.dataset.nombres  || '—';
    document.getElementById('socioDni').textContent    = opt.dataset.dni      || '—';
    document.getElementById('socioTel').textContent    = opt.dataset.telefono || '—';
    document.getElementById('socioCorreo').textContent = opt.dataset.correo   || '—';
    document.getElementById('infoSocio').classList.remove('d-none');
}

var librosAgregados = [];

function agregarLibro() {
    var sel  = document.getElementById('cboLibro');
    var opt  = sel.options[sel.selectedIndex];
    var cant = parseInt(document.getElementById('txtCantidad').value, 10);
    if (!opt || cant < 1) return;

    var id    = parseInt(opt.value, 10);
    var stock = parseInt(opt.dataset.stock, 10);

    var existe = null;
    for (var k = 0; k < librosAgregados.length; k++) {
        if (librosAgregados[k].idLibro === id) { existe = librosAgregados[k]; break; }
    }
    if (existe) {
        if (existe.cantidad + cant > stock) {
            alert('No hay suficiente stock disponible (máx. ' + stock + ').');
            return;
        }
        existe.cantidad += cant;
        renderTabla();
        return;
    }
    if (cant > stock) {
        alert('No hay suficiente stock disponible (máx. ' + stock + ').');
        return;
    }
    librosAgregados.push({ idLibro: id, titulo: opt.dataset.titulo, autor: opt.dataset.autor, cantidad: cant });
    renderTabla();
}

function quitarLibro(idx) {
    librosAgregados.splice(idx, 1);
    renderTabla();
}

function renderTabla() {
    var tbody  = document.getElementById('tbodyLibros');
    var hidden = document.getElementById('hiddenInputs');
    tbody.innerHTML  = '';
    hidden.innerHTML = '';

    if (librosAgregados.length === 0) {
        tbody.innerHTML = '<tr id="trVacio"><td colspan="4" class="text-center text-muted fst-italic">Sin libros agregados</td></tr>';
        return;
    }

    for (var i = 0; i < librosAgregados.length; i++) {
        var l  = librosAgregados[i];
        var tr = document.createElement('tr');
        tr.className = 'libro-row';
        
        tr.innerHTML = '<td class="fw-semibold">' + l.titulo + '</td>' +
                       '<td class="text-muted small">' + l.autor + '</td>' +
                       '<td class="text-center fw-bold">' + l.cantidad + '</td>' +
                       '<td class="text-center">' +
                           '<button type="button" class="btn btn-sm btn-outline-danger" onclick="quitarLibro(' + i + ')">' +
                               '<i class="fas fa-trash-alt"></i>' +
                           '</button>' +
                       '</td>';
        tbody.appendChild(tr);

        var inId     = document.createElement('input');
        inId.type    = 'hidden'; inId.name = 'idLibro[]'; inId.value = l.idLibro;
        var inCant   = document.createElement('input');
        inCant.type  = 'hidden'; inCant.name = 'cantidad[]'; inCant.value = l.cantidad;
        hidden.appendChild(inId);
        hidden.appendChild(inCant);
    }
}

function validarForm() {
    if (!document.getElementById('cboSocio').value) {
        alert('Selecciona un socio antes de continuar.'); return false;
    }
    if (librosAgregados.length === 0) {
        alert('Debes agregar al menos un libro al préstamo.'); return false;
    }
    return true;
}
</script>
</body>
</html>
