//
//  frontState.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 16.02.2026.
//
//MARK: - Calculation of characteristics at vertical cavity boundaries (EPM)

import Foundation
extension NavierStokesSolver {
    
    /// Вычисление характеристик и тепловых потоков на стенках и фронте плавления (EPM)
    func frontState(_ heatFluxW: inout Double, _ heatFluxE: inout Double, _ heatDiff: inout Double)  {
        
        // Solver parameters
        let dx = h, dy = h, inv_2dx = 1/2/dx, inv_2dy = 1/2/dy

        // Aux parameters
        var totalQ_hot = 0.0,  totalQ_cold = 0.0
        var counterY = 0.0
        var q_conv = 0.0
        var totalQ = 0.0, totalArea = 0.0, q_local = 0.0
        let Tm = T_melt, lambda = lambda(Tm)
 
        // Пинним массивы для прямого обращения к памяти
        T.withUnsafeMutableBufferPointer { T in
        liquidFraction.withUnsafeMutableBufferPointer { fl in
        u.withUnsafeBufferPointer { u in
        v.withUnsafeBufferPointer { v in
        x.withUnsafeBufferPointer { x in
        y.withUnsafeBufferPointer { y in
                            
        // Определение удельных тепловых потоков [W/m²]
        // Проход по узлам на вертикальных стенках
        for j in 1..<ny-1 {
            let row = j*nx, idxW = row, idxE = row+nx-1
            
            /// Теплопроводность через вертикальные границы [W/m•K]
            let lambda_hot = self.lambda(T[idxW+1])
            let lambda_cold = self.lambda(T[idxE-1])
            
            /// Градиенты температуры на вертикальных границах [K/m]
            var dTdx_cold: Double = 0, dTdx_hot: Double = 0
            if useStephanScheme {
                /// аппроксимация второго порядка по трем точкам P³
                dTdx_hot = frontDerivative(T[idxW], T[idxW+1], T[idxW+2], inv_2dx)/// на горячей стенке
                dTdx_cold = frontDerivative(T[idxE], T[idxE-1], T[idxE-2], inv_2dx)/// на холодной стенке
            } else {
                /// аппроксимация первого порядка по двум точкам P²
                dTdx_hot = (T[idxW] - T[idxW+1]) / dx
                dTdx_cold =  (T[idxE] - T[idxE-1]) / dx
            }

            // Наκопители
            totalQ_hot += abs(lambda_hot * dTdx_hot)
            totalQ_cold += abs(lambda_cold * dTdx_cold)
            counterY += 1
            
            // Альтернативный расчет для q_front 2-го порядка
            // Характеристики фронта плавления + твердые включения
            if params.useNormalFrontDeriv { /// 2-й порядок
                for i in 1..<nx-1 {
                    let idx = row + i
                    if isInterface(idx, fl) {
                        /// Градиент fl для нормали
                        let dfdx = (fl[idx+1] - fl[idx-1]) * inv_2dx
                        let dfdy = (fl[idx+nx] - fl[idx-nx]) * inv_2dy
                        let mag = sqrt(dfdx*dfdx + dfdy*dfdy) + tiny
                        
                        let nx_u = dfdx / mag ///[1]
                        let ny_u = dfdy / mag ///[1]
                        
                        /// Тепловой поток (2-й порядок по нормали к Tm)
                        /// Определяем направление "вглубь" жидкой фазы для градиента
                        let i_off = nx_u > 0 ? 1 : (nx_u < 0 ? -1 : 0)
                        let j_off = ny_u > 0 ? 1 : (ny_u < 0 ? -1 : 0)
                        
                        let dTdx = frontDerivative(Tm, T[idx], T[self.idx(i-i_off,j)], inv_2dx)
                        let dTdy = frontDerivative(Tm, T[idx], T[self.idx(i,j-j_off)], inv_2dy)
                        
                        q_local = lambda * abs(dTdx * nx_u + dTdy * ny_u)
                        let area_local = mag * dx * dy
                        
                        totalQ += q_local * area_local
                        totalArea += area_local
                    }
                }
            }
        }
        
        // При активном процессе плавления
            
        // Пересчёт адаптивного шага плавления (CFL-melt)
        updateAdaptiveMeltDt()
            
        // Обновление пористой среды (фазы) и температуры
        updatePhase(T, fl)
        // Вычисление  rx avg  [1] и  V melt avg [1/s]
        updateMeltWidth()

        // Конвективный приток/отток тепла
        q_conv = averageConvHeatFlux(T, u, v, x, y, 1.0, 1.0)

        /// Усреднение по высоте
        let qAvg_hot = abs(totalQ_hot/counterY) + q_conv
        let qAvg_cold = abs(totalQ_cold/counterY)
         
        // Альтернативный расчет для q_front 2-го порядка
        if params.useNormalFrontDeriv {
            /// Усреднение по площади фронта
            let q_avg_front = totalQ/totalArea
                
            /// Тепловой поток на фронте + твердые включения [W/m²]
            let qFront = q_front /// для сравнения с уже вычисленным
            q_front = q_avg_front
            print(#function, step, qFront, q_front)
        }
            
        // Тепловые потоки на левой и правой границе [W/m²]
        // Начальные потоки на обоих границах равны
        heatFluxW = step == 0 ? q_init : qAvg_hot
        heatFluxE = step == 0 ? q_init : allowMelt ? q_front : qAvg_cold
                    
        // КПД плавления <qCold>/<qHot> [%]
        heatDiff = updateHeatDiff(heatFluxW, heatFluxE)
            
    }
    }}}}}}///ptr

    /// Определение границы (фронта) плавления по координатам j, i
    @inline(__always)
    private func isInterface(_ idx: Int, _ lf: Mutable) -> Bool {
        let val = lf[idx]
        if val > 0.001 && val < 0.999 { return true }
        /// Проверка соседей на резкий переход (актуально для чистых веществ)
        if (val > 0.5 && (lf[idx+1] < 0.5 || lf[idx+nx] < 0.5 || lf[idx-1] < 0.5 || lf[idx-nx] < 0.5)) { return true }
        return false
    }

}
