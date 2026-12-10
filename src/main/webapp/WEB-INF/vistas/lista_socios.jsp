<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, pe.com.biblioteca.model.Socio" %>
<%!
    private String escAttrS(String s) {
        if (s == null) return "";
        return s.replace("&","&amp;").replace("\"","&quot;").replace("\n"," ").replace("\r","");
    }
%>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); return;
    }
    List<Socio> lista = (List<Socio>) request.getAttribute("listaSocios");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | Gestión Socios</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.7/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
    <style>
        #tblSocios thead th { background-color: #1a1d20; color: #fff; white-space: nowrap; }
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
                    <h2 class="fw-bold mb-0"><i class="fas fa-id-card me-2 text-info"></i>Directorio de Socios</h2>
                    <p class="text-muted mb-0 small">Registro de lectores inscritos en la biblioteca.</p>
                </div>
                <div class="d-flex gap-2">
                    <a href="<%= request.getContextPath() %>/ReportePdfServlet?tipo=socios"
                       class="btn btn-outline-danger px-3" title="Exportar PDF" target="_blank">
                        <i class="fas fa-file-pdf me-2"></i>PDF
                    </a>
                    <button class="btn btn-primary rounded-pill px-4" onclick="abrirModalSocioNuevo()">
                        <i class="fas fa-plus me-2"></i>Nuevo Socio
                    </button>
                </div>
            </div>

<div class="bg-white p-3 rounded-4 shadow-sm mb-3 dt-filters d-flex gap-3 align-items-center flex-wrap">
                <div class="d-flex align-items-center gap-2">
                    <label class="fw-semibold small text-muted mb-0"><i class="fas fa-search me-1"></i>DNI:</label>
                    <input type="text" id="filtroDni" class="form-control form-control-sm" placeholder="Buscar DNI..." style="min-width:130px">
                </div>
                <div class="d-flex align-items-center gap-2">
                    <label class="fw-semibold small text-muted mb-0"><i class="fas fa-user me-1"></i>Nombre:</label>
                    <input type="text" id="filtroNombre" class="form-control form-control-sm" placeholder="Buscar nombre..." style="min-width:170px">
                </div>
                <button id="btnLimpiarSocios" class="btn btn-sm btn-outline-secondary ms-auto">
                    <i class="fas fa-times me-1"></i>Limpiar
                </button>
            </div>

            <div class="bg-white p-4 rounded-4 shadow-sm">
                <div class="table-responsive">
                    <table id="tblSocios" class="table table-hover align-middle w-100">
                        <thead>
                            <tr>
                                <th>ID</th><th>DNI</th><th>Apellidos y Nombres</th>
                                <th>Teléfono</th><th>Correo</th><th>Dirección</th>
                                <th class="text-center">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (lista != null && !lista.isEmpty()) {
                            for (Socio s : lista) { %>
                            <tr>
                                <td class="text-muted fw-semibold"><%= s.getIdSocio() %></td>
                                <td><strong class="text-primary"><%= s.getDni() %></strong></td>
                                <td class="fw-bold"><%= s.getApellidos() %>, <%= s.getNombres() %></td>
                                <td class="small">
                                    <i class="fas fa-phone text-muted me-1"></i>
                                    <%= s.getTelefono() != null ? s.getTelefono() : "—" %>
                                </td>
                                <td class="small">
                                    <i class="fas fa-envelope text-muted me-1"></i>
                                    <%= s.getCorreo() != null ? s.getCorreo() : "—" %>
                                </td>
                                <td class="small text-muted">
                                    <%= s.getDireccion() != null ? s.getDireccion() : "—" %>
                                </td>
                                <td class="text-center">
                                    <button class="btn btn-sm btn-outline-info me-1" title="Editar"
                                            data-id="<%= s.getIdSocio() %>"
                                            data-nombres="<%= escAttrS(s.getNombres()) %>"
                                            data-apellidos="<%= escAttrS(s.getApellidos()) %>"
                                            data-dni="<%= s.getDni() != null ? s.getDni() : "" %>"
                                            data-telefono="<%= s.getTelefono() != null ? s.getTelefono() : "" %>"
                                            data-correo="<%= s.getCorreo() != null ? s.getCorreo() : "" %>"
                                            data-direccion="<%= escAttrS(s.getDireccion()) %>"
                                            onclick="abrirModalSocioEditar(this)">
                                        <i class="fas fa-pencil-alt"></i>
                                    </button>
                                    <a href="<%= request.getContextPath() %>/SocioServlet?accion=eliminar&id=<%= s.getIdSocio() %>"
                                       class="btn btn-sm btn-outline-danger" title="Eliminar"
                                       onclick="return confirmarEliminarSocio(event, this.href)">
                                        <i class="fas fa-trash"></i>
                                    </a>
                                </td>
                            </tr>
                        <% } } else { %>
                            <tr><td colspan="7" class="text-center text-muted py-4">No hay socios registrados.</td></tr>
                        <% } %>
                        </tbody>
                    </table>
                </div>
            </div>
        </main>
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
    sEmptyTable: "No hay datos disponibles", sSearch: "Buscar en tabla:",
    sInfo: "Mostrando del _START_ al _END_ de _TOTAL_ registros",
    sInfoEmpty: "Mostrando 0 registros", sInfoFiltered: "(filtrado de _MAX_ total)",
    sLoadingRecords: "Cargando...", sProcessing: "Procesando...",
    oPaginate: { sFirst:"Primero", sLast:"Último", sNext:"Siguiente", sPrevious:"Anterior" }
};

$(document).ready(function () {
    var table = $('#tblSocios').DataTable({
        language: dtSpanish,
        pageLength: 10,
        lengthMenu: [[5, 10, 25, 50, -1], [5, 10, 25, 50, 'Todos']],
        order: [[2, 'asc']],
        columnDefs: [{ orderable: false, targets: 6 }]
    });

$('#filtroDni').on('keyup', function () {
        table.column(1).search(this.value).draw();
    });

$('#filtroNombre').on('keyup', function () {
        table.column(2).search(this.value).draw();
    });

    $('#btnLimpiarSocios').on('click', function () {
        $('#filtroDni').val(''); $('#filtroNombre').val('');
        table.column(1).search('');
        table.column(2).search('');
        table.search('').draw();
    });
});

function confirmarEliminarSocio(e, url) {
    e.preventDefault();
    Swal.fire({
        title: '¿Eliminar socio?', icon: 'warning',
        text: 'Se perderá el registro del socio seleccionado.',
        showCancelButton: true,
        confirmButtonColor: '#0d6efd', cancelButtonColor: '#dc3545',
        confirmButtonText: 'Sí, borrar', cancelButtonText: 'Cancelar'
    }).then((r) => { if (r.isConfirmed) window.location.href = url; });
}
</script>

<div class="modal fade" id="modalSocio" tabindex="-1" aria-hidden="true" data-bs-backdrop="static" data-bs-keyboard="false">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content shadow-lg">
            <div class="modal-header bg-primary text-white">
                <h5 class="modal-title" id="tituloModalSocio">
                    <i class="fas fa-id-card me-2"></i>Nuevo Socio
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="<%= request.getContextPath() %>/SocioServlet" method="POST" id="formSocio">
                <input type="hidden" name="accion" value="guardar">
                <input type="hidden" name="txtIdSocio" id="mSocioId" value="">
                <div class="modal-body">
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Nombres <span class="text-danger">*</span></label>
                            <input type="text" name="txtNombres" id="mSocioNombres" class="form-control" required maxlength="100" placeholder="Nombres del socio">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Apellidos <span class="text-danger">*</span></label>
                            <input type="text" name="txtApellidos" id="mSocioApellidos" class="form-control" required maxlength="100" placeholder="Apellidos del socio">
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">DNI <span class="text-danger">*</span></label>
                            <input type="text" name="txtDni" id="mSocioDni" class="form-control" maxlength="8" required placeholder="00000000">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Tel&#233;fono</label>
                            <input type="text" name="txtTelefono" id="mSocioTelefono" class="form-control" maxlength="15" placeholder="Opcional">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Correo</label>
                            <input type="email" name="txtCorreo" id="mSocioCorreo" class="form-control" maxlength="100" placeholder="correo@ejemplo.com">
                        </div>
                    </div>
                    <div class="mb-3">
                        <label class="form-label fw-semibold">Direcci&#243;n</label>
                        <textarea name="txtDireccion" id="mSocioDireccion" class="form-control" rows="2" maxlength="200" placeholder="Direcci&#243;n domiciliaria (opcional)"></textarea>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i>Cancelar
                    </button>
                    <button type="submit" class="btn btn-primary px-4">
                        <i class="fas fa-save me-1"></i><span id="btnGuardarSocioTxt">Guardar</span>
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
function abrirModalSocioNuevo() {
    document.getElementById('tituloModalSocio').innerHTML = '<i class="fas fa-id-card me-2"></i>Nuevo Socio';
    document.getElementById('btnGuardarSocioTxt').textContent = 'Guardar Socio';
    document.getElementById('mSocioId').value        = '';
    document.getElementById('mSocioNombres').value   = '';
    document.getElementById('mSocioApellidos').value = '';
    document.getElementById('mSocioDni').value       = '';
    document.getElementById('mSocioTelefono').value  = '';
    document.getElementById('mSocioCorreo').value    = '';
    document.getElementById('mSocioDireccion').value = '';
    bootstrap.Modal.getOrCreateInstance(document.getElementById('modalSocio')).show();
}
function abrirModalSocioEditar(btn) {
    var d = btn.dataset;
    document.getElementById('tituloModalSocio').innerHTML = '<i class="fas fa-pencil-alt me-2"></i>Editar Socio';
    document.getElementById('btnGuardarSocioTxt').textContent = 'Actualizar';
    document.getElementById('mSocioId').value        = d.id;
    document.getElementById('mSocioNombres').value   = d.nombres;
    document.getElementById('mSocioApellidos').value = d.apellidos;
    document.getElementById('mSocioDni').value       = d.dni;
    document.getElementById('mSocioTelefono').value  = d.telefono;
    document.getElementById('mSocioCorreo').value    = d.correo;
    document.getElementById('mSocioDireccion').value = d.direccion;
    bootstrap.Modal.getOrCreateInstance(document.getElementById('modalSocio')).show();
}
</script>
</body>
</html>
