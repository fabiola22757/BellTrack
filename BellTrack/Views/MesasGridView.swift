//
//  MesasGridView.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import SwiftUI

struct MesasGridView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var authVM: AuthViewModel
    @EnvironmentObject var mesasVM: MesasViewModel
    
    @State private var mostrarAlertaCancelar = false
    @State private var mesaSeleccionada: Mesa?
    @State private var navegarADetalle = false
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // Icono y mensaje
                    Image(systemName: "table.furniture.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.orange)
                        .padding(.top, 30)
                    
                    Text("Selecciona la mesa")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("para empezar a tomar la orden")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    // Grid de mesas
                    ScrollView {
                        LazyVGrid(columns: columns, spacing: 15) {
                            ForEach(mesasVM.obtenerMesasDisponibles()) { mesa in
                                MesaGridCard(mesa: mesa)
                                    .onTapGesture {
                                        seleccionarMesa(mesa)
                                    }
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Mesas Disponibles")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: {
                        mostrarAlertaCancelar = true
                    }) {
                        HStack {
                            Image(systemName: "chevron.left")
                            Text("Cancelar")
                        }
                    }
                }
            }
            .alert("¿Cancelar selección?", isPresented: $mostrarAlertaCancelar) {
                Button("Aceptar", role: .destructive) {
                    dismiss()
                }
                Button("Volver", role: .cancel) {}
            } message: {
                Text("Se descartará la selección de mesa")
            }
            .navigationDestination(isPresented: $navegarADetalle) {
                if let mesa = mesaSeleccionada {
                    MesaDetalleView(mesa: mesa)
                        .environmentObject(authVM)
                }
            }
        }
    }
    
    func seleccionarMesa(_ mesa: Mesa) {
        mesaSeleccionada = mesa
        navegarADetalle = true
    }
}

// Card individual de mesa
struct MesaGridCard: View {
    let mesa: Mesa
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "table.furniture")
                .font(.system(size: 40))
                .foregroundColor(.orange)
            
            Text("Mesa")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text("\(mesa.numero)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(.primary)
        }
        .frame(height: 120)
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: .orange.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

#Preview {
    MesasGridView()
        .environmentObject(AuthViewModel())
        .environmentObject(MesasViewModel())
}
