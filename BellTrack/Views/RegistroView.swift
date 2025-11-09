//
//  RegistroView.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import SwiftUI

struct RegistroView: View {
    @EnvironmentObject var authVM: AuthViewModel
    @Environment(\.dismiss) var dismiss
    
    @State private var nombre = ""
    @State private var password = ""
    @State private var confirmarPassword = ""
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 25) {
                        // Icono
                        Image(systemName: "person.badge.plus.fill")
                            .font(.system(size: 70))
                            .foregroundColor(.orange)
                            .padding(.top, 40)
                        
                        Text("Crear Cuenta")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Completa los datos para registrarte")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .padding(.bottom, 20)
                        
                        // Formulario
                        VStack(spacing: 15) {
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Nombre de usuario")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                TextField("Ejemplo: Juan Pérez", text: $nombre)
                                    .textFieldStyle(RoundedTextFieldStyle())
                                    .autocapitalization(.words)
                            }
                            
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Contraseña")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                SecureField("Mínimo 4 caracteres", text: $password)
                                    .textFieldStyle(RoundedTextFieldStyle())
                            }
                            
                            VStack(alignment: .leading, spacing: 5) {
                                Text("Confirmar contraseña")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                SecureField("Repite tu contraseña", text: $confirmarPassword)
                                    .textFieldStyle(RoundedTextFieldStyle())
                            }
                        }
                        .padding(.horizontal, 30)
                        
                        // Mensaje de error
                        if !authVM.errorMessage.isEmpty {
                            HStack {
                                Image(systemName: "exclamationmark.triangle.fill")
                                Text(authVM.errorMessage)
                            }
                            .font(.caption)
                            .foregroundColor(.red)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                            .padding(.horizontal, 30)
                        }
                        
                        // Botón Registrar
                        Button(action: {
                            authVM.registrar(
                                nombre: nombre,
                                password: password,
                                confirmarPassword: confirmarPassword
                            )
                            if authVM.estaAutenticado {
                                dismiss()
                            }
                        }) {
                            Text("Crear Cuenta")
                                .font(.headline)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 50)
                                .background(
                                    nombre.isEmpty || password.isEmpty || confirmarPassword.isEmpty
                                    ? Color.gray
                                    : Color.orange
                                )
                                .cornerRadius(12)
                        }
                        .disabled(nombre.isEmpty || password.isEmpty || confirmarPassword.isEmpty)
                        .padding(.horizontal, 30)
                        
                        Spacer()
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    RegistroView()
        .environmentObject(AuthViewModel())
}
