//
//  meltInfo.swift
//  FlowLab
//
//  Created by Алексей Езерский on 23.12.2026.
//
import SwiftUI
extension Visualizator {
    
    /// Параметры процесса плавления
    var meltInfo: some View {
        HStack {
            if solver.latentHeat < 1e6 /*&& solver.step > 0*/ {
                Text("Melting. ").bold().font(.body)
                if isSolving || history.frames.isEmpty {
                    // Режим решения: используем текущие данные
                    let (avg, min, max) = solver.liquidWidth(solver.liquidFraction, solver.rx, solver.rx_avg)
                    let meltingTime = solver.t_melt_phys
                    let initTime = solver.initialTime
                    let fullTime =  meltingTime + initTime

                    displayParams(initTime, fullTime, solver.dTime, avg, min, max, solver.V_melt_avg)
                    
                } else {
                    // Режим истории: используем выбранный кадр
                    let frameIndex = min(currentFrameIndex, history.frames.count-1)
                    let historyFrame = history.frames[frameIndex]
                    let liquidFraction = historyFrame.liquidFraction
                    let rx = historyFrame.rx
                    let rx_avg = historyFrame.rx_avg
                    let (avg, min, max) = solver.liquidWidth(liquidFraction, rx, rx_avg)
                    let meltingTime = historyFrame.t_melt_phys
                    let initTime = solver.initialTime
                    let fullTime =  meltingTime + initTime
                    let dTime = historyFrame.dTime
 
                    displayParams(initTime, fullTime, dTime, avg, min, max, historyFrame.V_melt_avg)
                }
            }
        }
    }
}
