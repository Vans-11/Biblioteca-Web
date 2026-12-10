package pe.com.biblioteca.filter;

import java.io.IOException;

import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.FilterConfig;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import pe.com.biblioteca.model.Usuario;

@WebFilter("/*")
public class AuthFilter implements Filter {

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse res  = (HttpServletResponse) response;
        HttpSession         session = req.getSession(false);

        String uri  = req.getRequestURI();
        String ctx  = req.getContextPath();
        String path = uri.substring(ctx.length());

        // Rutas públicas (sin sesión)
        boolean isPublic = path.equals("/LoginServlet")
                || path.startsWith("/css/")
                || path.startsWith("/js/")
                || path.startsWith("/img/")
                || path.equals("/login.jsp");

        // Permitir POST de login y GET de login sin sesión
        if (isPublic || (path.startsWith("/UsuarioServlet") && "login".equals(req.getParameter("action")))) {
            chain.doFilter(request, response);
            return;
        }

        Usuario usuario = (session != null) ? (Usuario) session.getAttribute("usuario") : null;

        if (usuario == null) {
            res.sendRedirect(ctx + "/login.jsp");
            return;
        }

        String rol = usuario.getRol() != null ? usuario.getRol() : "";

        // Solo Admin puede acceder a gestión de usuarios (excepto logout)
        if (isAdminOnly(path) && !(req.getParameter("action") != null) && !"logout".equals(req.getParameter("action"))
                && !"Administrador".equalsIgnoreCase(rol)) {
            res.sendRedirect(ctx + "/DashboardServlet?error=acceso");	
            return;
        }

        // Solo Bibliotecario o Admin puede acceder a libros y socios
        if (isBiblioOnly(path) && "Asistente".equalsIgnoreCase(rol)) {
            res.sendRedirect(ctx + "/DashboardServlet?error=acceso");
            return;
        }

        chain.doFilter(request, response);
    }

    private boolean isAdminOnly(String path) {
        return path.startsWith("/UsuarioServlet");
    }

    private boolean isBiblioOnly(String path) {
        return path.startsWith("/LibroServlet") || path.startsWith("/SocioServlet");
    }

    @Override public void init(FilterConfig fc) {}
    @Override public void destroy() {}
}
