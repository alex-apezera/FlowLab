//
//  updateMeltDt.swift
//  FlowLab
//
//  Created by Алексей Езерский on 09.12.2026.
//

import Foundation
extension NavierStokesSolver {
    // Существующие поля:
    //   dTime, h, rho, latentHeat (L), T_melt (tMelt), T_max (tMax)
    //   lambda(_ T:), lambda_solid, Cp, Cp_solid
    //   allowMelt: Bool
    //   adaptiveDtMelt: Double
    //   V_melt_avg = d(rx_avg)/dt [1/с] (из updateMeltWidth)
    //   q_front - [W/m²], обновляется в updatePhase (с клампингом)
    //
    // Новые поля, которые стоит завести:
    //   delta0 = начальная ширина канала [м]  (только для ALE)
    //   useEnthalpyMethod: Bool = true => EPM, false => ALE

    /// Пересчёт адаптивного шага плавления (CFL-melt).
    /// Вызывать ПЕРЕД updatePhase(); использует сигналы с ПРОШЛОГО шага:
    ///   - q_front   (EPM) [W/m²], обновляется в updatePhase (с клампингом)
    ///   - V_melt_avg (ALE) =  d(rx_avg)/dt [1/с] (из updateMeltWidth)
    func updateAdaptiveMeltDt() {

        // ---------- 0. Выключено — вернуть шаг решателя ----------
        guard allowMelt else { adaptiveDtMelt = dt; return }

        // ---------- Общие величины ----------
        let h = useEnthalpyMethod ? self.h : min(dx[0]*rx_avg, dy[0])
        let L  = latentHeat
        let rho = self.rho
        let dtEff = dt * timeScale
        let delta0 = initMeltWidth * rx_avg
        let alphaMax = max(lambda(T_melt), lambda_solid)
                     / (rho * min(Cp, Cp_solid))   // [м²/с]
        let thetaH: Double = 0.25

        // (в) Тепловой CFL — общий для обоих методов
        let dt_heat = thetaH * h * h / (2.0 * alphaMax)    // [с]

        // ---------- Ветка EPM ----------
        var dt_epm: Double = 1/tiny
        if useEnthalpyMethod {

            // (а) Ограничение приращения фазовой переменной:
            //     df за шаг ≤ dfMaxStep
            let dfMaxStep: Double = 0.45
            let dt_df: Double = abs(q_front) > 1e-9
                ? dfMaxStep * (rho * h * L) / abs(q_front)  // [с]
                : dtEff

            // (б′) Физический CFL по фронту:
            // фронт прошёл ≤ θF·h за шаг, v_front = q_front/(ρ·L)
            // ВАЖНО: θF ≥ dfMaxStep, чтобы (б′) гарантировал физику
            let thetaF: Double = 0.7
            let v_front = abs(q_front) / (rho * L) /// [м/с]
            let dt_front: Double = v_front > 1e-8
                ? thetaF * h / v_front             /// [с]
                : dtEff

            dt_epm = min(dt_df, dt_front)
        }

        // ---------- Ветка ALE ----------
        var dt_ale: Double = dtEff
        if !useEnthalpyMethod {

            // (б″) CFL по скорости роста полуширины из rx_avg:
            //     r̄x = δ̄/δ₀  =>  δ̄ = r̄x·δ₀, полуширина = δ̄/2,
            //     d(полуширины)/dt = (V_melt_avg/2)·δ₀  [м/с]
            //     фронт прошёл ≤ θR·h за шаг
            let thetaR: Double = 0.7
            let v_half = abs(V_melt_avg) * 0.5 * delta0    // [м/с]
            let dt_rx: Double = v_half > tiny
                ? thetaR * h / v_half                      // [с]
                : dtEff

            dt_ale = dt_rx
        }

        // ---------- Итог: жёсткий min живой CFL ----------
        /// Один из dt_epm / dt_ale всегда .infinity, поэтому min корректен.
        let dt_cfl = min(dt_epm, dt_ale, dt_heat)

        // ---------- Демпфер против feedback-осцилляций ----------
        let relax: Double = 0.25
        let dt_lo = adaptiveDtMelt * (1.0 - relax)
        let dt_hi = adaptiveDtMelt * (1.0 + relax)
        var dt_new = dt_cfl.clamped(to: dt_lo...dt_hi)

        // ---------- Жёсткие границы ----------
        ///  сверху — шаг основного решателя (согласованность с диффузией),
        ///  снизу  — физический минимум (защита от "схлопывания").
        let dtMin: Double = 1e-4
        dt_new = dt_new.clamped(to: dtMin...dtEff)
        
        // Адаптивный шаг по времени плавления с учетом ускорителя
        adaptiveDtMelt = max(dt_new, dtEff)
    }
}
