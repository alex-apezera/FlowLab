//
//  parametersInfo.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 18.07.2025.
//
//MARK: Monitoring task parameters

import SwiftUI
extension Visualizator {
    
    /// Мониторинг параметров задачи.
    var parametersInfo: some View {
        VStack(alignment: .leading, spacing: 10) {
            methodsInfo
            numbers
            substance
            if solver.allowMelt { meltInfo }
            infoLine
        }
        .font(.system(.footnote, design: .monospaced))
        .padding(.horizontal)
    }
    
    /// Методы, геометрия, опции
    private var methodsInfo: some View {
        HStack {
            let epm = solver.useEnthalpyMethod
            let conc = solver.useConcurrence
            let pd = solver.useParallelDiffusion
            let pp = solver.useParallelPressure
            let ste = solver.useStephanScheme
            let adr = solver.useAdaptiveRelax
            let ws = solver.params.windSpeed*1000
            let wa = solver.params.windAngle
            let wt = solver.params.windDeltaTemp
            let sink = solver.params.leftSink
            let width = solver.useEnthalpyMethod ? solver.params.Lx * 1000 : solver.params.Lx * 1000 * solver.Rx
            let height = solver.params.Ly * 1000
            Text("Solve. ").bold().font(.body)
            Text("Method:").bold()
            Text("\(epm ? "EPM" : "ALE").")
            Text("Domain. ").bold().font(.body)
            Text("Size width・height [mm]:").bold()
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
            if ste { Text("Ste scheme is ON. ") }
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
    
    /// Числа подобия
    private var numbers: some View {
        HStack {
            Text("Numbers.").bold().font(.body)
                        
            // Всплывающее окно-инфо по формулам и обозначениям
            Button { withAnimation(.easeInOut(duration: 0.5)) {notationMark.toggle()}
            } label: {
                Image(systemName:  "questionmark.square")
            }
            .keyboardShortcut("/", modifiers: [.option])
            .help("⌥ + ?: Notation info")
            
            Text("Ra:").bold()
            Text("\(solver.Ra, specifier: "%.3e"),")
            Text("Re: \(solver.Re, specifier: "%.3e"),")
            Text("Pr: \(solver.Pr, specifier: "%.2f"),")
            if solver.allowMelt {
                Text("Ste: \(solver.Ste, specifier: "%.2f"),")
                Text("Fo: \(solver.Fo, specifier: "%.2f"),")
                
                Text("Nu_int:").bold()
                Text("\(solver.Nu_int, specifier: "%.2f").")
                Text("Nu_q:").bold()
                Text("\(solver.Nu_q, specifier: "%.2f").")
                Text("q̄:").bold()
                Text("\(solver.q_bar_step, specifier: "%.2f")[W/m²],")
                Text("q̄':").bold()
                Text("\(solver.q_double, specifier: "%.2f")[W/m²],")
                Text("δ̄'=W̄':").bold()
                Text("\(solver.delta_bar*1000, specifier: "%.1f")[mm]")
            }
        }
    }
    
    /// Праметры вещества и температуры
    private var substance: some View {
        HStack {
            let value = solver.params.heatingValue

            Text("Substance. ").bold().font(.body)
            Text("\(solver.substance.properties.name):").bold()
            Text("T₀ \(solver.T_melt, specifier: "%.1f")ºC,")
            switch solver.params.heatingType {
            case .temperature:
                Text("ΔT \(value, specifier: "%.1f")ºC,")
            case .heatFlux:
                Text("q₀ \(value, specifier: "%.1f")[W/m²],")
            }
            Text("α \(solver.alpha, specifier: "%.2e")[m²/s],")
            Text("β \(solver.beta, specifier: "%.1e")[K⁻¹],")
            Text("ν \(solver.nu, specifier: "%.2e")[m²/s],")
            Text("λ \(solver.lambda, specifier: "%.2f")[W/(m·K)],")
            Text("ρ \(solver.rho, specifier: "%.2f")[kg/m³],")
            if solver.allowMelt {
                Text("Lₕ \(solver.latentHeat, specifier: "%.2e")[W·s/kg].")
            }
        }
    }
    
    /// Параметры процесса плавления
    private var meltInfo: some View {
        HStack {
            if solver.latentHeat < 1e6 /*&& solver.step > 0*/ {
                Text("Melting. ").bold().font(.body)
                if isSolving || history.frames.isEmpty {
                    // Режим решения: используем текущие данные
                    let (avg, min, max) = solver.liquidWidth(solver.liquidFraction, solver.rx, solver.rx_avg)
                    displayParams(solver.initialTime, solver.fullMeltingTime, solver.dTime, avg, min, max, solver.V_melt_avg)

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

    /// Отображение параметров плавления
    private func displayParams(_ initTime: Double,_ fullTime: Double, _ dTime: Double, _ avg: Double, _ min: Double, _ max: Double, _ V_front: Double) -> some View {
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
//            let esti = solver.meltingTime(from: solver.initMeltWidth * avg)
            
            Button {realSize.toggle()}
            label: {Text("Width:").bold().underline(false)}
                .keyboardShortcut("f", modifiers: [])

            Text("\(delta) \(initW, specifier: "%.0f")mm,")
            Text("\(width) \(widthAvg, specifier: form)")
            Text("(min \(minW, specifier: form),")
            Text("max \(maxW, specifier: form))\(dimW);")
            Text("rise:").bold()
            Text("\(frontVel, specifier: "%.2f")\(dimH).")
            Text("Time:").bold()
            Text("init \(formattedTime(initTime)),")
            Text("full \(formattedTime(fullTime)),")
            Text("pure \(formattedTime(fullTime-initTime)).")
//            Text("Approx full \(formattedTime(esti)).")
            Text("step \(dTime, specifier: "%.2f")s.")
        }
    }
    
    /// Статистика о ходе решения
    private var infoLine: some View {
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
