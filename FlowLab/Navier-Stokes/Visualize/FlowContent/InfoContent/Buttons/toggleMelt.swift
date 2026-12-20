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
            .help("Start melting: m")
    }
    
}
