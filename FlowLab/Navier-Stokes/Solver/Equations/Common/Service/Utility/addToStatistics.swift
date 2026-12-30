//
//  addToStatistics.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 25.02.2026.
//
//MARK: - Add elements into Diagnostics and History

extension NavierStokesSolver {
    
    /// Расчет интегральных характеристик
    fileprivate func timeWeightedNumbers(_ heatFlux: Double) {
        
        /// q̄: мгновенный q bar
        q_bar_step = heatFlux.clamped(to: q_min...q_max)
        
        // на каждом шаге, только когда идёт плавление (dw > 0):
        let dt = dTime /// вычисляемая в calculatedVars переменная [s]
        t_melt_phys += dt
        q_sum += q_bar_step * dt
        W_sum += meltWidth * dt
        Nu_sum += Nu(q: q_bar_step) * dt
        
        // в отчётность (используются в  parametersInfo/numbers):
        /// time (= t_melt_phys) вычисляемая в calculatedVars переменная
        q_double = q_sum / time
        delta_bar = W_sum / time
        Nu_int = Nu_sum / time
        // Оценочное число Нуссельта
        Nu_q = q_double * delta_bar / (lambda(T_ref) * deltaT)
    }
    
    /// Добавление в диагностику и историю, принцип FIFO
    func addToStatistics(_ heatFluxW: Double, _ heatFluxE: Double, _ heatDiff: Double, _ maxVelocityValue: Double, _ currentCourant: Double) {
                
        // Расчет средней температуры в жидкости [K]
        avgTemp = showAvgTemp ? averageTemperature() : T_cold
        
        // Расчет интегральных характеристик по тепловому потоку
        timeWeightedNumbers(params.useHotFlux ? heatFluxW : heatFluxE)

        // Добавление в диагностику на каждом вычислительном шаге
        maxVelocity.append(maxVelocityValue)
        stabilityParams.append(currentCourant)
        pressureResiduals.append(maxPressureResidual)
        deltaTime.append(self.dt)
        timeStep.append(dTime)
        q_residual.append(heatDiff)
        T_avg_hotWall.append(averageTempHotwall)
        T_avg_volume.append(avgTemp)
        Nu_avg.append(Nu_avg.isEmpty ? 1 : Nu_int)

        // Удаление первого элемента при превышении лимита
        if stabilityParams.count > params.countsLimit {
            stabilityParams.removeFirst()
            pressureResiduals.removeFirst()
            maxVelocity.removeFirst()
            deltaTime.removeFirst()
            timeStep.removeFirst()
            q_residual.removeFirst()
            T_avg_hotWall.removeFirst()
            T_avg_volume.removeFirst()
            Nu_avg.removeFirst()
        }
        
        // Добавление в историю через интервал времени timeGap
        if t.truncatingRemainder(dividingBy: params.timeGap) <= self.dt {
            q_coldWall.append(heatFluxE)
            q_hotWall.append(heatFluxW)
            timePoints.append(time)
            
            // Удаление первого элемента при превышении лимита
            if timePoints.count >  params.maxHistorySteps {
                q_coldWall.removeFirst()
                q_hotWall.removeFirst()
                timePoints.removeFirst()
            }
        }
        
    }
    
}
