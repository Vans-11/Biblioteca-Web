<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, pe.com.biblioteca.model.Prestamo" %>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); return;
    }
    List<Prestamo> lista = (List<Prestamo>) request.getAttribute("listaPrestamos");
    String filtroEstado = (String) request.getAttribute("filtroEstado");
    if (filtroEstado == null) filtroEstado = "";
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | Préstamos</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.7/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
    <style>
        #tblPrestamos thead th { background-color: #1a1d20; color: #fff; white-space: nowrap; }
        .badge-activo   { background-color: #198754 !important; }
        .badge-devuelto { background-color: #0d6efd !important; }
        .badge-vencido  { background-color: #dc3545 !important; }
        .btn-estado { border-radius: 20px; font-size: .82rem; }
        .btn-estado.active { font-weight: bold; box-shadow: 0 0 0 .2rem rgba(0,0,0,.25); }
        .dt-filters input { border-radius: 6px; font-size: .83rem; }
    </style>
</head>
<body>
<div class="container-fluid p-0">
    <div class="row g-0">
        <%@ include file="_sidebar.jspf" %>
        <main class="col-md-10 main-content">

            <div class="d-flex justify-content-between align-items-center mb-4 bg-white p-4 shadow-sm rounded-4">
                <div>
                    <h2 class="fw-bold mb-0"><i class="fas fa-exchange-alt me-2 text-warning"></i>Gestión de Préstamos</h2>
                    <p class="text-muted mb-0 small">Control de salidas y devoluciones de libros.</p>
                </div>
                <div class="d-flex gap-2">
                    <a href="<%= request.getContextPath() %>/ReportePdfServlet?tipo=prestamos"
                       class="btn btn-outline-danger px-3" title="Exportar PDF" target="_blank">
                        <i class="fas fa-file-pdf me-2"></i>PDF
                    </a>
                    <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=nuevo"
                       class="btn btn-warning text-dark rounded-pill px-4">
                        <i class="fas fa-plus me-2"></i>Nuevo Pr&eacute;stamo
                    </a>
                </div>
            </div>

<div class="bg-white p-3 rounded-4 shadow-sm mb-2 d-flex gap-2 flex-wrap align-items-center">
                <span class="fw-semibold small text-muted me-2">Estado:</span>
                <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=listar"
                   class="btn btn-sm btn-outline-secondary btn-estado <%= filtroEstado.isEmpty() ? "active" : "" %>">
                    <i class="fas fa-list me-1"></i>Todos
                </a>
                <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=listar&estado=ACTIVO"
                   class="btn btn-sm btn-outline-success btn-estado <%= "ACTIVO".equals(filtroEstado) ? "active" : "" %>">
                    <i class="fas fa-circle me-1"></i>Activos
                </a>
                <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=listar&estado=DEVUELTO"
                   class="btn btn-sm btn-outline-primary btn-estado <%= "DEVUELTO".equals(filtroEstado) ? "active" : "" %>">
                    <i class="fas fa-check me-1"></i>Devueltos
                </a>
                <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=listar&estado=VENCIDO"
                   class="btn btn-sm btn-outline-danger btn-estado <%= "VENCIDO".equals(filtroEstado) ? "active" : "" %>">
                    <i class="fas fa-exclamation-circle me-1"></i>Vencidos
                </a>
            </div>

<div class="bg-white p-3 rounded-4 shadow-sm mb-3 dt-filters d-flex gap-3 align-items-center flex-wrap">
                <div class="d-flex align-items-center gap-2">
                    <label class="fw-semibold small text-muted mb-0"><i class="fas fa-search me-1"></i>Socio:</label>
                    <input type="text" id="filtroSocio" class="form-control form-control-sm" placeholder="Buscar socio..." style="min-width:160px">
                </div>
                <div class="d-flex align-items-center gap-2">
                    <label class="fw-semibold small text-muted mb-0"><i class="fas fa-id-card me-1"></i>DNI:</label>
                    <input type="text" id="filtroDniP" class="form-control form-control-sm" placeholder="Buscar DNI..." style="min-width:120px">
                </div>
                <button id="btnLimpiarPrestamos" class="btn btn-sm btn-outline-secondary ms-auto">
                    <i class="fas fa-times me-1"></i>Limpiar
                </button>
            </div>

            <div class="bg-white p-4 rounded-4 shadow-sm">
                <div class="table-responsive">
                    <table id="tblPrestamos" class="table table-hover align-middle w-100">
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Socio</th>
                                <th>DNI</th>
                                <th>Atendido por</th>
                                <th>F. Salida</th>
                                <th>F. Dev. Est.</th>
                                <th>F. Dev. Real</th>
                                <th>Libros</th>
                                <th>Estado</th>
                                <th class="text-center">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (lista != null && !lista.isEmpty()) {
                            for (Prestamo p : lista) {
                                String badgeClass = "badge-activo";
                                if ("DEVUELTO".equals(p.getEstado())) badgeClass = "badge-devuelto";
                                else if ("VENCIDO".equals(p.getEstado())) badgeClass = "badge-vencido";
                                String fDevReal = (p.getFechaDevolucionReal() != null && !p.getFechaDevolucionReal().isEmpty())
                                                  ? p.getFechaDevolucionReal() : "—";
                        %>
                            <tr>
                                <td class="text-muted fw-semibold">#<%= p.getIdPrestamo() %></td>
                                <td class="fw-bold"><%= p.getNombreSocio() %></td>
                                <td class="text-primary fw-semibold"><%= p.getDni() %></td>
                                <td class="text-muted small"><%= p.getNombreUsuario() %></td>
                                <td class="small"><%= p.getFechaSalida() %></td>
                                <td class="small"><%= p.getFechaDevolucionEstimada() %></td>
                                <td class="small"><%= fDevReal %></td>
                                <td class="text-center">
                                    <span class="badge bg-secondary"><%= p.getTotalLibros() %></span>
                                </td>
                                <td>
                                    <span class="badge text-white <%= badgeClass %>">
                                        <%= p.getEstado() %>
                                    </span>
                                </td>
                                <td class="text-center">
                                    <button type="button" class="btn btn-sm btn-outline-primary me-1"
                                            title="Ver detalle"
                                            onclick="abrirDetalle(this)"
                                            data-id="<%= p.getIdPrestamo() %>"
                                            data-socio="<%= p.getNombreSocio() %>"
                                            data-dni="<%= p.getDni() %>"
                                            data-usuario="<%= p.getNombreUsuario() %>"
                                            data-fsalida="<%= p.getFechaSalida() %>"
                                            data-fdevest="<%= p.getFechaDevolucionEstimada() %>"
                                            data-fdevreal="<%= fDevReal %>"
                                            data-estado="<%= p.getEstado() %>">
                                        <i class="fas fa-eye"></i>
                                    </button>
                                    <% if ("ACTIVO".equals(p.getEstado()) || "VENCIDO".equals(p.getEstado())) { %>
                                    <a href="<%= request.getContextPath() %>/PrestamoServlet?accion=devolver&id=<%= p.getIdPrestamo() %>"
                                       class="btn btn-sm btn-outline-success" title="Registrar devolución"
                                       onclick="return confirmarDevolucion(event, this.href)">
                                        <i class="fas fa-undo"></i>
                                    </a>
                                    <% } %>
                                </td>
                            </tr>
                        <% } } else { %>
                            <tr><td colspan="10" class="text-center text-muted py-4">No hay préstamos registrados.</td></tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
    </div>
</div>

<div class="modal fade" id="modalDetalle" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header bg-dark text-white">
                <h5 class="modal-title">
                    <i class="fas fa-file-alt me-2"></i>Detalle del Préstamo
                    <span id="mdIdPrestamo" class="badge bg-secondary ms-2"></span>
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                
                <div class="row g-2 mb-3">
                    <div class="col-md-6">
                        <div class="bg-light rounded p-2">
                            <p class="small text-muted mb-0">Socio</p>
                            <p class="fw-bold mb-0" id="mdSocio"></p>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="bg-light rounded p-2">
                            <p class="small text-muted mb-0">DNI</p>
                            <p class="fw-bold mb-0 text-primary" id="mdDni"></p>
                        </div>
                    </div>
                    <div class="col-md-3">
                        <div class="bg-light rounded p-2">
                            <p class="small text-muted mb-0">Estado</p>
                            <span class="badge text-white" id="mdEstadoBadge"></span>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="bg-light rounded p-2">
                            <p class="small text-muted mb-0">Atendido por</p>
                            <p class="fw-bold mb-0 small" id="mdUsuario"></p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="bg-light rounded p-2">
                            <p class="small text-muted mb-0">Fecha Salida</p>
                            <p class="fw-bold mb-0 small" id="mdFSalida"></p>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="bg-light rounded p-2">
                            <p class="small text-muted mb-0">Dev. Estimada / Real</p>
                            <p class="fw-bold mb-0 small" id="mdFDev"></p>
                        </div>
                    </div>
                </div>

<h6 class="fw-bold mb-2"><i class="fas fa-books me-2 text-warning"></i>Libros prestados</h6>
                <div class="table-responsive">
                    <table class="table table-sm table-bordered align-middle mb-0">
                        <thead class="table-dark">
                            <tr><th>Título</th><th>Autor</th><th class="text-center">Cant.</th></tr>
                        </thead>
                        <tbody id="mdDetalleTbody">
                            <tr><td colspan="3" class="text-center py-3">
                                <div class="spinner-border spinner-border-sm text-secondary me-2"></div>Cargando...
                            </td></tr>
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">Cerrar</button>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="https://code.jquery.com/jquery-3.7.1.min.js"></script>
<script src="https://cdn.datatables.net/1.13.7/js/jquery.dataTables.min.js"></script>
<script src="https://cdn.datatables.net/1.13.7/js/dataTables.bootstrap5.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
<script>
var dtSpanish = {
    sLengthMenu: "Mostrar _MENU_ registros", sZeroRecords: "No se encontraron resultados",
    sEmptyTable: "No hay datos disponibles", sSearch: "Buscar:",
    sInfo: "Mostrando del _START_ al _END_ de _TOTAL_ registros",
    sInfoEmpty: "Mostrando 0 registros", sInfoFiltered: "(filtrado de _MAX_ total)",
    sLoadingRecords: "Cargando...", sProcessing: "Procesando...",
    oPaginate: { sFirst:"Primero", sLast:"Último", sNext:"Siguiente", sPrevious:"Anterior" }
};

$(document).ready(function () {
    var table = $('#tblPrestamos').DataTable({
        language: dtSpanish,
        pageLength: 10,
        lengthMenu: [[5, 10, 25, 50, -1], [5, 10, 25, 50, 'Todos']],
        order: [[0, 'desc']],
        columnDefs: [{ orderable: false, targets: 9 }]
    });

$('#filtroSocio').on('keyup', function () { table.column(1).search(this.value).draw(); });
    
    $('#filtroDniP').on('keyup', function () { table.column(2).search(this.value).draw(); });

    $('#btnLimpiarPrestamos').on('click', function () {
        $('#filtroSocio').val(''); $('#filtroDniP').val('');
        table.column(1).search('').column(2).search('').search('').draw();
    });
});

function confirmarDevolucion(e, url) {
    e.preventDefault();
    Swal.fire({
        title: '¿Registrar devolución?', icon: 'question',
        text: 'Se marcará el préstamo como DEVUELTO y se actualizará el stock.',
        showCancelButton: true,
        confirmButtonColor: '#198754', cancelButtonColor: '#dc3545',
        confirmButtonText: 'Sí, confirmar', cancelButtonText: 'Cancelar'
    }).then((r) => { if (r.isConfirmed) window.location.href = url; });
}

var _ctx = '<%= request.getContextPath() %>';

function abrirDetalle(btn) {
    var id      = btn.dataset.id;
    var socio   = btn.dataset.socio;
    var dni     = btn.dataset.dni;
    var usuario = btn.dataset.usuario;
    var fsalida = btn.dataset.fsalida;
    var fdevest = btn.dataset.fdevest;
    var fdevreal = btn.dataset.fdevreal;
    var estado  = btn.dataset.estado;

document.getElementById('mdIdPrestamo').textContent = '#' + id;
    document.getElementById('mdSocio').textContent      = socio;
    document.getElementById('mdDni').textContent        = dni;
    document.getElementById('mdUsuario').textContent    = usuario;
    document.getElementById('mdFSalida').textContent    = fsalida;
    document.getElementById('mdFDev').textContent       = fdevest + ' / ' + fdevreal;

    var badge = document.getElementById('mdEstadoBadge');
    badge.textContent = estado;
    badge.className = 'badge text-white badge-' + estado.toLowerCase();

var tbody = document.getElementById('mdDetalleTbody');
    tbody.innerHTML = '<tr><td colspan="3" class="text-center py-3">' +
        '<div class="spinner-border spinner-border-sm text-secondary me-2"></div>Cargando...</td></tr>';

var modal = new bootstrap.Modal(document.getElementById('modalDetalle'));
    modal.show();

fetch(_ctx + '/PrestamoServlet?accion=detalleJson&id=' + id)
        .then(function (r) { return r.json(); })
        .then(function (data) {
            if (!data.detalles || data.detalles.length === 0) {
                tbody.innerHTML = '<tr><td colspan="3" class="text-center text-muted py-3">Sin libros registrados.</td></tr>';
                return;
            }
            var html = '';
            data.detalles.forEach(function (d) {
                html += '<tr><td class="fw-semibold">' + d.titulo +
                        '</td><td class="text-muted small">' + d.autor +
                        '</td><td class="text-center fw-bold">' + d.cantidad + '</td></tr>';
            });
            tbody.innerHTML = html;
        })
        .catch(function () {
            tbody.innerHTML = '<tr><td colspan="3" class="text-danger text-center py-3">Error al cargar los detalles.</td></tr>';
        });
}
</script>
</body>
</html>
