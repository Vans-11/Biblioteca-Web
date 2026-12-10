package pe.com.biblioteca.conexion;

import java.sql.Connection;
import java.sql.DriverManager;

public class  Conexion {
    private static final String URL = "jdbc:sqlserver://localhost:1433;databaseName=BibliotecaDBprueba;encrypt=false";
    private static final String USER = "sa";
    private static final String PASSWORD = "12345678";

    public static Connection getConnection() throws Exception {
        Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}