//
//  drawPlotsContent.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 18.11.2025.
//
//MARK: - Temperature and heat flow graphs

import SwiftUI
extension Visualizator {
    
    /// Графики для температуры и тепловых потоков
    @ViewBuilder var drawPlotsContent: some View {
        let initTime = solver.initialTime
        if isSolving || history.frames.isEmpty {
            
            if selectedVisualization == 3 { /// T(x, Y=const)
                let temperature = unflattenIdiomatic(flatArray: solver.T, nx: solver.nx, ny: solver.ny)
                TemperaturePlotView(x: solver.x, y: solver.y, T: temperature, avgTemp: solver.avgTemp) }
            
            if selectedVisualization == 4 {/// q̄(time)
                let time = solver.fullMeltingTime
                let timeFirst = initTime + (solver.timePoints.first ?? initTime)
                heatFluxPlot(solver.q_coldWall, solver.q_hotWall, time, timeFirst) }
                        
        } else {
            let frameIndex = min(currentFrameIndex, history.frames.count-1)
            let historyFrame = history.frames[frameIndex]

            if selectedVisualization == 3 { /// T(x, Y=const)
                let temperature = unflattenIdiomatic(flatArray: historyFrame.temperature, nx: solver.nx, ny: solver.ny)
                TemperaturePlotView(x: solver.x, y: solver.y, T: temperature, avgTemp: historyFrame.temperatureVolume.last ?? solver.avgTemp) }
            
            if selectedVisualization == 4 {/// q̄(time)
                let time = solver.allowMelt ? historyFrame.t_melt_phys + initTime : historyFrame.t
                let timeFirst = initTime + (historyFrame.timePoints.first ?? initTime)

                heatFluxPlot(historyFrame.q_coldWall, historyFrame.q_hotWall, time, timeFirst)}
        }
    }
}
