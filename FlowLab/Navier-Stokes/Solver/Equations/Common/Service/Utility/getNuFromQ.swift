//
//  getNuFromQ.swift
//  FlowLab
//
//  Created by Алексей Езерский on 22.12.2026.
//

extension NavierStokesSolver {
    
    func getNuFromQ(heatFlux: [Double], _ W_avg: Double, T_wall: Double) -> [Double] {
        
        var Nu = heatFlux
        let count = Nu.count
        for iTime in 0..<count {
            Nu[iTime] = heatFlux[iTime] * W_avg / (lambda(T_wall) * deltaT)
        }
        return Nu
    }
}
