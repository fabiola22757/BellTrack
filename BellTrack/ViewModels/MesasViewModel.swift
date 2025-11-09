//
//  MesasViewModel.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import Foundation
import CoreData
import Combine

class MesasViewModel: ObservableObject {
    @Published var mesas: [Mesa] = []
    @Published var mesasDisponibles: Int = 0
    @Published var mesasOcupadas: Int = 0
    
    private let coreData = CoreDataManager.shared
    
    init() {
        cargarMesas()
    }
    
    func cargarMesas() {
        mesas = coreData.obtenerMesas()
        actualizarContadores()
    }
    
    func actualizarContadores() {
        mesasDisponibles = mesas.filter { !$0.estaOcupada }.count
        mesasOcupadas = mesas.filter { $0.estaOcupada }.count
    }
    
    func obtenerMesasDisponibles() -> [Mesa] {
        return mesas.filter { !$0.estaOcupada }
    }
}
