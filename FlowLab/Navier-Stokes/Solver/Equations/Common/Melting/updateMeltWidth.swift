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
        
        /// лимит прироста относительного объёма W̄/W₀
        let maxIncrement = 0.05

        // запомнить предыдущий объём
        rx_avg_old = rx_avg
        
        // новый, текущий объём
        rx_avg = useEnthalpyMethod ?
        liquidWidth(liquidFraction, rx,  rx_avg).avg :
        calculateAverageByHeight(value: rx)
        
        // прирост относительного объёма не более  maxIncrement
        if rx_avg - rx_avg_old > maxIncrement {
            rx_avg = rx_avg_old + maxIncrement }

        /// Tот же шаг, что и в updatePhase (adaptiveDtMelt), иначе скорость melt-объёма не согласована с приращением f
        let dtEff = max(adaptiveDtMelt, dTime)

        // скорость приращения жидкой фазы [1/s]
        V_melt_avg = dtEff > 1e-5 ? (rx_avg-rx_avg_old)/dtEff : 0
    }
}
