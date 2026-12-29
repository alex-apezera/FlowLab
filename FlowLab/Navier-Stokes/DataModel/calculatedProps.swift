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
    /// Характерный размер для чисел Подобия
    /// В формулах также может обозначаться как - W̄ и δ̄
    var W_size: Double { meltWidth }
        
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
    var allowMelt: Bool {params.allowMelt}

    /// Интервал плавления для метода EPM  ≈ 0.01÷0.1
    ///
    /// Количество пористой среды, при которой считается, что фаза - твердая
    var dTm: Double {params.dTm}
    
    ///  Начальная толщина расплава δ₀, W₀ [m]
    var initMeltWidth: Double { params.initMeltWidth }
    
    /// Текущая толщина расплава (W̄, δ̄) [m]
    var meltWidth: Double {initMeltWidth * rx_avg}
    
    /// Начальный тепловой поток — по начальной толщине расплава [W/m²]
    var q_init: Double {lambda(T_ref) * deltaT / initMeltWidth}
    
    ///  Тепловой поток на основе теплопроводности по (W̄, δ̄) [W/m²]
    var q_conduct: Double {lambda(T_ref) * deltaT / meltWidth}

    /// Начальное время  плавления (по начальной толщине расплава) [s]
    var initialTime: Double { return allowMelt ? rho*latentHeat*initMeltWidth/q_init * (1 + Ste/2) : 0 }
    
    /// Чистое (pure) время плавления [s]
    var time: Double { allowMelt ? t_melt_phys : t }
    
    /// Полное физическое время плавления
    var fullMeltingTime: Double { t_melt_phys + initialTime }
    
    /// Условие ненулевого потока вначале:
    /// если тепловой поток нулевой, берем из режима теплопроводности
    var q: Double {q_bar_step < q_min+tiny ? q_conduct:q_bar_step}
    
    /// Оценочное время плавления  для заданной толщины расплава w, [s]:
    /// вычисляется по среднему по времени потоку на границе.
    func meltingTime(from w: Double) -> Double {
        guard w > 0 else { return 0 }
        return rho * latentHeat * w / q ///  t = ρL·w/q̄ [s]
    }
        
    /// Шаг плавления по физике — из теплового потока на горячей стенке [s]
    @inline(__always)
    var dTime: Double {
        let dt_phys = meltingTime(from: meltWidth) - meltingTime(from: initMeltWidth * rx_avg_old)
//        let dw = meltWidth - initMeltWidth * rx_avg_old
//        guard dw > 0 else { return dt }
//        let dt_phys = rho * latentHeat * dw / q
//        print(#function, step, rx_avg, rx_avg_old, q, dt_phys, adaptiveDtMelt)
        return max(dt_phys, adaptiveDtMelt)/*.clamped(to: dt...adaptiveDtMelt)*/
    }
    
    /// Масштабирование шага по времени при фазовом переходе -> params
    var timeScale: Double { allowMelt ? params.timeScale : 1.0 }
    
    // Ограничения при вычислении тепловых потоков
    /// qₘₐₓ, [W/m²],  разумное ограничение сверху (для клампинга)
    var q_max: Double { q_init * mult }
    /// qₘᵢₙ, [W/m²],  разумное ограничение снизу (для клампинга)
    var q_min: Double { q_init / mult }

    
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
