//
//  initialize.swift
//  Navier-Stokes
//
//  Created by Алексей Езерский on 21.02.2026.
//
//MARK: - Initial parameters State

extension NavierStokesSolver {
    
    /// Исходное состояние параметров решения
    func initialize () {
        dt = dt_init; step = 0; iterations = 0; t = 0;
        rx_avg = 1.0; rx_avg_old = 1.0; V_melt_avg = 0.0
        params.relaxationFactor = relaxationFactor
        params.maxIterations = maxIterations
        adaptiveDtMelt = dt
        
        // Интегральные характеристики
        let q = q_init
        t_melt_phys = 0.0; delta_bar = initMeltWidth; q_front = q; q_sum = 0; q_bar_step = q; q_double = q; W_sum = 0
        Nu_sum = 0; Nu_int = 1; Nu_q = 1
        
        // Вычисление h - единого шага для квадратной сетки для EPM
        if useEnthalpyMethod { calculateGridStep() }
        
        // Начальная толщина расплава δ₀, W₀ [m] для ALE
        if !useEnthalpyMethod { params.initMeltWidth = Lx }
        
    }
    
}
