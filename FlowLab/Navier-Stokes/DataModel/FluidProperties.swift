//
//  FluidProperties.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 05.12.2025.
//
// MARK: - Physical properties of a substance.

import SwiftUI

struct FluidProperties: Codable, Sendable {
    
    // Набор теплофизических свойств вещества
    
    /// название вщества/жидкости
    var name: String/* = "Custom"*/
    
    /// ρ₀, опорная плотность [kg/m³]
    var density: Double
    
    /// ν, кинематическая вязкость  [m²/s]
    var viscosity: Double
    
    /// α, температуропроводность  [m²/s]
    var thermalDiffusivity: Double
    
    /// λ, теплопроводность [W/m·K]
    var thermalConductivity: Double
    
    /// Cp, изобарная теплоемкость [W·s/kg·K]
    var specificHeat: Double
    
    /// β, тепловое объёмное расширение [K⁻¹]
    var expansionCoefficient: Double
    
    /// T₀, температура плавления [℃]
    var T_melt: Double
    
    /// Lʰ, скрытая теплота плавления [W·s/kg] ([J/kg])
    var latentHeat: Double
    
    /// ρ₁,  плотность твердой фазы [kg/m³]
    var rho_solid: Double
    
    /// λ₁, теплопроводность твердой фазы [W/m·K]
    var lambda_solid: Double
    
    /// Cp₁, изобарная теплоемкость твердой фазы [W·s/kg·K]
    var Cp_solid: Double
    
    // Статические переменные, которые возвращают набор свойств
 
    static var water: FluidProperties { /// 0°C
        return FluidProperties(
            name: "Water",
            density: 1000,
            viscosity: 1.787e-6,
            thermalDiffusivity: 1.33E-7,
            thermalConductivity: 0.561,
            specificHeat: 4217,/// Cp =  4217[0°]÷ 4178[40°C]
            expansionCoefficient: 8.8e-5, /// только при 10°C
            T_melt: 0.0,
            latentHeat: 333000,
            rho_solid: 917.0,
            lambda_solid: 2.2,
            Cp_solid: 2100
        )
        
    }
    static var eicosane: FluidProperties {  /// 36°C
        return FluidProperties(
            name: "Eicosane",
            density: 780,///780→750 кг/м³
            viscosity: 4.49e-6,
            thermalDiffusivity: 8.86e-8,
            thermalConductivity: 0.152, ///  ~0,15→0,14 Вт/(м·К)
            specificHeat: 2500, ///2200→2400 Дж/(кг·К).
            expansionCoefficient: 85e-5,
            T_melt: 36.7, /// [°C]
            latentHeat: 247000, ///  [W•s/kg]
            rho_solid: 815,
            lambda_solid: 0.425,
            Cp_solid: 2200
        )
    }
    static var docosane: FluidProperties { /// 44°C
        return FluidProperties(
            name: "Docosane",
            density: 765,///~775→745 кг/м³.
            viscosity: 5.16e-6,
            thermalDiffusivity: 8.49e-8,
            thermalConductivity: 0.148,
            specificHeat: 2400, /// ~2250→2500 Дж/(кг·К).
            expansionCoefficient: 82e-5,
            T_melt: 44.0, /// [°C]
            latentHeat: 230000, ///  [W•s/kg]
            rho_solid: 810,
            lambda_solid: 0.37,
            Cp_solid: 2100
        )
    }
    static var wax56: FluidProperties { /// 56°C
        return FluidProperties(
            name: "Wax",
            density: 770,
            viscosity: 5.77e-6,
            thermalDiffusivity: 7.15e-8,
            thermalConductivity: 0.145,
            specificHeat: 2700, /// ~2600→2800 Дж/(кг·К)
            expansionCoefficient: 0.0008,
            T_melt: 56.0, /// [°C]
            latentHeat: 220000, ///  [W•s/kg]
            rho_solid: 900,
            lambda_solid: 0.25,
            Cp_solid: 2000
        )
    }
    static var air: FluidProperties { /// 0°C
        return FluidProperties(
            name: "Air",
            density: 1.248,
            viscosity: 13.28e-6,
            thermalDiffusivity: 18.6e-6,
            thermalConductivity: 0.026,
            specificHeat: 1006,
            expansionCoefficient: 1/273.15,
            T_melt: 18.0, /// тестовая температура
            latentHeat: 1e10, ///  [W•s/kg]
            rho_solid: 810, /// not used
            lambda_solid: 0.27,/// not used
            Cp_solid: 1900/// not used
        )
    }
    /// This benchmark properties may be edited in Settings-Object-Substance.
    ///
    ///  Данные постоянные свойства могут изменяться в настройках.
    ///  По умолчанию для тестирования - вещество: octadecane
    static var custom: FluidProperties {
        return FluidProperties(
            name: "Custom", /// now - octadecane
            density: 814,///[kg/m³]
            viscosity: 5.0e-6,///[m²/s]
            thermalDiffusivity: 8.8e-8,///[m²/s]
            thermalConductivity: 0.152,///[W/m·K]
            specificHeat: 2200,///[W·s/kg·K]
            expansionCoefficient: 8.6e-4,///[1/K]
            T_melt: 28,/// [°C]
            latentHeat: 243600, ///  [W•s/kg]
            rho_solid: 865,///[kg/m³]
            lambda_solid: 0.358,//////[W/m·K]
            Cp_solid: 1950///[W·s/kg·K]
        )
    }
}
