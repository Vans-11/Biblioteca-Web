<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, pe.com.biblioteca.model.Usuario" %>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); return;
    }
    List<Usuario> lista = (List<Usuario>) request.getAttribute("listaUsuarios");
    String msj = request.getParameter("msj");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | Personal</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.7/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/sweetalert2@11/dist/sweetalert2.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
    <style>
        #tblUsuarios thead th { background-color: #1a1d20; color: #fff; white-space: nowrap; }
    </style>
</head>
<body>
<div class="container-fluid p-0">
    <div class="row g-0">
        <%@ include file="_sidebar.jspf" %>
        <main class="col-md-10 main-content">

            <div class="d-flex justify-content-between align-items-center mb-4 bg-white p-4 shadow-sm rounded-4">
                <div>
                    <h2 class="fw-bold mb-0"><i class="fas fa-user-shield me-2 text-success"></i>Gestión de Personal</h2>
                    <p class="text-muted mb-0 small">Usuarios con acceso al sistema BiblioTech.</p>
                </div>
                <a href="<%= request.getContextPath() %>/UsuarioServlet?action=nuevo"
                   class="btn btn-success rounded-pill px-4">
                    <i class="fas fa-plus me-2"></i>Nuevo Usuario
                </a>
            </div>

			<div class="bg-white p-3 rounded-4 shadow-sm mb-3 d-flex gap-3 align-items-center flex-wrap">
                <label class="fw-semibold small text-muted mb-0">Filtrar por Rol:</label>
                <select id="filtroRol" class="form-select form-select-sm" style="max-width:200px">
                    <option value="">Todos los roles</option>
                    <option value="Administrador">Administrador</option>
                    <option value="Bibliotecario">Bibliotecario</option>
                    <option value="Asistente">Asistente</option>
                </select>
                <button id="btnLimpiarRol" class="btn btn-sm btn-outline-secondary ms-auto">
                    <i class="fas fa-times me-1"></i>Limpiar
                </button>
            </div>

            <div class="bg-white p-4 rounded-4 shadow-sm">
                <div class="table-responsive">
                    <table id="tblUsuarios" class="table table-hover align-middle w-100">
                        <thead>
                            <tr>
                                <th>ID</th><th>Usuario</th><th>Rol</th>
                                <th class="text-center">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (lista != null) { for (Usuario u : lista) { %>
                            <tr>
                                <td class="text-muted fw-semibold"><%= u.getIdUsuario() %></td>
                                <td class="fw-bold"><i class="fas fa-user text-secondary me-2"></i><%= u.getNombreUsuario() %></td>
                                <td>
                                    <% String badge = "bg-secondary";
                                       if ("Administrador".equals(u.getRol())) badge = "bg-danger";
                                       else if ("Bibliotecario".equals(u.getRol())) badge = "bg-primary"; %>
                                    <span class="badge <%= badge %>"><%= u.getRol() %></span>
                                </td>
                                <td class="text-center">
                                    <a href="<%= request.getContextPath() %>/UsuarioServlet?action=editar&id=<%= u.getIdUsuario() %>"
                                       class="btn btn-sm btn-outline-info me-1" title="Editar">
                                        <i class="fas fa-edit"></i>
                                    </a>
                                    <a href="<%= request.getContextPath() %>/UsuarioServlet?action=eliminar&id=<%= u.getIdUsuario() %>"
                                       class="btn btn-sm btn-outline-danger" title="Eliminar"
                                       onclick="return confirmarEliminar(event, this.href)">
                                        <i class="fas fa-trash"></i>
                                    </a>
                                </td>
                            </tr>
                        <% } } %>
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
    sEmptyTable: "No hay datos disponibles", sSearch: "Buscar:",
    sInfo: "Mostrando del _START_ al _END_ de _TOTAL_ registros",
    sInfoEmpty: "Mostrando 0 registros", sInfoFiltered: "(filtrado de _MAX_ total)",
    sLoadingRecords: "Cargando...", sProcessing: "Procesando...",
    oPaginate: { sFirst:"Primero", sLast:"Último", sNext:"Siguiente", sPrevious:"Anterior" }
};

$(document).ready(function () {
    var table = $('#tblUsuarios').DataTable({
        language: dtSpanish,
        pageLength: 10,
        order: [[0, 'asc']],
        columnDefs: [{ orderable: false, targets: 3 }]
    });

    $('#filtroRol').on('change', function () {
        var val = $(this).val();
        table.column(2).search(val ? '^' + $.fn.dataTable.util.escapeRegex(val) + '$' : '', true, false).draw();
    });

    $('#btnLimpiarRol').on('click', function () {
        $('#filtroRol').val('');
        table.column(2).search('', false, false).draw();
    });

    <% if ("ok".equals(msj)) { %>
    Swal.fire({ icon:'success', title:'¡Éxito!', text:'Usuario guardado correctamente.', timer:2500, showConfirmButton:false });
    <% } else if ("error".equals(msj)) { %>
    Swal.fire({ icon:'error', title:'Error', text:'No se pudo procesar la operación.' });
    <% } %>
});

function confirmarEliminar(e, url) {
    e.preventDefault();
    Swal.fire({
        title: '¿Eliminar usuario?', icon: 'warning',
        text: 'Esta acción no se puede deshacer.',
        showCancelButton: true,
        confirmButtonColor: '#0d6efd', cancelButtonColor: '#dc3545',
        confirmButtonText: 'Sí, eliminar', cancelButtonText: 'Cancelar'
    }).then((r) => { if (r.isConfirmed) window.location.href = url; });
}
</script>
</body>
</html>
