package pe.com.biblioteca.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import pe.com.biblioteca.dao.ISocioDao;
import pe.com.biblioteca.daoImlp.SocioDaoImpl;
import pe.com.biblioteca.model.Socio;
import java.io.IOException;
import java.util.List;

@WebServlet("/SocioServlet")
public class SocioServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ISocioDao dao = new SocioDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String accion = request.getParameter("accion");
        if (accion == null) accion = "listar";

        switch (accion) {
            case "listar":
                listar(request, response);
                break;
            case "nuevo":
                irANuevo(request, response);
                break;
            case "editar":
                irAEditar(request, response);
                break;
            case "eliminar":
                eliminar(request, response);
                break;
            default:
                listar(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");
        if ("guardar".equals(accion)) {
            guardarOActualizar(request, response);
        }
    }

    private void listar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String filtro = request.getParameter("txtBuscar");
        if (filtro == null) filtro = "";
        List<Socio> lista = dao.listar(filtro);
        request.setAttribute("listaSocios", lista);
        request.getRequestDispatcher("/WEB-INF/vistas/lista_socios.jsp").forward(request, response);
    }

    private void irANuevo(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // FIX: ruta correcta con /WEB-INF/vistas/
        request.getRequestDispatcher("/WEB-INF/vistas/form_socio.jsp").forward(request, response);
    }

    private void irAEditar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Socio s = dao.obtenerPorId(id);
        request.setAttribute("socio", s);
        // FIX: ruta correcta con /WEB-INF/vistas/
        request.getRequestDispatcher("/WEB-INF/vistas/form_socio.jsp").forward(request, response);
    }

    private void guardarOActualizar(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr    = request.getParameter("txtIdSocio");
        String nombres  = request.getParameter("txtNombres");
        String apellidos = request.getParameter("txtApellidos");
        String dni      = request.getParameter("txtDni");
        String telefono = request.getParameter("txtTelefono");
        String correo   = request.getParameter("txtCorreo");
        String direccion = request.getParameter("txtDireccion");

        Socio s = new Socio();
        s.setNombres(nombres);
        s.setApellidos(apellidos);
        s.setDni(dni);
        s.setTelefono(telefono);
        s.setCorreo(correo);
        s.setDireccion(direccion);

        boolean ok;
        if (idStr == null || idStr.isEmpty()) {
            ok = dao.insertar(s);
        } else {
            s.setIdSocio(Integer.parseInt(idStr));
            ok = dao.actualizar(s);
        }

        response.sendRedirect("SocioServlet?accion=listar&msj=" + (ok ? "ok" : "error"));
    }

    private void eliminar(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        dao.eliminar(id);
        response.sendRedirect("SocioServlet?accion=listar&msj=ok");
    }
}
