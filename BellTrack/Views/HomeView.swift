//
//  HomeView.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @StateObject private var mesasVM = MesasViewModel()
    @State private var mostrarSeleccionMesa = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Saludo personalizado
                        VStack(spacing: 10) {
                            HStack {
                                Text("Bienvenido(a),")
                                    .font(.title2)
                                    .foregroundColor(.secondary)
                                Spacer()
                            }
                            HStack {
                                Text(authVM.nombreUsuario)
                                    .font(.largeTitle)
                                    .fontWeight(.bold)
                                Spacer()
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 20)
                        
                        // Tarjetas de mesas
                        HStack(spacing: 15) {
                            // Mesas Ocupadas
                            MesaStatusCard(
                                titulo: "Ocupadas",
                                numero: mesasVM.mesasOcupadas,
                                color: .red,
                                icono: "fork.knife.circle.fill"
                            )
                            
                            // Mesas Disponibles
                            MesaStatusCard(
                                titulo: "Disponibles",
                                numero: mesasVM.mesasDisponibles,
                                color: .green,
                                icono: "checkmark.circle.fill"
                            )
                        }
                        .padding(.horizontal)
                        
                        // Botón Nueva Cuenta / Iniciar Turno
                        Button(action: {
                            mostrarSeleccionMesa = true
                        }) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.title2)
                                Text(mesasVM.mesasOcupadas == 0 ? "Iniciar Turno" : "Nueva Cuenta")
                                    .font(.headline)
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 55)
                            .background(
                                LinearGradient(
                                    colors: [.orange, .red],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(15)
                            .shadow(color: .orange.opacity(0.3), radius: 10, x: 0, y: 5)
                        }
                        .padding(.horizontal)
                        
                        // Información adicional
                        VStack(alignment: .leading, spacing: 15) {
                            Text("Acceso Rápido")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            
                            HStack(spacing: 15) {
                                QuickActionCard(
                                    icono: "clock.fill",
                                    titulo: "Turno Actual",
                                    subtitulo: obtenerHoraTurno()
                                )
                                
                                QuickActionCard(
                                    icono: "calendar",
                                    titulo: "Fecha",
                                    subtitulo: obtenerFechaActual()
                                )
                            }
                        }
                        .padding()
                        .background(Color(.systemBackground))
                        .cornerRadius(15)
                        .padding(.horizontal)
                        
                        Spacer()
                    }
                }
            }
            .navigationTitle("Inicio")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                mesasVM.cargarMesas()
            }
            .sheet(isPresented: $mostrarSeleccionMesa) {
                MesasGridView()
                    .environmentObject(authVM)
                    .environmentObject(mesasVM)
            }
        }
    }
    
    func obtenerHoraTurno() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: Date())
    }
    
    func obtenerFechaActual() -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "es_MX")
        return formatter.string(from: Date())
    }
}

// Tarjeta de estado de mesas
struct MesaStatusCard: View {
    let titulo: String
    let numero: Int
    let color: Color
    let icono: String
    
    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: icono)
                .font(.system(size: 30))
                .foregroundColor(color)
            
            Text("\(numero)")
                .font(.system(size: 40, weight: .bold))
                .foregroundColor(color)
            
            Text(titulo)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(color: color.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

// Tarjeta de acción rápida
struct QuickActionCard: View {
    let icono: String
    let titulo: String
    let subtitulo: String
    
    var body: some View {
        HStack {
            Image(systemName: icono)
                .font(.title2)
                .foregroundColor(.orange)
                .frame(width: 40)
            
            VStack(alignment: .leading) {
                Text(titulo)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(subtitulo)
                    .font(.subheadline)
                    .fontWeight(.semibold)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthViewModel())
}
