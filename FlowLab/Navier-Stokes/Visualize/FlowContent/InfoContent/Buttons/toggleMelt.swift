//
//  ToggleMelt.swift
//  FlowLab
//
//  Created by Алексей Езерский on 20.12.2026.
//

import SwiftUI
extension Visualizator {
    
    /// Activate/deactivate melting process
    var toggleMelt: some View {
        Toggle("Melt", isOn: $solver.params.allowMelt).clipMode()
            .keyboardShortcut("m", modifiers: [])
            .help("M: ON/OFF melting process")
            .onChange(of: solver.params.allowMelt) { _, newValue in
                if newValue {
                    if solver.latentHeat >= 1e6 { solver.params.allowMelt = false }
                    else { solver.params.startMeltingStep = 0 }
                } else {
                    solver.params.startMeltingStep =  1000000
                }
            }
    }
    
}
