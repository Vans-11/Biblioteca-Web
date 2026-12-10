package pe.com.biblioteca.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import pe.com.biblioteca.dao.ILibroDao;
import pe.com.biblioteca.daoImlp.LibroDaoImlp;
import pe.com.biblioteca.model.Categoria;
import pe.com.biblioteca.model.Libro;
import java.io.IOException;
import java.util.List;

@WebServlet("/LibroServlet")
public class LibroServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private ILibroDao dao = new LibroDaoImlp();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String accion = request.getParameter("accion");
        if (accion == null) accion = request.getParameter("action");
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
                break;
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        String accion = request.getParameter("accion");
        
        if ("guardar".equals(accion)) {
            guardarOActualizar(request, response);
        }
    }

private void listar(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        
        String texto = request.getParameter("txtBuscar");
        List<Libro> lista;

if (texto != null && !texto.trim().isEmpty()) {
            lista = dao.buscarLibro(texto);
            
            request.setAttribute("txtFiltro", texto);
        } else {
            lista = dao.listar();
        }

request.setAttribute("listaLibros", lista);
        request.setAttribute("listaCategorias", dao.listarCategorias());
        request.getRequestDispatcher("/WEB-INF/vistas/lista_libros.jsp").forward(request, response);
    }

    private void irANuevo(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        List<Categoria> categorias = dao.listarCategorias();
        request.setAttribute("listaCategorias", categorias);
        request.getRequestDispatcher("/WEB-INF/vistas/form_libro.jsp").forward(request, response);
    }

    private void irAEditar(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        Libro l = dao.obtenerPorId(id);
        List<Categoria> categorias = dao.listarCategorias();
        
        request.setAttribute("libro", l);
        request.setAttribute("listaCategorias", categorias);
        request.getRequestDispatcher("/WEB-INF/vistas/form_libro.jsp").forward(request, response);
    }

    private void guardarOActualizar(HttpServletRequest request, HttpServletResponse response) throws IOException {
        String idStr = request.getParameter("txtId");
        String titulo = request.getParameter("txtTitulo");
        String autor = request.getParameter("txtAutor");
        String isbn = request.getParameter("txtIsbn");
        int anio = Integer.parseInt(request.getParameter("txtAnio"));
        int stock = Integer.parseInt(request.getParameter("txtStock"));
        int idCat = Integer.parseInt(request.getParameter("cboCategoria"));

        Libro l = new Libro();
        l.setTitulo(titulo);
        l.setAutor(autor);
        l.setIsbn(isbn);
        l.setAnioPublicacion(anio);
        l.setStock(stock);
        
        Categoria c = new Categoria();
        c.setIdCategoria(idCat);
        l.setCategoria(c);

        if (idStr == null || idStr.isEmpty()) {
            dao.insertar(l);
        } else {
            l.setIdLibro(Integer.parseInt(idStr));
            dao.actualizar(l);
        }
        response.sendRedirect("LibroServlet?accion=listar");
    }

    private void eliminar(HttpServletRequest request, HttpServletResponse response) throws IOException {
        int id = Integer.parseInt(request.getParameter("id"));
        dao.eliminar(id);
        response.sendRedirect("LibroServlet?accion=listar");
    }
}