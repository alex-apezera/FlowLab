//
//  captureFrame.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 14.11.2025.
//
// MARK: - Capture the frame for current session

extension NavierStokesSolver {
        
    /// Функция  накопления кадров текущего сеанса
    func captureFrame() -> HistoryFrame {
        return HistoryFrame(
            t: t, t_melt_phys: time,
            q_sum: q_sum, W_sum: W_sum, Nu_sum: Nu_sum,
            dt: dt, dTime: dTime,
            step: step,
            rx: rx,
            rx_avg: rx_avg, rx_avg_old: rx_avg_old,
            V_melt_avg: V_melt_avg,
            gravityAngle: gravityArrowAngle,
            temperature: T,
            velocityX: u,
            velocityY: v,
            pressure: p,
            liquidFraction: liquidFraction,
            isStone: isStone,
            q_coldWall: q_coldWall, q_hotWall: q_hotWall,
            timePoints: timePoints,
            temperatureHotWall: T_avg_hotWall,
            temperatureVolume: T_avg_volume,
            totalTimeElapsed: timerManager.totalTimeElapsed,
            startTime: timerManager.startTime
        )
    }
}
