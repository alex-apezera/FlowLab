//
//  SimulationState.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 13.11.2025.
//

//MARK: - State data model for a simulation

/// Состояние решения для сохранения одного кадра  в файл Истории
struct SimulationState: Codable, Sendable {
    var t: Double = 0.0, t_melt_phys = 0.0
    var q_sum = 0.0, W_sum = 0.0, Nu_sum = 1.0
    var dt: Double = 0.001, dTime: Double = 0.001
    var step: Int = 0
    var rx: [Double] = []
    var rx_avg: Double = 1.0, rx_avg_old: Double = 1.0
    var V_melt_avg: Double = 0.0
    var gravityAngle: Double = 0.0
    var temperature: [Double] = []
    var velocityX: [Double] = []
    var velocityY: [Double] = []
    var pressure: [Double] = []
    var liquidFraction: [Double] = []
    var isStone: [UInt8] = []
    var q_coldWall: [Double] = []
    var q_hotWall: [Double] = []
    var timePoints: [Double] = []
    var temperatureHotWall: [Double] = []
    var temperatureVolume: [Double] = []
}
/// Состояние полей фазы и температуры для записи в файл
struct SimulationStateLiquidFraction: Codable, Sendable {
    let liquidFraction: [Double]
    let T: [Double]
}
