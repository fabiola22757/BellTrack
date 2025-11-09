//
//  PedidoViewModel.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import Foundation
import CoreData
import Combine

class PedidoViewModel: ObservableObject {
    @Published var pedidoActual: Pedido?
    @Published var items: [ItemPedido] = []
    @Published var menuPlatillos: [MenuItem] = []
    @Published var menuBebidas: [MenuItem] = []
    @Published var cantidades: [UUID: Int] = [:] // Para trackear cantidades en UI
    
    private let coreData = CoreDataManager.shared
    
    init() {
        cargarMenu()
    }
    
    // Cargar menú local (más tarde integraremos API)
    func cargarMenu() {
        menuPlatillos = MenuItem.platillosEjemplo
        menuBebidas = MenuItem.bebidasEjemplo
    }
    
    // Crear nuevo pedido para una mesa
    func crearNuevoPedido(mesaNumero: Int16, usuarioNombre: String) {
        pedidoActual = coreData.crearPedido(mesaNumero: mesaNumero, usuarioNombre: usuarioNombre)
        items = []
        cantidades = [:]
    }
    
    // Agregar o actualizar item en el pedido
    func actualizarCantidad(producto: MenuItem, cantidad: Int) {
        cantidades[producto.id] = cantidad
        
        guard let pedido = pedidoActual else { return }
        
        // Buscar si ya existe el item
        if let itemExistente = items.first(where: { $0.nombreProducto == producto.name }) {
            if cantidad > 0 {
                coreData.actualizarCantidadItem(item: itemExistente, nuevaCantidad: Int16(cantidad))
            } else {
                coreData.eliminarItem(item: itemExistente)
            }
        } else if cantidad > 0 {
            coreData.agregarItemPedido(pedido: pedido, producto: producto, cantidad: Int16(cantidad))
        }
        
        cargarItemsPedido()
    }
    
    // Incrementar cantidad
    func incrementarCantidad(producto: MenuItem) {
        let cantidadActual = cantidades[producto.id] ?? 0
        actualizarCantidad(producto: producto, cantidad: cantidadActual + 1)
    }
    
    // Decrementar cantidad
    func decrementarCantidad(producto: MenuItem) {
        let cantidadActual = cantidades[producto.id] ?? 0
        if cantidadActual > 0 {
            actualizarCantidad(producto: producto, cantidad: cantidadActual - 1)
        }
    }
    
    // Cargar items del pedido actual
    func cargarItemsPedido() {
        guard let pedidoID = pedidoActual?.id else { return }
        items = coreData.obtenerItemsPedido(pedidoID: pedidoID)
        
        // Actualizar cantidades en diccionario
        for item in items {
            if let producto = buscarProductoPorNombre(item.nombreProducto ?? "") {
                cantidades[producto.id] = Int(item.cantidad)
            }
        }
    }
    
    // Buscar producto por nombre
    private func buscarProductoPorNombre(_ nombre: String) -> MenuItem? {
        return menuPlatillos.first(where: { $0.name == nombre }) ??
               menuBebidas.first(where: { $0.name == nombre })
    }
    
    // Eliminar item
    func eliminarItem(_ item: ItemPedido) {
        coreData.eliminarItem(item: item)
        cargarItemsPedido()
    }
    
    // Actualizar propina
    func actualizarPropina(_ propina: Double) {
        guard let pedido = pedidoActual else { return }
        coreData.actualizarPropina(pedido: pedido, propina: propina)
    }
    
    // Enviar pedido a cocina
    func enviarPedidoACocina() {
        guard let pedido = pedidoActual else { return }
        pedido.estado = "enviado"
        coreData.save()
    }
    
    // Cerrar cuenta
    func cerrarCuenta(metodoPago: String) {
        guard let pedido = pedidoActual else { return }
        coreData.cerrarPedido(pedido: pedido, metodoPago: metodoPago)
    }
    
    // Obtener cantidad de un producto
    func obtenerCantidad(producto: MenuItem) -> Int {
        return cantidades[producto.id] ?? 0
    }
}
