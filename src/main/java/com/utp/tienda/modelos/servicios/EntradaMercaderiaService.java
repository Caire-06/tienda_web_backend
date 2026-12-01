package com.utp.tienda.modelos.servicios;

import com.utp.tienda.modelos.entidades.DetalleEntrada;
import com.utp.tienda.modelos.entidades.Entrada;
import com.utp.tienda.modelos.entidades.Producto;
import com.utp.tienda.modelos.entidades.Proveedor;
import com.utp.tienda.modelos.entidades.Usuario;
import com.utp.tienda.modelos.repositorios.EntradaRepository;
import com.utp.tienda.modelos.repositorios.DetalleEntradaRepository;
import com.utp.tienda.modelos.repositorios.ProductoRepository;
import com.utp.tienda.modelos.repositorios.ProveedorRepository;
import com.utp.tienda.modelos.repositorios.UsuarioRepository;
import com.utp.tienda.modelos.servicios.ProductoService;
import com.utp.tienda.vistas.dto.CrearEntradaDTO;
import com.utp.tienda.vistas.dto.EntradaDTO;
import com.utp.tienda.vistas.dto.ItemEntradaDTO;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Service
public class EntradaMercaderiaService {
    private final EntradaRepository entradas;
    private final DetalleEntradaRepository detalles;
    private final ProductoRepository productos;
    private final ProductoService productoService;
    private final UsuarioRepository usuarios;
    private final ProveedorRepository proveedores;

    public EntradaMercaderiaService(EntradaRepository entradas,
                                   DetalleEntradaRepository detalles,
                                   ProductoRepository productos,
                                   ProductoService productoService,
                                   UsuarioRepository usuarios,
                                   ProveedorRepository proveedores) {
        this.entradas = entradas;
        this.detalles = detalles;
        this.productos = productos;
        this.productoService = productoService;
        this.usuarios = usuarios;
        this.proveedores = proveedores;
    }

    /** Registra una entrada de mercadería (varias líneas de productos) y actualiza el stock. */
    @Transactional
    public EntradaDTO registrarEntrada(Integer usuarioId, CrearEntradaDTO dto) {
        productoService.verificarRolPermitido(usuarioId);

        Usuario usuario = usuarios.findById(usuarioId)
                .orElseThrow(() -> new IllegalArgumentException("Usuario no encontrado"));
        Entrada entrada = new Entrada();
        entrada.setFecha(LocalDateTime.now());
        entrada.setUsuario(usuario);

        List<DetalleEntrada> lineas = new ArrayList<>();
        if (dto.items() != null) {
            for (ItemEntradaDTO item : dto.items()) {
                Producto producto = productos.findByIdConBloqueo(item.idProducto())
                        .orElseThrow(() -> new IllegalArgumentException("Producto no encontrado: " + item.idProducto()));
                int cantidad = item.cantidad() != null ? item.cantidad() : 0;
                if (cantidad <= 0) throw new IllegalArgumentException("La cantidad debe ser mayor a cero");
                BigDecimal costo = item.costoUnitario();
                if (costo == null || costo.signum() <= 0 || costo.stripTrailingZeros().scale() > 2) throw new IllegalArgumentException("El costo de compra debe ser positivo y tener hasta dos decimales");

                Proveedor proveedor = null;
                if (item.idProveedor() != null) {
                    proveedor = proveedores.findById(item.idProveedor())
                            .orElseThrow(() -> new IllegalArgumentException("Proveedor no encontrado: " + item.idProveedor()));
                }

                // La entrada de mercadería suma stock al producto (Kardex de ingresos).
                int stockActual = producto.getStock() != null ? producto.getStock() : 0;
                producto.setStock(stockActual + cantidad);

                // Si se indica precio de venta en la entrada (obligatorio para productos recién creados sin PVP), se actualiza.
                if (item.precioVenta() != null) {
                    if (item.precioVenta().signum() <= 0 || item.precioVenta().stripTrailingZeros().scale() > 2) {
                        throw new IllegalArgumentException("El precio de venta debe ser mayor a cero y tener hasta dos decimales");
                    }
                    producto.setPrecio(item.precioVenta());
                    producto.setFechaActualizacion(LocalDateTime.now());
                } else if (producto.getPrecio() == null || producto.getPrecio().signum() <= 0) {
                    throw new IllegalArgumentException("El producto aún no tiene precio de venta; ingresa el Precio de Venta (S/) en esta entrada");
                }

                DetalleEntrada detalle = new DetalleEntrada();
                detalle.setEntrada(entrada);
                detalle.setProveedor(proveedor);
                detalle.setProducto(producto);
                detalle.setNombre(producto.getNombre());
                detalle.setCostoUnitario(costo);
                detalle.setCantidad(cantidad);
                detalle.setGuia(item.guia());
                detalle.setFactura(item.factura());
                lineas.add(detalle);
            }
        }
        entrada.setDetalles(lineas);
        Entrada guardada = entradas.save(entrada);
        return mapear(guardada);
    }

    @Transactional(readOnly = true)
    public List<EntradaDTO> misEntradas(Integer usuarioId) {
        return entradas.findByUsuario_IdUsuarioOrderByFechaDesc(usuarioId).stream()
                .map(this::mapear)
                .toList();
    }

    @Transactional(readOnly = true)
    public org.springframework.data.domain.Page<EntradaDTO> misEntradasPaginado(Integer usuarioId, org.springframework.data.domain.Pageable pageable) {
        return entradas.findByUsuario_IdUsuarioOrderByFechaDesc(usuarioId, pageable)
                .map(this::mapear);
    }

    /** Listado completo de compras registradas (cabeceras de entrada + sus líneas). */
    @Transactional(readOnly = true)
    public List<EntradaDTO> todas() {
        return entradas.findAllByOrderByFechaDesc().stream()
                .map(this::mapear)
                .toList();
    }

    /** Listado paginado de compras registradas. */
    @Transactional(readOnly = true)
    public org.springframework.data.domain.Page<EntradaDTO> todasPaginado(org.springframework.data.domain.Pageable pageable) {
        return entradas.findAllByOrderByFechaDesc(pageable)
                .map(this::mapear);
    }

    private EntradaDTO mapear(Entrada e) {
        List<ItemEntradaDTO> items = e.getDetalles().stream()
                .map(d -> new ItemEntradaDTO(
                        d.getProductoId(),
                        d.getProveedorId(),
                        d.getCantidad(),
                        d.getCostoUnitario(),
                        d.getProducto() != null ? d.getProducto().getPrecio() : null,
                        d.getGuia(),
                        d.getFactura()
                ))
                .toList();
        return new EntradaDTO(e.getIdEntrada(), e.getFecha() != null ? e.getFecha().toString() : "", items);
    }
}
