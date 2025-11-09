//
//  CoreDataManager.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import Foundation
import CoreData

class CoreDataManager {
    static let shared = CoreDataManager()
    
    let container: NSPersistentContainer
    
    private init() {
        container = NSPersistentContainer(name: "BellTrack")
        container.loadPersistentStores { description, error in
            if let error = error {
                fatalError("Error al cargar Core Data: \(error)")
            }
        }
        container.viewContext.automaticallyMergesChangesFromParent = true
        
        // Inicializar mesas al primer uso
        inicializarMesasSiEsNecesario()
    }
    
    var context: NSManagedObjectContext {
        container.viewContext
    }
    
    func save() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Error al guardar: \(error)")
            }
        }
    }
    
    // MARK: - Inicialización de Mesas
    private func inicializarMesasSiEsNecesario() {
        let fetchRequest: NSFetchRequest<Mesa> = Mesa.fetchRequest()
        
        do {
            let count = try context.count(for: fetchRequest)
            if count == 0 {
                // Crear 9 mesas
                for i in 1...9 {
                    let mesa = Mesa(context: context)
                    mesa.id = UUID()
                    mesa.numero = Int16(i)
                    mesa.estaOcupada = false
                }
                save()
                print("✅ 9 mesas inicializadas")
            }
        } catch {
            print("Error al verificar mesas: \(error)")
        }
    }
    
    // MARK: - Usuario
    func crearUsuario(nombre: String, password: String) -> Bool {
        // Verificar si ya existe
        let fetchRequest: NSFetchRequest<Usuario> = Usuario.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "nombre == %@", nombre)
        
        do {
            let usuarios = try context.fetch(fetchRequest)
            if !usuarios.isEmpty {
                return false // Usuario ya existe
            }
            
            let usuario = Usuario(context: context)
            usuario.id = UUID()
            usuario.nombre = nombre
            usuario.passwordHash = password.hash() // Usar hash simple
            usuario.fechaCreacion = Date()
            
            save()
            return true
        } catch {
            print("Error al crear usuario: \(error)")
            return false
        }
    }
    
    func autenticarUsuario(nombre: String, password: String) -> Bool {
        let fetchRequest: NSFetchRequest<Usuario> = Usuario.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "nombre == %@ AND passwordHash == %@",
                                            nombre, password.hash())
        
        do {
            let usuarios = try context.fetch(fetchRequest)
            return !usuarios.isEmpty
        } catch {
            print("Error al autenticar: \(error)")
            return false
        }
    }
    
    // MARK: - Mesas
    func obtenerMesas() -> [Mesa] {
        let fetchRequest: NSFetchRequest<Mesa> = Mesa.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "numero", ascending: true)]
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            print("Error al obtener mesas: \(error)")
            return []
        }
    }
    
    func actualizarEstadoMesa(numero: Int16, ocupada: Bool) {
        let fetchRequest: NSFetchRequest<Mesa> = Mesa.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "numero == %d", numero)
        
        do {
            let mesas = try context.fetch(fetchRequest)
            if let mesa = mesas.first {
                mesa.estaOcupada = ocupada
                save()
            }
        } catch {
            print("Error al actualizar mesa: \(error)")
        }
    }
    
    // MARK: - Pedidos
    func crearPedido(mesaNumero: Int16, usuarioNombre: String) -> Pedido {
        let pedido = Pedido(context: context)
        pedido.id = UUID()
        pedido.fecha = Date()
        pedido.mesaNumero = mesaNumero
        pedido.usuarioNombre = usuarioNombre
        pedido.estado = "pendiente"
        pedido.subtotal = 0
        pedido.impuestos = 0
        pedido.propina = 0
        pedido.total = 0
        
        // Marcar mesa como ocupada
        actualizarEstadoMesa(numero: mesaNumero, ocupada: true)
        
        save()
        return pedido
    }
    
    func agregarItemPedido(pedido: Pedido, producto: MenuItem, cantidad: Int16) {
        let item = ItemPedido(context: context)
        item.id = UUID()
        item.pedidoID = pedido.id
        item.nombreProducto = producto.name
        item.cantidad = cantidad
        item.precioUnitario = producto.price
        item.subtotal = Double(cantidad) * producto.price
        item.tipo = producto.type
        
        save()
        actualizarTotalesPedido(pedido: pedido)
    }
    
    func obtenerItemsPedido(pedidoID: UUID) -> [ItemPedido] {
        let fetchRequest: NSFetchRequest<ItemPedido> = ItemPedido.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "pedidoID == %@", pedidoID as CVarArg)
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            print("Error al obtener items: \(error)")
            return []
        }
    }
    
    func actualizarCantidadItem(item: ItemPedido, nuevaCantidad: Int16) {
        if nuevaCantidad <= 0 {
            context.delete(item)
        } else {
            item.cantidad = nuevaCantidad
            item.subtotal = Double(nuevaCantidad) * item.precioUnitario
        }
        save()
    }
    
    func eliminarItem(item: ItemPedido) {
        context.delete(item)
        save()
    }
    
    private func actualizarTotalesPedido(pedido: Pedido) {
        let items = obtenerItemsPedido(pedidoID: pedido.id!)
        let subtotal = items.reduce(0) { $0 + $1.subtotal }
        let impuestos = subtotal * 0.16 // IVA 16%
        
        pedido.subtotal = subtotal
        pedido.impuestos = impuestos
        pedido.total = subtotal + impuestos + pedido.propina
        
        save()
    }
    
    func actualizarPropina(pedido: Pedido, propina: Double) {
        pedido.propina = propina
        pedido.total = pedido.subtotal + pedido.impuestos + propina
        save()
    }
    
    func cerrarPedido(pedido: Pedido, metodoPago: String) {
        pedido.estado = "pagado"
        pedido.metodoPago = metodoPago
        
        // Liberar mesa
        actualizarEstadoMesa(numero: pedido.mesaNumero, ocupada: false)
        
        save()
    }
} //Termina class CoreDataManager

// Extensión para hash simple (en producción usar CryptoKit)
extension String {
    func hash() -> String {
        return String(self.hashValue)
    }
}
