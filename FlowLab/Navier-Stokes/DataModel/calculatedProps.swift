//
//  calculatedVars.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 06.11.2025.
//
// MARK: - Calculable variables and properties.

import Foundation
extension NavierStokesSolver {
    
    // Параметры сетки -> params
    var Lx: Double {params.Lx} /// ширина области [m]
    var Ly: Double {params.Ly} /// высота области [m]
    var nx: Int {params.nx} ///  узлов сетки по ширине
    var ny: Int {params.ny} ///  узлов сетки по высоте
    var Rx: Double {params.Rx}  /// максимальная ширина расплава ( > 1 )

    /// Средняя толщина (линейный объем) расплава [m]
    ///
    /// В формулах также может обозначаться как - W̄ и δ̄
    var L: Double { meltWidth }
    
    /// Характерный рамер (равный высоте области) [m]
    var H: Double {params.Ly}
    
    // Коэффициенты растяжения сетки к центру области (от 0 до 10)
    var stretch_x: Double {params.stretch_x} ///  = 0 для равномерной сетки
    var stretch_y: Double {params.stretch_y}
    
    // Вещество -> params
    var substance: Substance {params.substance}
    
    // Гравитация -> params
    var gravityInitialAngle: Double { .pi/180 * params.gravityInitialAngle }
    var rotationVelocity: Double { allowMelt ?
        params.gravityRotationVelocity / 86400 : ///[º/day]
        params.gravityRotationVelocity / 60 }  ///[º/min]
    
    // Температурные параметры -> params
    
    /// Способ нагрева горячей стенки -> T=const  или  q=const
    var heatingType: HeatingType {params.heatingType}

    /// Величина нагрева горячей стенки, [K] or [W/m²]
    var heatingValue: Double {params.heatingValue}
    
    /// Разница температур в зависимости от способа нагрева
    @inline(__always) var deltaT: Double { switch heatingType {
        case .temperature: return heatingValue
        case .heatFlux: return meltWidth*heatingValue/lambda }
    }
    
    /// Температура плавления вещества [ºC]
    @inline(__always) var T_melt: Double {
        switch substance {
        case .water, .eicosane, .docosane, .wax56, .air:
            return params.currentProperties.T_melt
        case .custom: return params.customFluidProperties.T_melt
        }
    }

    /// Температура твёрдого тела или правой границы области [ºC]
    ///
    /// При плавлении  - для метода ALE - переохлаждение отсутствует
    /// При плавлении - для метода EPM - температура переохлаждения тв.ф.
    @inline(__always) var T_cold: Double { useEnthalpyMethod ?
        (allowMelt ? T_melt - deltaT * dTm : T_melt) : T_melt }
    
    // Опорная T, [ºC] равна T холодной стенки (T_cold) или T плавления (T_melt), при которой задаются постоянные свойства веществ в FluidProperties

    /// Референсная T, [ºC],  при которой вычисляются свойства веществ в информационных целях
    var T_ref: Double { T_melt + 0.5 * deltaT }
    
    /// Максимальная  температура [ºC]
    var T_max: Double { T_melt + deltaT }
 
    // Управление решением (переключатели) ->  см. params
    
    var useEnthalpyMethod: Bool {params.useEnthalpyMethod}
    var useConcurrence: Bool {params.useConcurrence}
    var useParallelDiffusion: Bool {params.useParallelDiffusion}
    var useParallelPressure: Bool {params.useParallelPressure}
    var useStephanScheme: Bool {params.useStephanScheme}
    var useAdaptiveRelax: Bool {params.useAdaptiveRelax}
    var zeroStoneConductivity: Bool {params.zeroStoneConductivity}

    // Параметры плавления -> params
    
    /// Разрешение на включение режима расчета плавления
    var allowMelt: Bool {params.allowMelt && params.startMeltingStep <= step}

    /// Интервал плавления для метода EPM  ≈ 0.01÷0.1
    ///
    /// Количество пористой среды, при которой считается, что фаза - твердая
    var dTm: Double {params.dTm}
    ///  Начальная толщина расплава δ₀, W₀ [m]
    var initMeltWidth: Double { params.initMeltWidth }
 
    /// Оценочное время плавления  для заданной толщины расплава w, [s].
    /// Опирается на средний по времени поток на стенке.
    func meltingTime(from w: Double) -> Double {
        guard w > 0 else { return 0 }
        let q = max(q_bar_step, tiny) // [W/m²]
        return rho * latentHeat * w / q //  t = ρL·w/q̄ [s]
    }

    /// Полное физическое время плавления
    var fullMeltingTime: Double { t_melt_phys + initialTime }

    /// Начальный тепловой поток — по начальной толщине расплава [W/m²]
    var q_init: Double {lambda(T_ref) * deltaT / initMeltWidth}

    /// Начальное время  плавления (по начальной толщине расплава) [s]
    var initialTime: Double {
        return allowMelt ? rho*latentHeat*initMeltWidth/q_init * (1 + Ste/2) : 0
    }
        
    /// Чистое (pure) время плавления [s]
    var time: Double { allowMelt ? t_melt_phys : t }

    /// Шаг плавления по физике — из теплового потока на горячей стенке [s]
    @inline(__always)
    var dTime: Double {
        let dw = meltWidth - initMeltWidth * rx_avg_old
        let q = q_bar_step < 1e-5 ? lambda(T_ref) * deltaT / meltWidth : q_bar_step
        let dt_phys = rho * latentHeat * dw / q
        return max(dt_phys, dt) * timeScale
    }
    /// Текущая толщина расплава (W̄, δ̄) [m]
    var meltWidth: Double {initMeltWidth * rx_avg}
    
    /// Масштабирование шага по времени при фазовом переходе -> params
    var timeScale: Double { allowMelt ? params.timeScale : 1.0 }
    
    // Параметры времени и истории -> params
    var timeGap: Double {params.timeGap} /// интервал занесения в историю [s]
    var maxTime: Double {params.maxTime} /// конечное временя решения [s]
    
    /// Вычисление максимальной величины [вектора] скорости [m/s]
    @inline(__always)
    var maxVelocityValue: Double {
/*
        /// Точный вариант (затратно) - через вектор скорости
        /// Exactly variant
        var maxValue: Double = 0.0
        for idx in 0..<nx*ny {
            let uValue = u[idx]
            let vValue = v[idx]
            maxValue = max(maxValue, sqrt(uValue*uValue + vValue*vValue))
        }
        
        return maxValue
*/
        /// Экономичный вариант - любая компонента
        /// ECO variant
        let (minU, maxU) = fieldLimits(u)
        let (minV, maxV) = fieldLimits(v)
        return max(abs(minU), abs(maxU), abs(minV), abs(maxV))
    }
        
}
