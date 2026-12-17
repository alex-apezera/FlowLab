//
//  heatGainPtr.swift
//  FlowLab
//
//  Created by Алексей Езерский on 08.05.2026.
//
//MARK: - Diffusion increase in heat flux on melting front

extension NavierStokesSolver {
    
    /// Диффузионный  прирост теплового потока [W/m²], C⁰
    @inline(__always)
    func heatGainPtr(_ r: Int, _ c: Int, _ dn: Double, _ lambda: Double, _ l_sol: Double, useTCurrent: Bool = false, T: Mutable, liquidFraction: Mutable) -> Double {
        
        ///  Использовать текущую температуру или температуру плавления?
        let currentIdx = idx(c, r)
        let T_current = useTCurrent ? T[currentIdx] : T_melt
                
        /// Проверяем 4 грани ячейки
        let neighbors = [(r, c+1), (r, c-1), (r+1, c), (r-1, c)]
        
        var totalHeatGain = 0.0
        for (nr, nc) in neighbors {
            // сосед в расплаве — контакт с жидкой фазой
            if liquidFraction[idx(nc,nr)] > 0.5 {
                let localT = T[idx(nc,nr)]
                let deltaT = localT - T_current

                /// Диффузионный вклад (Теплопроводность)  [W/m²]
                let q_diff = lambda * (deltaT / dn)
                                
//            totalHeatGain += max(0, q_diff)  ///только приход
                totalHeatGain += q_diff  ///знаковый поток
            }
        }
        return totalHeatGain /// [W/m²]
    }
    
    /// Диффузионный  прирост теплового потока [W/m²] + схема Стефана, C¹
    @inline(__always)
    func heatGainStePtr(_ r: Int, _ c: Int, _ dn: Double, _ k_liq: Double, _ k_sol: Double, useTCurrent: Bool = false, T: Mutable, liquidFraction: Mutable) -> Double {

        ///  Использовать текущую температуру или температуру плавления?
        let currentIdx = idx(c, r)
        let T_current = useTCurrent ? T[currentIdx] : T_melt
        
        /// Эффективная теплопроводность текущей ячейки
        let fl_current = liquidFraction[currentIdx]
        let k_current = fl_current * k_liq + (1 - fl_current) * k_sol
        
        /// Проверяем 4 грани ячейки
        let neighbors = [(r, c+1), (r, c-1), (r+1, c), (r-1, c)]

        var totalHeatGain = 0.0
        for (nr, nc) in neighbors {
            let nIdx = idx(nc, nr)
            let T_neighbor = T[nIdx]
            let fl_neighbor = liquidFraction[nIdx]
            
            let w = phaseWeight(fl_neighbor)
            if w <= 0 { continue } /// быстрый выход для полностью твёрдых
            
                /// Эффективная теплопроводность соседней ячейки
                let k_neighbor = fl_neighbor * k_liq + (1 - fl_neighbor) * k_sol
                
                /// Гармоническое среднее для границы между ячейками (СВМ/FVM)
                let k_interface = (2 * k_current * k_neighbor) / (k_current + k_neighbor)
                
                /// Поток через грань (направленный внутрь текущей ячейки)
                let q_face = k_interface*(T_neighbor-T_current)/dn
                
//                totalHeatGain += max(0, q_face)  ///только приход
                totalHeatGain += w * q_face  ///знаковый поток
        }
        
        return totalHeatGain /// [W/m²]
    }
    
    @inline(__always)
    func phaseWeight(_ fl: Double) -> Double {
        // 0 при fl <= 0.5 - w0, 1 при fl >= 0.5 + w0, гладко между
        let w0 = 0.25                 // полуширина переходной зоны (настройте)
        let lo = 0.5 - w0
        let hi = 0.5 + w0
        if fl <= lo { return 0 }
        if fl >= hi { return 1 }
        let x = (fl - lo) / (hi - lo)   // 0..1
        return x * x * (3 - 2 * x)      // smoothstep, C¹
    }


}
