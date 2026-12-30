//
//  BetaWater.swift
//  FlowLab
//
//  Created by Алексей Езерский on 30.12.2026.
//

//MARK: - Spline for expansion coefficient fjr a water substance

import Foundation
extension NavierStokesSolver {
    
    /// Вычисления β(T) для воды
    ///
    ///  BetaWater — β(T) для воды, явная схема (нужна только β, β′ не требуется)
    ///    T <   0 : кламп на β(0)
    ///    0 ≤ T ≤ 20 : естественный кубический сплайн по узлам 0-4-10-15-20
    ///    T >  20 : кубический полином  β = a0 + a1·T + a2·T² + a3·T³
    struct BetaWater {

        // == Диапазон 0…20 °C: узлы сплайна ==
        static let nodesT: [Double] = [0.0, 4.0, 10.0, 15.0, 20.0]
        static let nodesB: [Double] = [
            -6.8e-5,   // 0 °C
             0.0,      // 4 °C  (минимум плотности)
             8.8e-5,   // 10 °C
             1.51e-4,  // 15 °C
             2.07e-4   // 20 °C
        ]

        // == Диапазон T > 20 °C: кубический полином ==
        // β(T) = c0 + c1·T + c2·T² + c3·T³
        static let cubicC: (Double, Double, Double, Double) = (
            -9.0e-5,     // c0
             1.4e-5,     // c1
            -2.0e-7,     // c2
             4.0e-9      // c3
        )

        // Коэффициенты сплайна по отрезкам: β = a + b·dt + c·dt² + d·dt³
        private let a: [Double]
        private let b: [Double]
        private let c: [Double]
        private let d: [Double]
        private let tLeft: [Double]

        init() {
            let x = BetaWater.nodesT
            let y = BetaWater.nodesB
            let n = x.count
            let m = n - 1

            // Шаги
            var h = [Double](repeating: 0, count: m)
            for i in 0..<m { h[i] = x[i+1] - x[i] }

            // Вторые производные M[i], M[0] = M[n-1] = 0 (естественный сплайн)
            var M = [Double](repeating: 0, count: n)
            if n > 2 {
                let k = n - 2
                var lower = [Double](repeating: 0, count: k)
                var diag  = [Double](repeating: 0, count: k)
                var upper = [Double](repeating: 0, count: k)
                var rhs   = [Double](repeating: 0, count: k)

                for i in 0..<k {
                    let j = i + 1
                    lower[i] = h[j-1]
                    diag[i]  = 2.0 * (h[j-1] + h[j])
                    upper[i] = h[j]
                    rhs[i]   = 6.0 * ((y[j+1] - y[j]) / h[j]
                                    - (y[j] - y[j-1]) / h[j-1])
                }

                // Томас (прямой ход)
                var cp = [Double](repeating: 0, count: k)
                var dp = [Double](repeating: 0, count: k)
                cp[0] = upper[0] / diag[0]
                dp[0] = rhs[0]   / diag[0]
                if k > 1 {
                    for i in 1..<k {
                        let den = diag[i] - lower[i] * cp[i-1]
                        cp[i] = (i < k - 1) ? upper[i] / den : 0.0
                        dp[i] = (rhs[i] - lower[i] * dp[i-1]) / den
                    }
                }
                // Обратный ход
                var Msol = [Double](repeating: 0, count: k)
                Msol[k-1] = dp[k-1]
                if k > 1 {
                    for i in stride(from: k-2, through: 0, by: -1) {
                        Msol[i] = dp[i] - cp[i] * Msol[i+1]
                    }
                }
                for i in 0..<k { M[i+1] = Msol[i] }
            }

            // Коэффициенты по отрезкам
            var aa = [Double](repeating: 0, count: m)
            var bb = [Double](repeating: 0, count: m)
            var cc = [Double](repeating: 0, count: m)
            var dd = [Double](repeating: 0, count: m)
            for i in 0..<m {
                let hi = h[i]
                aa[i] = y[i]
                bb[i] = (y[i+1] - y[i]) / hi - hi * (2.0 * M[i] + M[i+1]) / 6.0
                cc[i] = M[i] / 2.0
                dd[i] = (M[i+1] - M[i]) / (6.0 * hi)
            }
            self.a = aa
            self.b = bb
            self.c = cc
            self.d = dd
            self.tLeft = Array(x.dropLast())
        }

        /// β(T), K⁻¹.  T в °C.
        @inline(__always)
        func beta(_ T: Double) -> Double {

            // T > 20 → кубический полином
            if T > 20.0 {
                let (c0, c1, c2, c3) = BetaWater.cubicC
                return c0 + T * (c1 + T * (c2 + T * c3))   // Horner
            }

            // T < 0 → кламп
            if T <= 0.0 { return BetaWater.nodesB[0] }

            // 0 < T ≤ 20 → сплайн
            let x = BetaWater.nodesT
            var i = 0
            if      T < x[1] { i = 0 }
            else if T < x[2] { i = 1 }
            else if T < x[3] { i = 2 }
            else             { i = 3 }   // до 20 включительно

            // Horner
            let dt = T - tLeft[i]
            return a[i] + dt * (b[i] + dt * (c[i] + dt * d[i]))
        }
    }

    //  Проверка: непрерывность, стыковка, значения на диапазоне
//
//    let bw = BetaWater()
//
//    print("Проверка на узлах и в промежутках:")
//    print(String(format: " %6s | %14s", "T,°C", "β, 10⁻⁴ K⁻¹"))
//    print("--------+----------------")
//    for T in [0.0, 2.0, 4.0, 7.0, 10.0, 12.5, 15.0, 17.5, 19.99, 20.0,
//              20.01, 22.0, 25.0, 30.0, 35.0, 40.0] {
//        print(String(format: " %6.2f | %14.4f", T, bw.beta(T) * 1e4))
//    }
//
//    print("\nСтыковка около T = 20 °C:")
//    let eps = 1e-6
//    print(String(format: " β(20 - %.0e) = %.6e   β(20 + %.0e) = %.6e   скачок = %.2f %%",
//                 eps, bw.beta(20.0 - eps),
//                 eps, bw.beta(20.0 + eps),
//                 100.0 * (bw.beta(20.0 + eps) - bw.beta(20.0 - eps)) / bw.beta(20.0)))
//
    
}
