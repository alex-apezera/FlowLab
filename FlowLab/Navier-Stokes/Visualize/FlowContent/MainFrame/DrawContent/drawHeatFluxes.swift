//
//  drawHeatFluxes.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 18.11.2025.
//
//MARK: - Heat fluxes on boundaries q̄(time)

import SwiftUI
extension Visualizator {
    
    /// График для  тепловых потоков  на границах
    @ViewBuilder var drawHeatFluxes: some View {
        let headerQ = "Average heat fluxes on boundaries"
        let titleQ = "q̄ = λ・dT/dx [W/m²]"

        let initTime = solver.initialTime
        if isSolving || history.frames.isEmpty {
            // Режим решения: используем текущие данные
            let time = solver.fullMeltingTime
            let timeFirst = initTime + (solver.timePoints.first ?? initTime)
            
            heatFluxPlot(solver.q_coldWall, solver.q_hotWall, time, timeFirst, header: headerQ, title: titleQ)
            
        } else {
            // Режим истории: используем выбранный кадр
            let frameIndex = min(currentFrameIndex, history.frames.count-1)
            let historyFrame = history.frames[frameIndex]
            let time = solver.allowMelt ? historyFrame.t_melt_phys + initTime : historyFrame.t
            let timeFirst = initTime + (historyFrame.timePoints.first ?? initTime)
            
            heatFluxPlot(historyFrame.q_coldWall, historyFrame.q_hotWall, time, timeFirst, header: headerQ, title: titleQ)
        }
        
    }
}
