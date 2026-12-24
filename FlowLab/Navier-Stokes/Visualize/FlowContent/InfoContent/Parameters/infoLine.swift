//
//  infoLine.swift
//  FlowLab
//
//  Created by Алексей Езерский on 23.12.2026.
//
import SwiftUI
extension Visualizator {
    
    /// Статистика о ходе решения
    var infoLine: some View {
        HStack {
            Text("Process.").bold().font(.body)
            Text("Start \(timerManager.formattedStartDate())")
            Text("Spent \(timerManager.formattedElapsedTime())")
            Text("Memory \(SystemMonitor.getMemoryUsage, specifier: "%3.0f")Mb  CPU \(SystemMonitor.getCPUUsage, specifier: "%3.0f")%")
                .padding(.trailing, 20)
            Text("Frames \(history.frames.count, specifier: "%3d")")
            if isSolving || history.frames.isEmpty {
                // Режим решения - используем текущие данные solver
                Text("step \(solver.step, specifier: "%04d")")
                Text("t \(solver.t, specifier: "%3.2f")[s]")
                rabbit
            } else {
                // Режим истории - используем выбранный кадр
                let frameIndex = min(currentFrameIndex, history.frames.count-1)
                let historyFrame = history.frames[frameIndex]
                Text("step \(historyFrame.step, specifier: "%04d")")
                Text("t \(historyFrame.t, specifier: "%3.2f")[s]")
                Text("Δt \(historyFrame.dt, specifier: "%0.5f")[s]")
            }
        }
    }
}
