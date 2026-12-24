//
//  displayParams.swift
//  FlowLab
//
//  Created by Алексей Езерский on 23.12.2026.
//
import SwiftUI
extension Visualizator {
    
    /// Отображение параметров плавления
    func displayParams(_ initTime: Double,_ fullTime: Double, _ dTime: Double, _ avg: Double, _ min: Double, _ max: Double, _ V_front: Double) -> some View {
        HStack {
            let ALE = !solver.useEnthalpyMethod
            let delta = ALE ? "δ₀" : "W₀"
            let dimW = realSize ? "[mm]" : ""
            let width = ALE
            ? (realSize ? "δ̄" : "δ̄/δ₀")
            : (realSize ? "W̄" : "W̄/W₀")
            let dimH = realSize ? "[mm/h]" : "[%/h]"
            let form = realSize ? "%.1f" : "%.2f"
            let initW = solver.initMeltWidth * 1000
            let widthAvg = realSize ? initW * avg : avg
            let minW = realSize ? initW * min : min
            let maxW = realSize ? initW * max : max
            let frontVel = 3600 * (realSize ? initW * V_front : V_front * 100)
            let esti = solver.meltingTime(from: solver.initMeltWidth * avg)
            
            Button {realSize.toggle()}
            label: {Text("Width:").bold().underline(false)}
                .keyboardShortcut("f", modifiers: [])
            
            Text("\(delta) \(initW, specifier: "%.0f")mm,")
            Text("\(width) \(widthAvg, specifier: form)")
            Text("(min \(minW, specifier: form),")
            Text("max \(maxW, specifier: form))\(dimW);")
            Text("gain:").bold()
            Text("\(frontVel, specifier: "%.2f")\(dimH).")
            Text("Time:").bold()
            Text("init \(formattedTime(initTime)),")
            Text("full \(formattedTime(fullTime)),")
            Text("pure \(formattedTime(fullTime-initTime)),")
            Text("step \(dTime, specifier: "%.2f")s.")
            Text("Esimation \(formattedTime(esti)).")
        }
    }
}
