//
//  updateMeltWidth.swift
//  FlowLab
//
//  Created by Алексей Езерский on 14.06.2026.
//
//MARK: - Relative volume of the melt, rate of its increase

extension NavierStokesSolver {
    
    /// Относительные объём (толщина) расплава W̄/W₀, δ̄/δ₀ [1] и скорость его приращения [1/s]
    func updateMeltWidth() {
        
        // проверка режима (плавление или нет)
        guard allowMelt else { rx_avg = 1; V_melt_avg = 0; return }
        
        // лимит прироста относительного объёма W̄/W₀
        let maxIncrement = 0.05, dTime = self.dTime
        
        // запомнить предыдущий объём
        rx_avg_old = rx_avg
        
        // новый, текущий объём
        rx_avg = useEnthalpyMethod ?
        liquidWidth(liquidFraction, rx,  rx_avg).avg :
        calculateAverageByHeight(value: rx)
        
        // прирост отностительного объёма не более  maxIncrement
        if rx_avg - rx_avg_old > maxIncrement {
            rx_avg = rx_avg_old + maxIncrement }
        
        // скорость приращения жидкой фазы [1/s]
        V_melt_avg = dTime > 1e-5 ? (rx_avg-rx_avg_old)/dTime : 0
    }
}
