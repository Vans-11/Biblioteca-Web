package pe.com.biblioteca.model;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@AllArgsConstructor
@NoArgsConstructor
public class Usuario {

    private int idUsuario;
    private String nombreUsuario;
    private String clave;
    private String rol;
    private int estado;

}