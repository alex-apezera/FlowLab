//
//  updatePhase.swift
//  FlowLab
//
//  Created by Алексей Езерский on 08.05.2026.
//
//MARK: - Update of temperature and phase composition during melting (EPM)

import Foundation
extension NavierStokesSolver {
/*
    /// Обновление температуры и состава фазы при плавлении (EPM).
    /// Коррекция T и liquidFraction ж/(ж+тв) в зоне плавления
    func updatePhase(_ T: Mutable, _ fl: Mutable) {
        guard allowMelt else { return }
        
        let nx = self.nx, ny = self.ny, h = self.h
        let tMelt = T_melt, tCold = T_cold, tMax = T_max
        let lambda = self.lambda(tMelt), l_sol = self.lambda_solid
        let Cp = self.Cp, Cp_solid = self.Cp_solid
        let effectiveDt = adaptiveDtMelt
        /// [m²/W] - множитель инверсии теплового потока
        let energyFactor = effectiveDt/(latentHeat*rho*h)
                
//        let snapLimit = 0.999/// порог защелки  у правой стенки
        let wallZone = 1///количество ячеек до правой стенки, где риск NaN максимален
        
        /// Накопитель  среднего теплового потока на фронте [W/m²]
//        var q_front_sum = 0.0; var counter = 0.0
        
        // Проход по внутренним узлам
        for r in 1..<ny-1 {
            let row = r * nx

            for c in 1..<nx-1 {
                let idx = row + c
                
                /// Запрет на обновление фазы (запрет плавления) в "камнях"
                if isStone[idx] == 1 { continue }
                
                /// Если ячейка уже полностью расплавлена, фазу не обновляем
                let f_old = fl[idx]
                if f_old >= 1.0 { continue }
                
                /// Температура
                var temp = T[idx]
                
                /// Расчет теплового потока через границу плавления  [W/m²]
                let totalGain = useStephanScheme ?
                heatGainStePtr(r, c, h, lambda, l_sol, T: T, liquidFraction: fl) : 
                heatGainPtr(r, c, h, lambda, tMelt, T: T, liquidFraction: fl )
 
                /// Расчет приращения пористой фазы [1]
                var df = totalGain * energyFactor
                // Накопление теплового потока
//                q_front_sum += totalGain; counter += 1
                
                /// Если ГРФ близко к стенке, запрещаем f уменьшаться
                if c >= (nx - 1 - wallZone) { df = max(0.0, df) }
                
                /// Защита от выхода за пределы
                var f_new = (f_old + df).clamped(to: 0...1)
                
                // Логика "Твердых кусков"
                if f_old < dTm && getMaxNeighborF(r, c) < 0.05 && df > 0 { f_new = 0 }
                
                // В критической зоне у стенки — f - твердая
                if c >= (nx - 1 - wallZone) && f_new > 0.8 { f_new = 1.0 }
//                else if f_new > snapLimit { f_new = 1.0 }
                
                // Корректор температуры
                let Cp_eff = Cp_solid * (1-f_new) + Cp * f_new
                temp -= latentHeat / Cp_eff * (f_new - f_old)
                
                // ФИКСАЦИЯ ТЕМПЕРАТУРЫ И ЗАПИСЬ
                if dTm < f_new && f_new < 1-dTm { temp = tMelt }
                if f_new >= 1-dTm { temp = tCold }
                
                T[idx] = temp.clamped(to: tMelt...tMax)
                fl[idx] = f_new
            }
        }
        
        // Средний тепловой поток на фронте плавления [W/m²]
//        q_front = q_front_sum / counter
        
        // Нейман на верхней и нижней границах: df/dy = 0
        for c in 0..<nx {
            fl[idx(c, 0)] = fl[idx(c, 1)]
            fl[idx(c, ny-1)] = fl[idx(c, ny-2)]
        }
    }
 */
    
    /// Обновление температуры и состава фазы при плавлении (EPM).
    /// Коррекция T и liquidFraction ж/(ж+тв) в зоне плавления.
    ///
    /// Физика:
    ///   Энтальпия ячейки  H = Cp_eff*(T - T_melt) + L*f ,   Cp_eff = Cp_s*(1-f) + Cp_l*f
    ///   На шаге меняется только f за счёт потока q через фронт:
    ///       ΔH = -q*dt/h   (знак: q>0 → плавление, f растёт)
    ///   При этом T фиксирована на T_melt внутри двухфазной зоны,
    ///   поэтому ΔH ≡ L_eff*Δf, где L_eff = L + (Cp_l - Cp_s)*(T_melt - T_old)/...
    ///   => Δf = q*dt / (rho * h * L_eff)
    ///
    func updatePhase(_ T: Mutable, _ fl: Mutable) {
        guard allowMelt else { return }

        let nx = self.nx, ny = self.ny, h = self.h
        let tMelt  = T_melt
        let tMax   = T_max
        let lambda = self.lambda(tMelt)
        let l_sol  = lambda_solid
        let Cp     = self.Cp
        let Cp_s   = Cp_solid
        let L      = latentHeat
        let rho    = self.rho

        /// Tот же шаг, что и в updateMeltWidth
        let dtEff = max(adaptiveDtMelt, dTime)

        // [1/(W/m²)] множитель перевода потока в приращение f
        let invEnergy = dtEff / (L * rho * h)

        let wallZone = 1
        let relax_df = 0.8/*, relax_q = 0.8*/
        let dfMax = 0.5

        // ✚ Параметры накопления q_front
        //   - считаем только ячейки, реально находящиеся в двухфазной зоне;
        //   - копим положительный приток (плавление) отдельно от отрицательного;
        //   - усекаем сверху физическим максимумом, чтобы шум не «разгонял» CFL.
        let fLo = dTm, fHi = 1 - dTm /// ✚ порог "в двухфазной зоне"
        let qCap: Double = max(q_init*mult, 1.0)/// [W/m²] разумный верх
//        let q_p = q_front /// [W/m²] предыдущее значение

        var qAccum = 0.0   // знаковая сумма
        var nAccum = 0

        for r in 1..<ny-1 {
            let row = r * nx
            for c in 1..<nx-1 {
                let idx = row + c

                if isStone[idx] == 1 { continue }
                let f_old = fl[idx]
                if f_old >= 1.0 { continue }

                // --- поток через фронт
                let q = useStephanScheme
                ? heatGainStePtr(r, c, h, lambda, l_sol, useTCurrent: false, T: T, liquidFraction: fl)
                : heatGainPtr(r, c, h, lambda, l_sol, useTCurrent: false, T: T, liquidFraction: fl)

                // ✚ Накопление q_front ДО обрезки df, но с клампингом самого q:
                //    только в двухфазных/пограничных ячейках; только физически осмысленный q.
                if f_old > fLo && f_old < fHi {
                    /// знаковый, клампим по модулю
                    qAccum += q.clamped(to: -qCap...qCap)
                    nAccum += 1
                }

                // --- приращение f с релаксацией и лимитом
                var df = q * invEnergy
                df *= relax_df
                df = df.clamped(to: -dfMax...dfMax)

                if c >= (nx - 1 - wallZone) { df = max(0.0, df) }

                if f_old < dTm && getMaxNeighborF(r, c) < 0.05 && df > 0 { df = 0 }

                let f_new = (f_old + df).clamped(to: 0.0...1.0)
                let dfActual = f_new - f_old

                // --- корректор температуры через энтальпию
                let Cp_eff = Cp_s * (1 - f_new) + Cp * f_new
                var temp = T[idx]
                let dH_ext = q * dtEff / h
                let dT_energy = dH_ext / (rho * Cp_eff)
                let dT_phase  = (L / Cp_eff) * dfActual
                temp += dT_energy - dT_phase
                
                if f_new > fLo { temp = tMelt }
                else { temp = min(temp, tMelt) }

                T[idx]  = temp.clamped(to: tMelt ... tMax)
                fl[idx] = f_new
            }
        }

        // ✚ ИТОГ: q_front [W/m²] — знаковый, осреднённый
        //    Если есть плавление в двухфазной зоне — берём его,
        //    если есть только затвердевание — отрицательный, иначе 0 (стабильное состояние).
        let qRaw: Double = nAccum > 0 ? qAccum/Double(nAccum) : 0

        // ✚ Финальный клампинг q_front: защита от NaN/выбросов входа CFL/осциляций во времени
//        let q_f = qRaw.isFinite ? qRaw.clamped(to: -qCap...qCap) : q_p
//        q_front = relax_q * q_f + (1 - relax_q) * q_p
        q_front = qRaw.clamped(to: -qCap...qCap)
    

        // Нейман на верхней и нижней границах: df/dy = 0
        for c in 0..<nx {
            fl[idx(c, 0)]    = fl[idx(c, 1)]
            fl[idx(c, ny-1)] = fl[idx(c, ny-2)]
        }
    }

}
