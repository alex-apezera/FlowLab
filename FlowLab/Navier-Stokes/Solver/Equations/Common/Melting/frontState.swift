//
//  frontState.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 16.02.2026.
//
//MARK: - Calculation of characteristics at vertical cavity boundaries (EPM)

extension NavierStokesSolver {
    
    /// Вычисление характеристик и тепловых потоков на стенках и фронте плавления (EPM)
    func frontState(_ heatFluxW: inout Double, _ heatFluxE: inout Double, _ heatDiff: inout Double)  {
        
        // Solver parameters
        let dx = h, inv_dx = 1/2/dx
//        let meltCoef = rho * latentHeat * dx /// [W•s/m²]
        var q_conv = 0.0

        // Aux parameters
        var totalQ_hot = 0.0,  totalQ_cold = 0.0
        var counterY = 0.0
 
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
                dTdx_hot = frontDerivative(T[idxW], T[idxW+1], T[idxW+2], inv_dx)/// на горячей стенке
                dTdx_cold = frontDerivative(T[idxE], T[idxE-1], T[idxE-2], inv_dx)/// на холодной стенке
            } else {
                /// аппроксимация первого порядка по двум точкам P²
                dTdx_hot = (T[idxW] - T[idxW+1]) / dx
                dTdx_cold =  (T[idxE] - T[idxE-1]) / dx
            }

            // Наκопители
            totalQ_hot += abs(lambda_hot * dTdx_hot)
            totalQ_cold += abs(lambda_cold * dTdx_cold)
            counterY += 1
            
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
 
        // Тепловые потоки на левой и правой границе [W/m²]
        // Начальные потоки на обоих границах равны
        heatFluxW = step == 0 ? q_init : qAvg_hot
            heatFluxE = step == 0 ? q_init : allowMelt ? q_front : qAvg_cold
                    
        // КПД плавления <qCold>/<qHot> [%]
        heatDiff = updateHeatDiff(heatFluxW, heatFluxE)
            
    }
    }}}}}}///ptr
}
