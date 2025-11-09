//
//  MesaDetalleView.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import SwiftUI
import CoreData

struct MesaDetalleView: View {
    let mesa: Mesa
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var pedidoVM = PedidoViewModel()
    @Environment(\.dismiss) var dismiss
    
    @State private var tabSeleccionado = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Pestañas
            Picker("", selection: $tabSeleccionado) {
                Text("Menú").tag(0)
                Text("Cuenta").tag(1)
            }
            .pickerStyle(.segmented)
            .padding()
            
            // Contenido según pestaña
            TabView(selection: $tabSeleccionado) {
                MenuTabView(pedidoVM: pedidoVM)
                    .tag(0)
                
                CuentaTabView(pedidoVM: pedidoVM, onCerrarCuenta: {
                    dismiss()
                })
                .tag(1)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .navigationTitle("Mesa \(mesa.numero)")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            // Crear pedido al entrar
            pedidoVM.crearNuevoPedido(
                mesaNumero: mesa.numero,
                usuarioNombre: authVM.nombreUsuario
            )
        }
    }
}

// MARK: - Pestaña Menú
struct MenuTabView: View {
    @ObservedObject var pedidoVM: PedidoViewModel
    @State private var categoriaSeleccionada = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Selector de categoría
            Picker("Categoría", selection: $categoriaSeleccionada) {
                Text("Platillos").tag(0)
                Text("Bebidas").tag(1)
            }
            .pickerStyle(.segmented)
            .padding()
            
            // Lista de productos
            ScrollView {
                LazyVStack(spacing: 15) {
                    ForEach(categoriaSeleccionada == 0 ? pedidoVM.menuPlatillos : pedidoVM.menuBebidas) { producto in
                        MenuItemCard(producto: producto, pedidoVM: pedidoVM)
                    }
                }
                .padding()
            }
        }
    }
}

// Card de producto en menú
struct MenuItemCard: View {
    let producto: MenuItem
    @ObservedObject var pedidoVM: PedidoViewModel
    
    var cantidad: Int {
        pedidoVM.obtenerCantidad(producto: producto)
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Imagen placeholder
            ZStack {
                Rectangle()
                    .fill(Color.orange.opacity(0.2))
                    .frame(width: 80, height: 80)
                    .cornerRadius(10)
                
                Image(systemName: producto.type == "platillo" ? "fork.knife" : "cup.and.saucer.fill")
                    .font(.title)
                    .foregroundColor(.orange)
            }
            
            // Información
            VStack(alignment: .leading, spacing: 5) {
                Text(producto.name)
                    .font(.headline)
                
                Text(producto.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                
                Text("$\(String(format: "%.2f", producto.price))")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
            }
            
            Spacer()
            
            // Controles de cantidad
            VStack(spacing: 8) {
                Button(action: {
                    pedidoVM.incrementarCantidad(producto: producto)
                }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
                
                Text("\(cantidad)")
                    .font(.headline)
                    .frame(minWidth: 30)
                
                Button(action: {
                    pedidoVM.decrementarCantidad(producto: producto)
                }) {
                    Image(systemName: "minus.circle.fill")
                        .font(.title2)
                        .foregroundColor(cantidad > 0 ? .red : .gray)
                }
                .disabled(cantidad == 0)
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: cantidad > 0 ? .orange.opacity(0.3) : .clear, radius: 5, x: 0, y: 2)
    }
}

// MARK: - Pestaña Cuenta
struct CuentaTabView: View {
    @ObservedObject var pedidoVM: PedidoViewModel
    let onCerrarCuenta: () -> Void
    
    @State private var propina: String = ""
    @State private var mostrarEnviarPedido = false
    @State private var mostrarCerrarCuenta = false
    @State private var metodoPagoSeleccionado = "Efectivo"
    
    let metodosPago = ["Efectivo", "Tarjeta", "Transferencia"]
    
    var subtotal: Double {
        pedidoVM.pedidoActual?.subtotal ?? 0
    }
    
    var impuestos: Double {
        pedidoVM.pedidoActual?.impuestos ?? 0
    }
    
    var propinaDouble: Double {
        Double(propina) ?? 0
    }
    
    var total: Double {
        subtotal + impuestos + propinaDouble
    }
    
    var body: some View {
        ZStack {
            if pedidoVM.items.isEmpty {
                // Vista vacía
                VStack(spacing: 20) {
                    Image(systemName: "cart.badge.questionmark")
                        .font(.system(size: 60))
                        .foregroundColor(.gray)
                    
                    Text("No ha ordenado ningún platillo aún")
                        .font(.headline)
                        .foregroundColor(.secondary)
                    
                    Text("Agrega platillos o bebidas desde el menú para comenzar")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
            } else {
                // Vista con items
                VStack(spacing: 0) {
                    // Lista de items
                    List {
                        ForEach(pedidoVM.items, id: \.id) { item in
                            ItemCuentaRow(item: item, pedidoVM: pedidoVM)
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { index in
                                pedidoVM.eliminarItem(pedidoVM.items[index])
                            }
                        }
                    }
                    .listStyle(.plain)
                    
                    // Resumen y botones
                    VStack(spacing: 15) {
                        Divider()
                        
                        // Totales
                        VStack(spacing: 8) {
                            HStack {
                                Text("Subtotal:")
                                Spacer()
                                Text("$\(String(format: "%.2f", subtotal))")
                            }
                            
                            HStack {
                                Text("IVA (16%):")
                                Spacer()
                                Text("$\(String(format: "%.2f", impuestos))")
                            }
                            
                            HStack {
                                Text("Propina:")
                                TextField("0.00", text: $propina)
                                    .keyboardType(.decimalPad)
                                    .multilineTextAlignment(.trailing)
                                    .frame(width: 100)
                                    .onChange(of: propina) { _, newValue in
                                        pedidoVM.actualizarPropina(propinaDouble)
                                    }
                            }
                            
                            Divider()
                            
                            HStack {
                                Text("Total:")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                Spacer()
                                Text("$\(String(format: "%.2f", total))")
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .foregroundColor(.orange)
                            }
                        }
                        .padding(.horizontal)
                        
                        // Botones de acción
                        HStack(spacing: 12) {
                            // Enviar Pedido
                            Button(action: {
                                mostrarEnviarPedido = true
                            }) {
                                Text("Enviar a Cocina")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(
                                        pedidoVM.pedidoActual?.estado == "enviado"
                                        ? Color.gray
                                        : Color.orange
                                    )
                                    .cornerRadius(10)
                            }
                            .disabled(pedidoVM.pedidoActual?.estado == "enviado")
                            
                            // Cerrar Cuenta
                            Button(action: {
                                mostrarCerrarCuenta = true
                            }) {
                                Text("Cerrar Cuenta")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 50)
                                    .background(Color.green)
                                    .cornerRadius(10)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom)
                    }
                    .background(Color(.systemGroupedBackground))
                }
            }
        }
        .onAppear {
            pedidoVM.cargarItemsPedido()
        }
        .alert("Enviar Pedido", isPresented: $mostrarEnviarPedido) {
            Button("Cancelar", role: .cancel) {}
            Button("Confirmar") {
                pedidoVM.enviarPedidoACocina()
            }
        } message: {
            Text("¿Enviar el pedido a cocina?")
        }
        .confirmationDialog("Método de Pago", isPresented: $mostrarCerrarCuenta) {
            ForEach(metodosPago, id: \.self) { metodo in
                Button(metodo) {
                    pedidoVM.cerrarCuenta(metodoPago: metodo)
                    onCerrarCuenta()
                }
            }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Total a pagar: $\(String(format: "%.2f", total))\nSelecciona el método de pago")
        }
    }
}

// Fila de item en cuenta
struct ItemCuentaRow: View {
    let item: ItemPedido
    @ObservedObject var pedidoVM: PedidoViewModel
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.nombreProducto ?? "")
                    .font(.headline)
                Text("$\(String(format: "%.2f", item.precioUnitario)) c/u")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            HStack(spacing: 8) {
                Text("×\(item.cantidad)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("$\(String(format: "%.2f", item.subtotal))")
                    .font(.headline)
                    .foregroundColor(.orange)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    NavigationStack {
        MesaDetalleView(mesa: Mesa())
            .environmentObject(AuthViewModel())
    }
}
