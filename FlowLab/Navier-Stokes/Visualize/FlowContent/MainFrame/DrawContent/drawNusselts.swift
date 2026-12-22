//
//  drawNusselts.swift
//  FlowLab
//
//  Created by Алексей Езерский on 22.12.2026.
//

//MARK: - Heat fluxes on boundaries q̄(time)

import SwiftUI
extension Visualizator {
    
    /// График для  тепловых потоков  на границах
    @ViewBuilder var drawNusselts: some View {
        let headerNu = "Nusselt numbers from heat fluxes on boundaries"
        let titleNu = "Nu = q̄・W̄/(λ・ΔT)"
        let initTime = solver.initialTime
                
        if isSolving || history.frames.isEmpty {
            // Режим решения: используем текущие данные
            let time = solver.fullMeltingTime
            let timeFirst = initTime + (solver.timePoints.first ?? initTime)
            let W_avg = solver.meltWidth
            
            let Nu_W = solver.getNuFromQ(heatFlux: solver.q_hotWall, W_avg, T_wall: solver.T_ref)
            let Nu_E = solver.getNuFromQ(heatFlux: solver.q_coldWall, W_avg, T_wall: solver.T_melt)
            
            heatFluxPlot(Nu_W, Nu_E, time, timeFirst, header: headerNu, title: titleNu)
            
        } else {
            // Режим истории: используем выбранный кадр
            let frameIndex = min(currentFrameIndex, history.frames.count-1)
            let historyFrame = history.frames[frameIndex]
            let time = solver.allowMelt ? historyFrame.t_melt_phys + initTime : historyFrame.t
            let timeFirst = initTime + (historyFrame.timePoints.first ?? initTime)
            
//            let W_avg = solver.liquidWidth(historyFrame.liquidFraction, historyFrame.rx, historyFrame.rx_avg).avg
            
            let W_avg = solver.initMeltWidth * historyFrame.rx_avg

            let Nu_W = solver.getNuFromQ(heatFlux: historyFrame.q_hotWall, W_avg, T_wall: solver.T_ref)
            let Nu_E = solver.getNuFromQ(heatFlux: historyFrame.q_coldWall, W_avg, T_wall: solver.T_melt)
            
            heatFluxPlot(Nu_W, Nu_E, time, timeFirst, header: headerNu, title: titleNu)

        }
        
    }
    
}
