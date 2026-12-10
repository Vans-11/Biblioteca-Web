package pe.com.biblioteca.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import pe.com.biblioteca.dao.IUsuarioDao;
import pe.com.biblioteca.daoImlp.UsuarioDaoImpl;
import pe.com.biblioteca.model.Usuario;

@WebServlet("/UsuarioServlet")
public class UsuarioServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private IUsuarioDao dao = new UsuarioDaoImpl();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        if (action == null) action = "listar";

        switch (action) {
            case "listar":
                listar(request, response);
                break;
            case "nuevo":
                request.getRequestDispatcher("/WEB-INF/vistas/form_usuario.jsp").forward(request, response);
                break;
            case "editar":
                prepararEdicion(request, response);
                break;
            case "eliminar":
                eliminar(request, response);
                break;
            case "logout":
                logout(request, response);
                break;
            default:
                listar(request, response);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("login".equals(action)) {
            login(request, response);
        } else if ("insertar".equals(action)) {
            guardarOActualizar(request, response);
        }
    }

    private void listar(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        List<Usuario> lista = dao.listar();

        String msj = request.getParameter("msj");
        if ("ok".equals(msj)) {
            request.setAttribute("mensaje", "Operación realizada con éxito");
        }

        request.setAttribute("listaUsuarios", lista);
        request.getRequestDispatcher("/WEB-INF/vistas/lista_usuarios.jsp").forward(request, response);
    }

    private void guardarOActualizar(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String idStr = request.getParameter("idUsuario");
        Usuario u = new Usuario();

        u.setNombreUsuario(request.getParameter("txtUser"));
        u.setClave(request.getParameter("txtPass"));
        u.setRol(request.getParameter("txtRol"));
        u.setEstado(1);

        boolean exito;
        if (idStr != null && !idStr.isEmpty()) {
            u.setIdUsuario(Integer.parseInt(idStr));
            exito = dao.actualizar(u);
        } else {
            exito = dao.insertar(u);
        }

        response.sendRedirect("UsuarioServlet?action=listar&msj=" + (exito ? "ok" : "error"));
    }

    private void prepararEdicion(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idParam = request.getParameter("id");
        if (idParam != null) {
            int id = Integer.parseInt(idParam);
            Usuario usu = dao.obtenerPorId(id);
            request.setAttribute("userEdit", usu);
            request.getRequestDispatcher("/WEB-INF/vistas/form_usuario.jsp").forward(request, response);
        } else {
            response.sendRedirect("UsuarioServlet?action=listar");
        }
    }

    private void eliminar(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        dao.eliminar(id);
        response.sendRedirect("UsuarioServlet?action=listar&msj=ok");
    }

    private void login(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String user = request.getParameter("usuario");
        String pass = request.getParameter("password");
        String ctx  = request.getContextPath();

        Usuario usu = dao.login(user, pass);
        if (usu != null) {
            HttpSession session = request.getSession();
            session.setAttribute("usuario", usu);
            response.sendRedirect(ctx + "/DashboardServlet");
        } else {
            response.sendRedirect(ctx + "/login.jsp?error=1");
        }
    }

    private void logout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) session.invalidate();
        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }
}
