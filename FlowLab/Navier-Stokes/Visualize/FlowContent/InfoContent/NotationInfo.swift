//
//  NotationInfo.swift
//  FlowLab
//
//  Created by Алексей Езерский on 20.11.2026.
//

// MARK: - View Numbers legend

import SwiftUI

/// Представление для формул вычисления Чисел подобия
struct NotationInfo: View {
    
    var body: some View {
        NavigationView {
            Form {
                // Нормировочный размер
                Section(header: Text("Standardized sizing").font(.headline)) {
                    Text("H: height of Domain, m")
                    Text("L or W̄ or δ̄: height-averaged melt thickness at a current point in time")
                }
                
                // Формулы для чисел подобия
                Section(header: Text("Numbers used")) {
                    Text("Ra:  gβΔTδ̄³/(να)")
                    Text("Re: Vₘδ̄/ν")
                    Text("Pr: ν/α")
                    Text("Ste: CₚΔT/Lₕ")
                    Text("Fo: αt/δ̄²")
                    Text("Nu: q̄・δ̄/(λ・ΔT)")
                    Text("Nu_int: (1/t_melt) ∫ [q̄(t)·δ(t)/(λ·ΔT)] dt")
                    Text("Nu_q: q̄′·δ̄′/(λ·ΔT)")
                    Text("q:  -λ・dT/dn = ρLₕ・dn/dt")
                    Text("q̄′: (1/t_melt) ∫ q̄(t) dt")
                    Text("δ̄′: (1/t_melt) ∫ δ(t) dt")
                }
                // Используемые обозначения
                Section(header: Text("Notation used (SI system)")) {
                    Text("𝐕 - velocity vector [m/s]")
                    Text("Vₘ - velocity maximum in time")
                    Text("T - temperature [K]≡[ºC]")
                    Text("p - pressure [Pa]")
                    Text("t - time [s]")
                    Text("t_melt - melting pure time [s]")
                    Text("𝐆 - gravity vector (g - magnitude) [m/s²]")
                    Text("α - thermal diffusivity [m²/s]")
                    Text("ν - cinematic viscosity [m²/s]")
                    Text("λ - thermal conductivity [W/m·K]")
                    Text("ρ - density (liquid) [kg/m³]")
                    Text("Lₕ - latent heat [W·s/kg]≡[J/kg]")
                    Text("Cₚ - isobaric heat capacity [W·s/kg·K]")
                    Text("ψ - stream function (integrated mode) [m²/s]")
                    Text("ω - stream function (Poisson-solved) [m²/s]")
                    Text("q - heat flux [W/m²]")
                    Text("n - normal to the surface [m]")
                }
            }
            .navigationModifier("Notation info")
            .done
        }
    }
}
