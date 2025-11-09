//
//  MenuItem.swift
//  BellTrack
//
//  Created by Fabiola Juárez Flores on 09/11/25.
//

import Foundation

// Modelo para items del menú (API o local)
struct MenuItem: Identifiable, Codable {
    let id: UUID
    let name: String
    let description: String
    let price: Double
    let imageURL: String?
    let type: String // "platillo" o "bebida"
    
    init(id: UUID = UUID(), name: String, description: String, price: Double, imageURL: String? = nil, type: String) {
        self.id = id
        self.name = name
        self.description = description
        self.price = price
        self.imageURL = imageURL
        self.type = type
    }
}

// Datos de ejemplo locales (fallback si API falla)
extension MenuItem {
    static let platillosEjemplo: [MenuItem] = [
        MenuItem(name: "Tacos al Pastor", description: "3 tacos con piña y cilantro", price: 85.0, type: "platillo"),
        MenuItem(name: "Enchiladas Verdes", description: "Bañadas en salsa verde con crema", price: 95.0, type: "platillo"),
        MenuItem(name: "Chilaquiles Rojos", description: "Con pollo y queso fresco", price: 78.0, type: "platillo"),
        MenuItem(name: "Quesadilla de Flor", description: "Tortilla de maíz con flor de calabaza", price: 68.0, type: "platillo"),
        MenuItem(name: "Pozole Rojo", description: "Tradicional con cerdo y maíz cacahuazintle", price: 110.0, type: "platillo"),
        MenuItem(name: "Tamales Oaxaqueños", description: "3 piezas envueltas en hoja de plátano", price: 75.0, type: "platillo"),
        MenuItem(name: "Mole Poblano", description: "Con pechuga de pollo y arroz", price: 125.0, type: "platillo"),
        MenuItem(name: "Chiles en Nogada", description: "Temporada especial con nuez", price: 145.0, type: "platillo"),
        MenuItem(name: "Sopes de Chorizo", description: "3 sopes con frijoles y chorizo", price: 82.0, type: "platillo"),
        MenuItem(name: "Gorditas de Chicharrón", description: "Masa azul rellenas", price: 70.0, type: "platillo"),
        MenuItem(name: "Torta Ahogada", description: "Pan birote con carnitas", price: 88.0, type: "platillo"),
        MenuItem(name: "Cochinita Pibil", description: "Con cebolla morada y habanero", price: 105.0, type: "platillo"),
        MenuItem(name: "Tlayuda Oaxaqueña", description: "Tortilla grande con tasajo", price: 98.0, type: "platillo"),
        MenuItem(name: "Ceviche de Camarón", description: "Fresco con limón y chile", price: 135.0, type: "platillo"),
        MenuItem(name: "Huarache de Bistec", description: "Masa ovalada con carne", price: 92.0, type: "platillo")
    ]
    
    static let bebidasEjemplo: [MenuItem] = [
        MenuItem(name: "Agua de Horchata", description: "Natural de arroz y canela", price: 35.0, type: "bebida"),
        MenuItem(name: "Agua de Jamaica", description: "Flor de jamaica natural", price: 35.0, type: "bebida"),
        MenuItem(name: "Agua de Tamarindo", description: "Refrescante y dulce", price: 35.0, type: "bebida"),
        MenuItem(name: "Licuado de Fresa", description: "Con leche y azúcar", price: 45.0, type: "bebida"),
        MenuItem(name: "Naranjada Natural", description: "Jugo de naranja recién exprimido", price: 40.0, type: "bebida"),
        MenuItem(name: "Café de Olla", description: "Con piloncillo y canela", price: 30.0, type: "bebida"),
        MenuItem(name: "Chocolate Mexicano", description: "Caliente con agua o leche", price: 42.0, type: "bebida"),
        MenuItem(name: "Tepache", description: "Fermentado de piña", price: 38.0, type: "bebida"),
        MenuItem(name: "Atole de Guayaba", description: "Caliente y espeso", price: 35.0, type: "bebida"),
        MenuItem(name: "Cerveza Nacional", description: "Fría de barril", price: 45.0, type: "bebida"),
        MenuItem(name: "Michelada", description: "Cerveza preparada con limón", price: 55.0, type: "bebida"),
        MenuItem(name: "Margarita Clásica", description: "Tequila con limón", price: 85.0, type: "bebida"),
        MenuItem(name: "Tequila Reposado", description: "Caballito 2oz", price: 65.0, type: "bebida"),
        MenuItem(name: "Mezcal Oaxaqueño", description: "Artesanal con gusano", price: 75.0, type: "bebida"),
        MenuItem(name: "Refresco", description: "Coca-Cola, Sprite o Fanta", price: 28.0, type: "bebida")
    ]
}
