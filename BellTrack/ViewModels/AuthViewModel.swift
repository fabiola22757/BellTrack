//
//  AuthViewModel.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import Foundation
import SwiftUI
import Combine

class AuthViewModel: ObservableObject {
    @Published var estaAutenticado = false
    @Published var nombreUsuario = ""
    @Published var errorMessage = ""
    
    private let coreData = CoreDataManager.shared
    
    init() {
        verificarSesionActiva()
    }
    
    // Verificar si hay sesión guardada en UserDefaults
    private func verificarSesionActiva() {
        if let nombre = UserDefaults.standard.string(forKey: "usuarioActivo") {
            nombreUsuario = nombre
            estaAutenticado = true
        }
    }
    
    // Login
    func login(nombre: String, password: String) {
        guard !nombre.isEmpty, !password.isEmpty else {
            errorMessage = "Completa todos los campos"
            return
        }
        
        if coreData.autenticarUsuario(nombre: nombre, password: password) {
            nombreUsuario = nombre
            estaAutenticado = true
            errorMessage = ""
            
            // Guardar sesión
            UserDefaults.standard.set(nombre, forKey: "usuarioActivo")
        } else {
            errorMessage = "Usuario o contraseña incorrectos"
        }
    }
    
    // Registro
    func registrar(nombre: String, password: String, confirmarPassword: String) {
        guard !nombre.isEmpty, !password.isEmpty else {
            errorMessage = "Completa todos los campos"
            return
        }
        
        guard password == confirmarPassword else {
            errorMessage = "Las contraseñas no coinciden"
            return
        }
        
        guard password.count >= 4 else {
            errorMessage = "La contraseña debe tener al menos 4 caracteres"
            return
        }
        
        if coreData.crearUsuario(nombre: nombre, password: password) {
            errorMessage = ""
            // Auto-login después de registro
            login(nombre: nombre, password: password)
        } else {
            errorMessage = "Este nombre de usuario ya existe"
        }
    }
    
    // Cerrar sesión
    func cerrarSesion() {
        estaAutenticado = false
        nombreUsuario = ""
        UserDefaults.standard.removeObject(forKey: "usuarioActivo")
    }
}
