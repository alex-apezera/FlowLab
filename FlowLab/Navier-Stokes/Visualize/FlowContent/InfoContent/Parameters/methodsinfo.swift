//
//  methodsinfo.swift
//  FlowLab
//
//  Created by Алексей Езерский on 23.12.2026.
//
import SwiftUI
extension Visualizator {
    
    /// Методы, геометрия, опции
    var methodsInfo: some View {
        HStack {
            let epm = solver.useEnthalpyMethod
            let conc = solver.useConcurrence
            let pd = solver.useParallelDiffusion
            let pp = solver.useParallelPressure
            let ste = solver.useStephanScheme
            let alt = solver.params.useNormalFrontDeriv
            let adr = solver.useAdaptiveRelax
            let ws = solver.params.windSpeed*1000
            let wa = solver.params.windAngle
            let wt = solver.params.windDeltaTemp
            let sink = solver.params.leftSink
            let width = solver.useEnthalpyMethod ? solver.params.Lx * 1000 : solver.params.Lx * 1000 * solver.Rx
            let height = solver.params.Ly * 1000
            let cN = alt ? "C²" : ste ? "C¹" : "C⁰"
            let melt = solver.allowMelt ? "front \(cN) is ON." : ""
            
            Text("Solve. ").bold().font(.body)
            Text("Method:").bold()
            Text("\(epm ? "EPM" : "ALE").")
            Text("Domain width・height [mm]:").bold()
            Text("\(width , specifier: "%.0f")x\(height, specifier: "%.0f").")
            Text("Grid:").bold()
            Text("\(solver.params.nx)x\(solver.params.ny), \(solver.useEnthalpyMethod ? "square" : "st= \(solver.stretch_x, specifier: "%.1f")x\(solver.stretch_y, specifier: "%.1f")").")
            if solver.params.useWind {
                Text("Wind:").bold()
                Text("speed \(ws, specifier: "%.0f")mm/s,")
                Text("direction \(wa, specifier: "%.0f")°,")
                Text("ΔT_in \(wt, specifier: "%.0f")°C,")
                Text(sink ? "left sink." : "top/bottom sink.")
            }
            if ste { Text("Walls P³, \(melt)") }
            else { Text("Walls P², \(melt)") }
            if adr { Text("Adaptive p-realax.") }
            if conc || pd || pp {
                Image(systemName: "cpu.fill")
                Text("\(solver.workerCount):")
                if conc { Text("conv, 𝐕 corr & div,") }
                if pd  { Text("diff,") }
                if pp { Text("press.") }
            }
            
        }
    }
}
