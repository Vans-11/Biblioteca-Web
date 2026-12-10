<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List, pe.com.biblioteca.model.Libro, pe.com.biblioteca.model.Categoria" %>
<%!
    private String escAttrL(String s) {
        if (s == null) return "";
        return s.replace("&","&amp;").replace("\"","&quot;").replace("\n"," ").replace("\r","");
    }
%>
<%
    if (session.getAttribute("usuario") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp"); return;
    }
    List<Libro> lista = (List<Libro>) request.getAttribute("listaLibros");
    List<Categoria> listaCategorias = (List<Categoria>) request.getAttribute("listaCategorias");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <title>BiblioTech | Gestión de Libros</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="https://cdn.datatables.net/1.13.7/css/dataTables.bootstrap5.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/estilos.css">
    <style>
        #tblLibros thead th { background-color: #1a1d20; color: #fff; white-space: nowrap; }
        .dt-filters select, .dt-filters input { border-radius: 6px; font-size: .83rem; }
    </style>
</head>
<body>
<div class="container-fluid p-0">
    <div class="row g-0">
        <%@ include file="_sidebar.jspf" %>
        <main class="col-md-10 main-content">

            <div class="d-flex justify-content-between align-items-center mb-4 bg-white p-4 shadow-sm rounded-4">
                <div>
                    <h2 class="fw-bold mb-0"><i class="fas fa-book me-2 text-success"></i>Gestión de Libros</h2>
                    <p class="text-muted mb-0 small">Catálogo completo de títulos disponibles.</p>
                </div>
                <div class="d-flex gap-2">
                    <a href="<%= request.getContextPath() %>/ReportePdfServlet?tipo=libros"
                       class="btn btn-outline-danger px-3" title="Exportar PDF" target="_blank">
                        <i class="fas fa-file-pdf me-2"></i>PDF
                    </a>
                    <button class="btn btn-success px-4" onclick="abrirModalLibroNuevo()">
                        <i class="fas fa-plus me-2"></i>Nuevo Libro
                    </button>
                </div>
            </div>

				<div class="bg-white p-3 rounded-4 shadow-sm mb-3 dt-filters d-flex gap-3 align-items-center flex-wrap">
	                <div class="d-flex align-items-center gap-2">
	                    <label class="fw-semibold small text-muted mb-0">Categoría:</label>
	                    <select id="filtroCategoria" class="form-select form-select-sm" style="min-width:160px">
	                        <option value="">Todas</option>
	                    </select>
	                </div>
                <div class="d-flex align-items-center gap-2">
                    <label class="fw-semibold small text-muted mb-0">Stock:</label>
                    <select id="filtroStock" class="form-select form-select-sm" style="min-width:140px">
                        <option value="">Todos</option>
                        <option value="disponible">Disponible</option>
                        <option value="agotado">Agotado</option>
                    </select>
                </div>
                <button id="btnLimpiarFiltros" class="btn btn-sm btn-outline-secondary ms-auto">
                    <i class="fas fa-times me-1"></i>Limpiar filtros
                </button>
            </div>

            <div class="bg-white p-4 rounded-4 shadow-sm">
                <div class="table-responsive">
                    <table id="tblLibros" class="table table-hover align-middle w-100">
                        <thead>
                            <tr>
                                <th>ID</th><th>Título</th><th>Autor</th>
                                <th>Stock</th><th>Categoría</th><th class="text-center">Acciones</th>
                            </tr>
                        </thead>
                        <tbody>
                        <% if (lista != null) { for (Libro l : lista) { %>
                            <tr>
                                <td class="text-muted fw-semibold"><%= l.getIdLibro() %></td>
                                <td class="fw-bold"><%= l.getTitulo() %></td>
                                <td class="text-muted"><%= l.getAutor() %></td>
                                <td data-order="<%= l.getStock() %>"
                                    data-stock="<%= l.getStock() <= 0 ? "agotado" : "disponible" %>">
                                    <% if (l.getStock() <= 0) { %>
                                        <span class="badge bg-danger"><i class="fas fa-times-circle me-1"></i>AGOTADO</span>
                                    <% } else { %>
                                        <span class="badge bg-success"><%= l.getStock() %> Unidades</span>
                                    <% } %>
                                </td>
                                <td data-categoria="<%= l.getCategoria().getNombreCategoria() %>">
                                    <span class="badge bg-light text-dark border">
                                        <%= l.getCategoria().getNombreCategoria() %>
                                    </span>
                                </td>
                                <td class="text-center">
                                    <button class="btn btn-sm btn-outline-info me-1" title="Editar"
                                            data-id="<%= l.getIdLibro() %>"
                                            data-titulo="<%= escAttrL(l.getTitulo()) %>"
                                            data-autor="<%= escAttrL(l.getAutor()) %>"
                                            data-isbn="<%= escAttrL(l.getIsbn()) %>"
                                            data-anio="<%= l.getAnioPublicacion() %>"
                                            data-stock="<%= l.getStock() %>"
                                            data-catid="<%= l.getCategoria() != null ? l.getCategoria().getIdCategoria() : 0 %>"
                                            onclick="abrirModalLibroEditar(this)">
                                        <i class="fas fa-edit"></i>
                                    </button>
                                    <a href="<%= request.getContextPath() %>/LibroServlet?accion=eliminar&id=<%= l.getIdLibro() %>"
                                       class="btn btn-sm btn-outline-danger" title="Eliminar"
                                       onclick="return confirm('¿Eliminar el libro: <%= l.getTitulo().replace("'","\\\'") %>?')">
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
    var table = $('#tblLibros').DataTable({
        language: dtSpanish,
        pageLength: 10,
        lengthMenu: [[5, 10, 25, 50, -1], [5, 10, 25, 50, 'Todos']],
        order: [[0, 'asc']],
        columnDefs: [{ orderable: false, targets: 5 }, { type: 'num', targets: 3 }]
    });

var categorias = [];
    table.column(4).nodes().each(function (cell) {
        var cat = $(cell).data('categoria');
        if (cat && categorias.indexOf(cat) === -1) categorias.push(cat);
    });
    categorias.sort().forEach(function (c) {
        $('#filtroCategoria').append('<option value="' + c + '">' + c + '</option>');
    });

$('#filtroCategoria').on('change', function () {
        var val = $(this).val();
        table.column(4).search(val ? '^' + $.fn.dataTable.util.escapeRegex(val) + '$' : '', true, false).draw();
    });

$.fn.dataTable.ext.search.push(function (settings, data, dataIndex) {
        if (settings.nTable.id !== 'tblLibros') return true;
        var filtro = $('#filtroStock').val();
        if (!filtro) return true;
        var stockAttr = $(table.row(dataIndex).node()).find('td[data-stock]').data('stock');
        return stockAttr === filtro;
    });
    $('#filtroStock').on('change', function () { table.draw(); });

    $('#btnLimpiarFiltros').on('click', function () {
        $('#filtroCategoria').val(''); $('#filtroStock').val('');
        table.column(4).search('', false, false);
        table.search('').draw();
    });
});
</script>

<div class="modal fade" id="modalLibro" tabindex="-1" aria-hidden="true" data-bs-backdrop="static" data-bs-keyboard="false">
    <div class="modal-dialog modal-lg modal-dialog-centered">
        <div class="modal-content shadow-lg">
            <div class="modal-header bg-success text-white">
                <h5 class="modal-title" id="tituloModalLibro">
                    <i class="fas fa-book me-2"></i>Nuevo Libro
                </h5>
                <button type="button" class="btn-close btn-close-white" data-bs-dismiss="modal"></button>
            </div>
            <form action="<%= request.getContextPath() %>/LibroServlet" method="POST" id="formLibro">
                <input type="hidden" name="accion" value="guardar">
                <input type="hidden" name="txtId" id="mLibroId" value="">
                <div class="modal-body">
                    <div class="mb-3">
                        <label class="form-label fw-semibold">T&#237;tulo <span class="text-danger">*</span></label>
                        <input type="text" name="txtTitulo" id="mLibroTitulo" class="form-control" required maxlength="200" placeholder="T&#237;tulo del libro">
                    </div>
                    <div class="row">
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">Autor <span class="text-danger">*</span></label>
                            <input type="text" name="txtAutor" id="mLibroAutor" class="form-control" required maxlength="150" placeholder="Nombre del autor">
                        </div>
                        <div class="col-md-6 mb-3">
                            <label class="form-label fw-semibold">ISBN</label>
                            <input type="text" name="txtIsbn" id="mLibroIsbn" class="form-control" maxlength="20" placeholder="ISBN (opcional)">
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">A&#241;o <span class="text-danger">*</span></label>
                            <input type="number" name="txtAnio" id="mLibroAnio" class="form-control" required min="1000" max="2099">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Stock <span class="text-danger">*</span></label>
                            <input type="number" name="txtStock" id="mLibroStock" class="form-control" required min="0">
                        </div>
                        <div class="col-md-4 mb-3">
                            <label class="form-label fw-semibold">Categor&#237;a <span class="text-danger">*</span></label>
                            <select name="cboCategoria" id="mLibroCat" class="form-select" required>
                                <option value="">-- Seleccione --</option>
                                <% if (listaCategorias != null) { for (Categoria cat : listaCategorias) { %>
                                <option value="<%= cat.getIdCategoria() %>"><%= cat.getNombreCategoria() %></option>
                                <% } } %>
                            </select>
                        </div>
                    </div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-secondary" data-bs-dismiss="modal">
                        <i class="fas fa-times me-1"></i>Cancelar
                    </button>
                    <button type="submit" class="btn btn-success px-4">
                        <i class="fas fa-save me-1"></i>Guardar
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
function abrirModalLibroNuevo() {
    document.getElementById('tituloModalLibro').innerHTML = '<i class="fas fa-book me-2"></i>Nuevo Libro';
    document.getElementById('mLibroId').value    = '';
    document.getElementById('mLibroTitulo').value = '';
    document.getElementById('mLibroAutor').value  = '';
    document.getElementById('mLibroIsbn').value   = '';
    document.getElementById('mLibroAnio').value   = '';
    document.getElementById('mLibroStock').value  = '';
    document.getElementById('mLibroCat').value    = '';
    bootstrap.Modal.getOrCreateInstance(document.getElementById('modalLibro')).show();
}
function abrirModalLibroEditar(btn) {
    var d = btn.dataset;
    document.getElementById('tituloModalLibro').innerHTML = '<i class="fas fa-edit me-2"></i>Editar Libro';
    document.getElementById('mLibroId').value    = d.id;
    document.getElementById('mLibroTitulo').value = d.titulo;
    document.getElementById('mLibroAutor').value  = d.autor;
    document.getElementById('mLibroIsbn').value   = d.isbn;
    document.getElementById('mLibroAnio').value   = d.anio;
    document.getElementById('mLibroStock').value  = d.stock;
    document.getElementById('mLibroCat').value    = d.catid;
    bootstrap.Modal.getOrCreateInstance(document.getElementById('modalLibro')).show();
}
</script>
</body>
</html>
