//
//  LoginView.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @State private var nombre = ""
    @State private var password = ""
    @State private var mostrarRegistro = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // Fondo degradado
                LinearGradient(
                    colors: [Color.orange.opacity(0.3), Color.red.opacity(0.2)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 25) {
                    Spacer()
                    
                    // Logo
                    Image(systemName: "bell.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.orange)
                    
                    Text("BellTrack")
                        .font(.system(size: 42, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("Sistema de Gestión para Meseros")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    // Campos de texto
                    VStack(spacing: 15) {
                        TextField("Nombre de usuario", text: $nombre)
                            .textFieldStyle(RoundedTextFieldStyle())
                            .autocapitalization(.none)
                        
                        SecureField("Contraseña", text: $password)
                            .textFieldStyle(RoundedTextFieldStyle())
                    }
                    .padding(.horizontal, 30)
                    
                    // Mensaje de error
                    if !authVM.errorMessage.isEmpty {
                        Text(authVM.errorMessage)
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding(.horizontal)
                    }
                    
                    // Botón Iniciar Sesión
                    Button(action: {
                        authVM.login(nombre: nombre, password: password)
                    }) {
                        Text("Iniciar Sesión")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.orange)
                            .cornerRadius(12)
                    }
                    .padding(.horizontal, 30)
                    
                    // Botón Crear Cuenta
                    Button(action: {
                        mostrarRegistro = true
                    }) {
                        Text("¿No tienes cuenta? Crear cuenta")
                            .font(.subheadline)
                            .foregroundColor(.orange)
                    }
                    
                    Spacer()
                }
            }
            .sheet(isPresented: $mostrarRegistro) {
                RegistroView()
                    .environmentObject(authVM)
            }
        }
    }
}

// Estilo personalizado para TextField
struct RoundedTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
    }
}

#Preview {
    LoginView()
        .environmentObject(AuthViewModel())
}
