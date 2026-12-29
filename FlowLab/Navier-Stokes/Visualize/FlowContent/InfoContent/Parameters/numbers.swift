//
//  numbers.swift
//  FlowLab
//
//  Created by Алексей Езерский on 23.12.2026.
//
import SwiftUI
extension Visualizator {
    
    /// Числа подобия
    var numbers: some View {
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
                
                Text("Nu':").bold()
                Text("\(solver.Nu_int, specifier: "%.2f"),")
                Text("Nu_q:").bold()
                Text("\(solver.Nu_q, specifier: "%.2f"),")
                Text("q̄:").bold()
                Text("\(solver.q_bar_step, specifier: "%.2f")[W/m²],")
                Text("q̄':").bold()
                Text("\(solver.q_double, specifier: "%.2f")[W/m²],")
                Text("δ̄'≡W̄':").bold()
                Text("\(solver.delta_bar*1000, specifier: "%.1f")[mm].")
            } else {
                let q_bar_hot = solver.q_hotWall.last ?? 1.0
                let q_bar_cold = solver.q_coldWall.last ?? 1.0
                let Nu_hot = solver.Nu(q: q_bar_hot)
                let Nu_cold = solver.Nu(q: q_bar_cold)
                Text("Nu₀:").bold()
                Text("\(Nu_hot, specifier: "%.2f"),")
                Text("Nu₁:").bold()
                Text("\(Nu_cold, specifier: "%.2f"),")
                Text("q̄₀:").bold()
                Text("\(q_bar_hot, specifier: "%.2f")[W/m²],")
                Text("q̄₁:").bold()
                Text("\(q_bar_cold, specifier: "%.2f")[W/m²].")
                
            }
        }
    }
}
