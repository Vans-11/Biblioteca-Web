package pe.com.biblioteca.controller;

import com.openhtmltopdf.pdfboxout.PdfRendererBuilder;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import pe.com.biblioteca.daoImlp.LibroDaoImlp;
import pe.com.biblioteca.daoImlp.PrestamoDaoImpl;
import pe.com.biblioteca.daoImlp.SocioDaoImpl;
import pe.com.biblioteca.model.Libro;
import pe.com.biblioteca.model.Prestamo;
import pe.com.biblioteca.model.Socio;
import pe.com.biblioteca.model.Usuario;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.LocalDate;
import java.util.List;

@WebServlet("/ReportePdfServlet")
public class ReportePdfServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String tipo = request.getParameter("tipo");
        if (tipo == null) tipo = "libros";

Usuario usuario = (Usuario) request.getSession(false).getAttribute("usuario");
        String rol = (usuario != null && usuario.getRol() != null) ? usuario.getRol().toLowerCase() : "";
        boolean isAdmin         = rol.contains("admin");
        boolean isBibliotecario = rol.contains("biblio");

if (("libros".equals(tipo) || "socios".equals(tipo)) && !isAdmin && !isBibliotecario) {
            response.sendRedirect(request.getContextPath() + "/DashboardServlet?error=acceso");
            return;
        }

        String html;
        String filename;

        try {
            switch (tipo) {
                case "socios":
                    html     = generarHtmlSocios();
                    filename = "reporte_socios.pdf";
                    break;
                case "prestamos":
                    String estado = request.getParameter("estado");
                    html     = generarHtmlPrestamos(estado);
                    filename = "reporte_prestamos.pdf";
                    break;
                default:
                    html     = generarHtmlLibros();
                    filename = "reporte_libros.pdf";
            }

            byte[] pdfBytes = htmlToPdf(html);

            response.setContentType("application/pdf");
            response.setHeader("Content-Disposition", "inline; filename=\"" + filename + "\"");
            response.setContentLength(pdfBytes.length);
            response.getOutputStream().write(pdfBytes);

        } catch (Exception e) {
            throw new ServletException("Error al generar PDF: " + e.getMessage(), e);
        }
    }

private byte[] htmlToPdf(String html) throws Exception {
        try (ByteArrayOutputStream os = new ByteArrayOutputStream()) {
            PdfRendererBuilder builder = new PdfRendererBuilder();
            builder.useFastMode();
            builder.withHtmlContent(html, null);
            builder.toStream(os);
            builder.run();
            return os.toByteArray();
        }
    }

private String generarHtmlLibros() {
        List<Libro> lista = new LibroDaoImlp().listar();
        StringBuilder sb = new StringBuilder();

        sb.append(cabecera("Reporte de Libros"));
        sb.append("<h2 class='titulo-reporte'>Cat&#225;logo de Libros</h2>");
        sb.append("<p class='subtitulo'>Fecha de generaci&#243;n: ").append(LocalDate.now()).append(" &#160;|&#160; Total registros: ").append(lista != null ? lista.size() : 0).append("</p>");

        sb.append("<table>");
        sb.append("<thead><tr>")
          .append("<th style='width:5%'>ID</th>")
          .append("<th style='width:28%'>T&#237;tulo</th>")
          .append("<th style='width:20%'>Autor</th>")
          .append("<th style='width:12%'>ISBN</th>")
          .append("<th style='width:8%'>A&#241;o</th>")
          .append("<th style='width:10%'>Stock</th>")
          .append("<th style='width:17%'>Categor&#237;a</th>")
          .append("</tr></thead>");
        sb.append("<tbody>");

        if (lista != null) {
            for (Libro l : lista) {
                String stockClass = l.getStock() <= 0 ? "badge-danger" : "badge-success";
                String stockText  = l.getStock() <= 0 ? "AGOTADO" : String.valueOf(l.getStock());
                sb.append("<tr>")
                  .append("<td class='text-center'>").append(l.getIdLibro()).append("</td>")
                  .append("<td class='fw-bold'>").append(esc(l.getTitulo())).append("</td>")
                  .append("<td>").append(esc(l.getAutor())).append("</td>")
                  .append("<td class='text-center small'>").append(esc(l.getIsbn())).append("</td>")
                  .append("<td class='text-center'>").append(l.getAnioPublicacion()).append("</td>")
                  .append("<td class='text-center'><span class='badge ").append(stockClass).append("'>").append(stockText).append("</span></td>")
                  .append("<td class='text-center small'>")
                    .append(l.getCategoria() != null ? esc(l.getCategoria().getNombreCategoria()) : "")
                  .append("</td>")
                  .append("</tr>");
            }
        }

        sb.append("</tbody></table>");
        sb.append(pie());
        return sb.toString();
    }

private String generarHtmlSocios() {
        List<Socio> lista = new SocioDaoImpl().listar(null);
        StringBuilder sb = new StringBuilder();

        sb.append(cabecera("Reporte de Socios"));
        sb.append("<h2 class='titulo-reporte'>Padr&#243;n de Socios</h2>");
        sb.append("<p class='subtitulo'>Fecha de generaci&#243;n: ").append(LocalDate.now()).append(" &#160;|&#160; Total registros: ").append(lista != null ? lista.size() : 0).append("</p>");

        sb.append("<table>");
        sb.append("<thead><tr>")
          .append("<th style='width:5%'>ID</th>")
          .append("<th style='width:12%'>DNI</th>")
          .append("<th style='width:22%'>Nombres</th>")
          .append("<th style='width:22%'>Apellidos</th>")
          .append("<th style='width:14%'>Tel&#233;fono</th>")
          .append("<th style='width:20%'>Correo</th>")
          .append("<th style='width:5%'>Estado</th>")
          .append("</tr></thead>");
        sb.append("<tbody>");

        if (lista != null) {
            for (Socio s : lista) {
                String estadoClass = s.getEstado() == 1 ? "badge-success" : "badge-danger";
                String estadoText  = s.getEstado() == 1 ? "Activo" : "Inactivo";
                sb.append("<tr>")
                  .append("<td class='text-center'>").append(s.getIdSocio()).append("</td>")
                  .append("<td class='text-center fw-bold'>").append(esc(s.getDni())).append("</td>")
                  .append("<td>").append(esc(s.getNombres())).append("</td>")
                  .append("<td>").append(esc(s.getApellidos())).append("</td>")
                  .append("<td class='text-center small'>").append(esc(s.getTelefono())).append("</td>")
                  .append("<td class='small'>").append(esc(s.getCorreo())).append("</td>")
                  .append("<td class='text-center'><span class='badge ").append(estadoClass).append("'>").append(estadoText).append("</span></td>")
                  .append("</tr>");
            }
        }

        sb.append("</tbody></table>");
        sb.append(pie());
        return sb.toString();
    }

private String generarHtmlPrestamos(String filtroEstado) {
        List<Prestamo> lista = new PrestamoDaoImpl().listar();
        StringBuilder sb = new StringBuilder();

List<Prestamo> listaFiltrada = new java.util.ArrayList<>();
        if (lista != null) {
            for (Prestamo p : lista) {
                if (filtroEstado == null || filtroEstado.isEmpty() || filtroEstado.equalsIgnoreCase(p.getEstado())) {
                    listaFiltrada.add(p);
                }
            }
        }

        String tituloEstado = (filtroEstado != null && !filtroEstado.isEmpty())
            ? " - Estado: " + filtroEstado : "";

        sb.append(cabecera("Reporte de Pr&#233;stamos"));
        sb.append("<h2 class='titulo-reporte'>Reporte de Pr&#233;stamos").append(esc(tituloEstado)).append("</h2>");
        sb.append("<p class='subtitulo'>Fecha de generaci&#243;n: ").append(LocalDate.now()).append(" &#160;|&#160; Total registros: ").append(listaFiltrada.size()).append("</p>");

        sb.append("<table>");
        sb.append("<thead><tr>")
          .append("<th style='width:5%'>ID</th>")
          .append("<th style='width:20%'>Socio</th>")
          .append("<th style='width:12%'>DNI</th>")
          .append("<th style='width:15%'>Atendido por</th>")
          .append("<th style='width:12%'>F. Salida</th>")
          .append("<th style='width:12%'>F. Dev. Est.</th>")
          .append("<th style='width:12%'>F. Dev. Real</th>")
          .append("<th style='width:7%'>Libros</th>")
          .append("<th style='width:5%'>Estado</th>")
          .append("</tr></thead>");
        sb.append("<tbody>");

        for (Prestamo p : listaFiltrada) {
            String estadoClass;
            switch (p.getEstado() != null ? p.getEstado().toUpperCase() : "") {
                case "ACTIVO":   estadoClass = "badge-success"; break;
                case "DEVUELTO": estadoClass = "badge-primary"; break;
                case "VENCIDO":  estadoClass = "badge-danger";  break;
                default:         estadoClass = "badge-secondary";
            }
            sb.append("<tr>")
              .append("<td class='text-center'>").append(p.getIdPrestamo()).append("</td>")
              .append("<td>").append(esc(p.getNombreSocio())).append("</td>")
              .append("<td class='text-center'>").append(esc(p.getDni())).append("</td>")
              .append("<td>").append(esc(p.getNombreUsuario())).append("</td>")
              .append("<td class='text-center small'>").append(esc(p.getFechaSalida())).append("</td>")
              .append("<td class='text-center small'>").append(esc(p.getFechaDevolucionEstimada())).append("</td>")
              .append("<td class='text-center small'>").append(p.getFechaDevolucionReal() != null ? esc(p.getFechaDevolucionReal()) : "&#8212;").append("</td>")
              .append("<td class='text-center'>").append(p.getTotalLibros()).append("</td>")
              .append("<td class='text-center'><span class='badge ").append(estadoClass).append("'>").append(esc(p.getEstado())).append("</span></td>")
              .append("</tr>");
        }

        sb.append("</tbody></table>");
        sb.append(pie());
        return sb.toString();
    }

private String cabecera(String titulo) {
        return "<!DOCTYPE html><html><head>"
            + "<meta charset='UTF-8'/>"
            + "<title>" + titulo + "</title>"
            + "<style>"
            + "body { font-family: Arial, Helvetica, sans-serif; font-size: 10px; color: #212529; margin: 20px; }"
            + ".header { display: flex; justify-content: space-between; align-items: center; "
            +           "border-bottom: 3px solid #1a1d20; padding-bottom: 10px; margin-bottom: 16px; }"
            + ".header-logo { font-size: 18px; font-weight: bold; color: #1a1d20; }"
            + ".header-sub  { font-size: 9px; color: #6c757d; }"
            + ".titulo-reporte { font-size: 14px; font-weight: bold; color: #1a1d20; margin: 0 0 4px 0; }"
            + ".subtitulo { font-size: 9px; color: #6c757d; margin: 0 0 12px 0; }"
            + "table { width: 100%; border-collapse: collapse; margin-top: 8px; }"
            + "thead tr { background-color: #1a1d20; color: #ffffff; }"
            + "th { padding: 6px 4px; text-align: left; font-size: 9px; font-weight: bold; }"
            + "td { padding: 5px 4px; border-bottom: 1px solid #dee2e6; vertical-align: middle; }"
            + "tbody tr:nth-child(even) { background-color: #f8f9fa; }"
            + "tbody tr:hover { background-color: #e8f4fd; }"
            + ".text-center { text-align: center; }"
            + ".fw-bold { font-weight: bold; }"
            + ".small { font-size: 8.5px; }"
            + ".badge { display: inline-block; padding: 2px 6px; border-radius: 10px; "
            +          "font-size: 8px; font-weight: bold; color: #fff; }"
            + ".badge-success   { background-color: #198754; }"
            + ".badge-danger    { background-color: #dc3545; }"
            + ".badge-primary   { background-color: #0d6efd; }"
            + ".badge-secondary { background-color: #6c757d; }"
            + ".pie { margin-top: 20px; border-top: 1px solid #dee2e6; padding-top: 8px; "
            +        "text-align: center; font-size: 8px; color: #adb5bd; }"
            + "</style></head><body>"
            + "<div class='header'>"
            +   "<div>"
            +     "<div class='header-logo'>&#128218; BiblioTech</div>"
            +     "<div class='header-sub'>Sistema de Gesti&#243;n de Biblioteca</div>"
            +   "</div>"
            +   "<div style='text-align:right;'>"
            +     "<div class='header-sub'>Generado el: " + LocalDate.now() + "</div>"
            +   "</div>"
            + "</div>";
    }

    private String pie() {
        return "<div class='pie'>BiblioTech - Reporte generado autom&#225;ticamente - " + LocalDate.now() + "</div>"
             + "</body></html>";
    }

private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
}
