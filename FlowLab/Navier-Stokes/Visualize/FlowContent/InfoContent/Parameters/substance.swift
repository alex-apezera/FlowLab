//
//  substance.swift
//  FlowLab
//
//  Created by Алексей Езерский on 23.12.2026.
//
import SwiftUI
extension Visualizator {
    
    /// Праметры вещества и температуры
    var substance: some View {
        HStack {
            let value = solver.params.heatingValue
            
            Text("Substance. ").bold().font(.body)
            Text("\(solver.substance.properties.name):").bold()
            Text("T₀ \(solver.T_melt, specifier: "%.1f")ºC,")
            switch solver.params.heatingType {
            case .temperature:
                Text("ΔT \(value, specifier: "%.1f")ºC,")
            case .heatFlux:
                Text("q₀ \(value, specifier: "%.1f")[W/m²],")
            }
            Text("α \(solver.alpha, specifier: "%.2e")[m²/s],")
            Text("β \(solver.beta, specifier: "%.1e")[K⁻¹],")
            Text("ν \(solver.nu, specifier: "%.2e")[m²/s],")
            Text("λ \(solver.lambda, specifier: "%.2f")[W/(m·K)],")
            Text("ρ \(solver.rho, specifier: "%.2f")[kg/m³],")
            if solver.allowMelt {
                Text("Lₕ \(solver.latentHeat, specifier: "%.2e")[W·s/kg].")
            }
        }
    }
}
