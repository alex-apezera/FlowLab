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
    
}
