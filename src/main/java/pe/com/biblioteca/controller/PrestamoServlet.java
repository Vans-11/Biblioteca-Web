package pe.com.biblioteca.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import pe.com.biblioteca.dao.IPrestamoDao;
import pe.com.biblioteca.dao.ISocioDao;
import pe.com.biblioteca.daoImlp.PrestamoDaoImpl;
import pe.com.biblioteca.daoImlp.SocioDaoImpl;
import pe.com.biblioteca.model.DetallePrestamo;
import pe.com.biblioteca.model.Libro;
import pe.com.biblioteca.model.Prestamo;
import pe.com.biblioteca.model.Socio;
import pe.com.biblioteca.model.Usuario;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/PrestamoServlet")
public class PrestamoServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;

    private final IPrestamoDao dao      = new PrestamoDaoImpl();
    private final ISocioDao    socioDao = new SocioDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!sesionActiva(request, response)) return;

        String accion = request.getParameter("accion");
        if (accion == null) accion = "listar";

        switch (accion) {
            case "listar":      listar(request, response);             break;
            case "nuevo":       irANuevo(request, response);           break;
            case "devolver":    registrarDevolucion(request, response); break;
            case "detalleJson": verDetalleJson(request, response);     break;
            default:            listar(request, response);             break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!sesionActiva(request, response)) return;
        request.setCharacterEncoding("UTF-8");
        if ("guardar".equals(request.getParameter("accion"))) {
            guardar(request, response);
        }
    }

    private void listar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        List<Prestamo> lista = dao.listar();
        // FIX: leer parámetro "estado" (no "filtroEstado") del request
        String filtro = request.getParameter("estado");
        if (filtro == null || filtro.isEmpty()) filtro = "TODOS";

        if (!"TODOS".equals(filtro)) {
            List<Prestamo> filtrada = new ArrayList<>();
            for (Prestamo p : lista) {
                if (filtro.equals(p.getEstado())) filtrada.add(p);
            }
            lista = filtrada;
        }

        request.setAttribute("listaPrestamos", lista);
        request.setAttribute("filtroEstado", filtro);
        request.getRequestDispatcher("/WEB-INF/vistas/lista_prestamos.jsp").forward(request, response);
    }

    private void irANuevo(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Socio> socios            = socioDao.listar("");
        List<Libro> librosDisponibles = dao.listarLibrosDisponibles();
        request.setAttribute("listaSocios", socios);
        request.setAttribute("listaLibros", librosDisponibles);
        request.getRequestDispatcher("/WEB-INF/vistas/form_prestamo.jsp").forward(request, response);
    }

    private void guardar(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        try {
            HttpSession session = request.getSession(false);
            Usuario usuario = (Usuario) session.getAttribute("usuario");

            int    idSocio  = Integer.parseInt(request.getParameter("cboSocio"));
            String fechaDev = request.getParameter("txtFechaDevolucion");
            String[] ids    = request.getParameterValues("idLibro[]");
            String[] cants  = request.getParameterValues("cantidad[]");

            if (ids == null || ids.length == 0) {
                response.sendRedirect("PrestamoServlet?accion=nuevo&error=sinlibros");
                return;
            }

            List<DetallePrestamo> detalles = new ArrayList<>();
            for (int i = 0; i < ids.length; i++) {
                DetallePrestamo d = new DetallePrestamo();
                d.setIdLibro(Integer.parseInt(ids[i]));
                d.setCantidad(Integer.parseInt(cants[i]));
                detalles.add(d);
            }

            Prestamo p = new Prestamo();
            p.setIdSocio(idSocio);
            p.setIdUsuario(usuario.getIdUsuario());
            p.setFechaDevolucionEstimada(fechaDev);
            p.setDetalles(detalles);

            int idGenerado = dao.insertar(p);
            if (idGenerado > 0) {
                response.sendRedirect("PrestamoServlet?accion=listar&msj=ok");
            } else {
                response.sendRedirect("PrestamoServlet?accion=nuevo&error=true");
            }
        } catch (Exception e) {
            response.sendRedirect("PrestamoServlet?accion=nuevo&error=true");
        }
    }

    private void registrarDevolucion(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        boolean ok = dao.registrarDevolucion(id);
        response.sendRedirect("PrestamoServlet?accion=listar&msj=" + (ok ? "devolucion" : "error"));
    }

    private void verDetalleJson(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        List<DetallePrestamo> detalles = dao.listarDetalles(id);

        response.setContentType("application/json;charset=UTF-8");
        response.setHeader("Cache-Control", "no-cache");

        StringBuilder json = new StringBuilder("{\"detalles\":[");
        for (int i = 0; i < detalles.size(); i++) {
            DetallePrestamo d = detalles.get(i);
            if (i > 0) json.append(",");
            json.append("{");
            json.append("\"titulo\":\"").append(escJson(d.getTituloLibro())).append("\",");
            json.append("\"autor\":\"").append(escJson(d.getAutorLibro())).append("\",");
            json.append("\"cantidad\":").append(d.getCantidad());
            json.append("}");
        }
        json.append("]}");
        response.getWriter().print(json.toString());
    }

    private String escJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "");
    }

    private boolean sesionActiva(HttpServletRequest req, HttpServletResponse res)
            throws IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("usuario") == null) {
            res.sendRedirect(req.getContextPath() + "/login.jsp");
            return false;
        }
        return true;
    }
}
