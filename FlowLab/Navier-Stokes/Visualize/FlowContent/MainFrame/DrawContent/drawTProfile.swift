//
//  drawTProfile.swift
//  FlowLab
//
//  Created by Алексей Езерский on 21.12.2026.
//

//MARK: - Temperature profile plot

import SwiftUI
extension Visualizator {
    
    /// График профиля температуры в горизонтальном сечении
    @ViewBuilder var drawTProfile: some View {
        
        if isSolving || history.frames.isEmpty {
            
            let temperature = unflattenIdiomatic(flatArray: solver.T, nx: solver.nx, ny: solver.ny)
            TemperaturePlotView(x: solver.x, y: solver.y, T: temperature, avgTemp: solver.avgTemp)
            
        } else {
            
            let frameIndex = min(currentFrameIndex, history.frames.count-1)
            let historyFrame = history.frames[frameIndex]
            
            let temperature = unflattenIdiomatic(flatArray: historyFrame.temperature, nx: solver.nx, ny: solver.ny)
            TemperaturePlotView(x: solver.x, y: solver.y, T: temperature, avgTemp: historyFrame.temperatureVolume.last ?? solver.avgTemp)
            
        }
    }
}
