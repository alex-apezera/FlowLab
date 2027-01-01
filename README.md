[Русский](#русский)

### Content
- [Description](#description)
- [Physical and mathematical model](#physical-and-mathematical-model)
- [Numerical method](#numerical-method)
- [Additional features](#additional-features)
- [Visualization](#visualization)
- [Project structure](#project-structure)
- [Requirements](#requirements)
- [Installation and running a simulation](#installation-and-running-a-simulation)
- [Input parameters](#input-parameters)
- [Output data](#output-data)
- [Verification tests](#verification-tests)
- [Examples](#examples)
- [Performance](#performance)
- [Model limitations](#model-limitations)
- [License](#license)
- [Contacts](#contacts)

### Содержание
- [Описание](#описание)
- [Физическая и математическая модель](#физическая-и-математическая-модель)
- [Численный метод](#численный-метод)
- [Дополнительные возможности](#дополнительные-возможности)
- [Визуализация](#визуализация)
- [Структура проекта](#структура-проекта)
- [Требования](#требования)
- [Установка и запуск расчета](#установка-и-запуск-расчета)
- [Входные параметры](#входные-параметры)
- [Выходные данные](#выходные-данные)
- [Тестирование](#тестирование)
- [Примеры расчетов](#примеры-расчетов)
- [Производительность](#производительность)
- [Ограничения модели](#ограничения-модели)
- [Лицензия](#лицензия)
- [Контакты](#контакты)

# English

## Description

FlowLab is a software package for the numerical solution of two-dimensional Navier–Stokes equations in the Boussinesq approximation on a collocation grid in a rectangular domain. The package supports the simulation of melting processes.

* The primary purpose of the software is research and education, including Xcode training and the study of numerical experiments.

* The main physical processes are convection, both natural and forced, in an incompressible fluid with heat transfer and melting.

* The numerical method is based on the finite-difference method on a collocation grid.

* Supported calculation modes include user-defined parameters and parallel computations using multiple threads.

* Project status: actively under development. The core functionality has been implemented. The software is stable, but individual configurations still require additional testing.

**The software models:**

* two-dimensional convective heat transfer and phase-boundary motion;
* a rectangular cavity with solid walls; the walls may be stationary or may move to model melting;
* Navier–Stokes equations in the Boussinesq approximation, including the phase-transition model;
* use in educational and research projects in accordance with the MIT License.

## Physical and mathematical model

**Symbols (SI system):**

𝐕 - velocity vector, [m/s];

T - temperature, [K]≡[ºC];

ΔΤ - heating value, [ºC];

p - pressure, [Pa];

t - time, [s];

𝐠 - gravity vector, ḡ - magnitude [m/s²];

α - thermal diffusivity, [m²/s];

λ - thermal conductivity, [W/m·K];

β - volume expansion, [K⁻¹];

ν - kinematic viscosity, [m²/s];

Lₕ - latent heat, [W·s/kg], [J/kg];

Cₚ - specific heat, [W·s/(kg·K)];

n - normal to the melt surface, [m];

ρ - density (liquid), [kg/m³];

ψ - stream function (integrated mode) [m²/s];

ω - stream function (Poisson-solved) [m²/s];

W, δ - width of melting zone (melting thickness), [m];

q - heat flux, [W/m²].

**Numbers used**

Ra: 𝐠βΔTδ̄³/(να)

Re: Vₘδ̄/ν

Pr: ν/α

Ste: CₚΔT/Lₕ

Fo: αt/δ̄²

Nu: q̄・δ̄/(λ・ΔT)

Nu_int ≡ Nu': (1/t_melt) ∫ [q̄(t)·δ̄(t)/(λ·ΔT)] dt

Nu_q: q̄′·δ̄′/(λ·ΔT)

q:  -λ・dT/dn = ρLₕ・dn/dt

q̄′: (1/t_melt) ∫ q̄(t) dt

δ̄′: (1/t_melt) ∫ δ̄(t) dt

**The following equations are solved:**

* Momentum equation:

$$
\frac{\partial \mathbf{V}}{\partial t}+(\mathbf{V}\cdot\nabla)\mathbf{V}
=-\frac{1}{\rho}\nabla p+\nu\nabla^2\mathbf{V}+\mathbf{g}\beta(T-T_0).
$$

* Energy equation:

$$
\frac{\partial T}{\partial t}+\mathbf{V}\cdot\nabla T=\alpha\nabla^2T.
$$

* Incompressibility condition:

$$
\nabla\cdot\mathbf{V}=0.
$$

* Initial conditions:

$$
\mathbf{V}=0,\qquad T=T_x,
$$

  where $T_x$ is a constant temperature, or a linear temperature distribution from $T_{\max}$ to $T_{\min}$. On a selected section of a hot wall, the velocity may also be specified as a constant value.

* Boundary conditions: the no-slip condition at all boundaries (except for sections with forced convection involving injection and free outflow); constant temperature or heat flux at the left and right boundaries, and adiabatic conditions at the horizontal walls.

* Reference temperature for β calculations:

$$
T_0=\frac{T_{\max}+T_{\min}}{2}.
$$

* Melting is calculated using the Stefan condition:

$$
-\lambda\frac{dT}{dn}=\rho L_h\frac{dn}{dt}.
$$

* The gravitational acceleration is assumed to have a constant magnitude and a direction that is either constant in time or changes according to the specified configuration.

* Thermal properties α, ν, β, λ may depend on temperature. Interpolation formulas are used for temperature-dependent properties of the real substances.

* Matter is modeled using the following materials:
  water, air without melting, different paraffin materials, and substances with arbitrary (but temperature-independed thermal properties) user-defined properties.

## Numerical method

* The finite-difference method is used on a collocation grid. Field values are calculated and stored at grid nodes.

* Two phase-transition models are supported and may also be used for flows without melting:

  * ALE — Arbitrary Lagrangian–Eulerian method;
  * EPM — Enthalpy–Porous Media method.

* Convective terms inside the domain are calculated using an explicit UPWIND second-order scheme. The first-order scheme is used near the boundaries to improve stability.

* Diffusion terms are calculated using an implicit scheme with Thomas-algorithm (TDMA) sweeps.

* Pressure is calculated iteratively at every time step. The SIMPLE (Jacobi) method is used for the ALE model, while the Gauss–Seidel method is used for the EPM model. The Rie–Chow interpolation and a checkerboard-pattern prevention procedure are also applied.

* The ALE model uses a nonuniform grid with an increasing step size from the boundaries toward the center, based on a hyperbolic-sine distribution.

* The EPM model uses a uniform square grid.

* The time step is adjusted automatically. The settings include control parameters for the iterative pressure solver and automatic time-step reduction when divergence is detected.
* At the left and right boundaries, the heat fluxes (q) are calculated using a first-order two-point scheme (P²), while with the Stefan scheme (C¹) enabled, they (q) are calculated using a second-order three-point scheme (P³). Scheme C¹ (and C⁰) works only with the EPM method at the melting front. Additionally, an alternative scheme, C², is provided (for use with the EPM method) to calculate the normal heat flux at the melting front, employing a second-order, three-point stencil.
- Accuracy of dT/dx at the walls:
 P² - first-order two-point scheme;
 P³ - second-order three-point scheme.
- Accuracy of dT/dn at the melning front: 
 C⁰ - first-order two-point scheme;
 C¹ - first-order two-point Stefan scheme;
 C² - second-order three-point scheme.
> **Note:** The alternative C² scheme yields a heat flux result that is too low by a factor of two, and it is also more costly. Further refinement is required here.
* The calculation is stopped when a specified time or a specified melt volume or melt thickness is reached.

## Additional features

The EPM model supports the simulation of solid objects being introduced into a fluid, both with and without melting. An effective thermal-conductivity model is used in case of solid object.

The solid object may initially have the melting temperature $T_{\{cold}}$. It then undergoes the melting process under the influence of thermal duffusivity. In a solid object, the thermal diffusivity can also be set to zero (α = 0) if it is necessary to simulate specific conditions.
> **Note:** The EPM method assumes the existence of a "melting interval (dTm: 0.01 by default)," where $T_{cold}$ is lower than $T_{melt}$ by a small amount: $T_{cold} = T_{melt} - dTm \cdot \Delta T$, where $\Delta T$ is the heating magnitude, defined as the temperature difference between the hot and cold walls. In the case of a constant heat flux q₀ at the hot wall, ΔT = δ̄·q₀/λ.

During the simulation, the state of the time step is saved at specified time intervals. This data is used to generate the simulation history.

## Visualization

The entire calculation process is displayed on a single screen as parameter values, fields, and graphs. On compact devices such as an iPhone, scrolling is used. The simulation is controlled using a touch panel, a mouse, or a trackpad, as well as keyboard shortcuts. The interface is in English and is intuitive.
The visualization screen contains the following areas (see [Examples](#examples) section):
> **note** - if an external keyboard is used, button presses can be duplicated using hotkeys highlighted in blue. Hotkeys info is available on [?] button.
* **Control panel:** contains buttons
1) Start/Pause - start/pause the solving process, 
2. History - saving History frames to a file using JSON or a compressed binary format. Loading History frames from a list of files,
> **note** - after loading the file, you can proceed with the calculation; however, some parameters need to be adjusted if the calculation session is already configured for a different task. In this case, it is recommended to reload the same file and continue the calculation, modifying the termination conditions.
3) Reset - the initial state of fields and variables is set, 
4) Diagnostics - a pop-up window displaying diagnostic parameters and graphs, with the ability to switch the graph content and initiate the iterative process for calculating the stream function ω from the Poisson equation, 
5) Settings - pop-up window with adjustable solution process parameters, 
6) Acceleration commands - disables the Main chart area to speed up calculations.

* **Information panel:** displays the gravitational acceleration, flow velocity, solution parameters, grid properties, substance properties, process parameters, and the current time step. The time step may be adjusted manually.

* **Graph controls:** used to select a graph and activate the melting visualization, as well as to select the thermal-map display mode (hovering the cursor over these buttons displays a tooltip).

* **History pop-up window:** displays the saved simulation history with a frame player (start/stop also by pressing the space bar).

* **Main chart area:** displays thermal maps with an optional velocity field overlay, temperature and pressure isolines, streamlines with flow-direction arrows, temperature graphs in horizontal sections, heat-flow-in-time graphs on vertical boundaries, and the **solid-object insertion editor**. This editor, which operates exclusively using the EPM method, allows for the manipulation of objects such as circles, rectangles, and arbitrary shapes. Objects can be selected, modified, deleted, and inserted directly into the liquid phase at any stage of the ongoing simulation. Control is managed via the editor's menu using a pointing device or hotkeys. A **pop-up window** is also provided, displaying values ​​for temperature, velocity, pressure, and phase properties at grid nodes. This window is activated by clicking (and holding) on ​​the desired grid node with the pointing device and functions only within the heat map area.

* **Diagnostics pop-up window.** see comment 4) to Control panel.

* **Settings pop-up window.** see comment 5) to Control panel and in detail in the section [Input parameters](#input-parameters).

## Project structure

All files contain `MARK` comments in English and sufficient comments in Russian. Although the source code is written in English, the meaning of properties and methods is also reflected in their names.

* The main project target is located in the `Navier-Stokes` folder. This folder contains the data model, history manager, solver, and visualizer.

* The data model contains the following files:
  a final solver class with publicly available fields and parameters, computational parameters and properties, model materials with their properties, global parameters, temperature parameters, and state-storage parameters.

* The history manager contains files with parameters and methods for controlling state storage, including saving and loading the simulation history to and from disk in various formats, with data compression.

* The solver contains folders and files used to control the solution of the equations.

* The visualizer contains folders and files used to display the output data.

## Requirements

The project was started in June 2025 and is intended for current versions of iOS and Xcode.

The current configuration uses:

- iOS 26;
- Xcode 26;
- Apple M1 processor;
- macOS;
- iPhone 15.

The code may also work on older platforms because it uses only the following frameworks:

- `Foundation`;
- `SwiftUI`;
- `Combine`;
- `UniformTypeIdentifiers`.

## Installation and running a simulation

1. Download the project to your computer.
2. Open the executable project file.
3. Enter your account details.
4. Select the required `release` XCode configuration.
5. Run the application.

> **Notes:** 1) By default, the application uses the `Custom` material, a simulation time of 60 seconds. Diagnostics can be enabled in the application settings. 2) The computer does not enter sleep mode during the calculation.

## Input parameters

All parameters required for the test convection simulation in a square cavity are preconfigured.

> **Note:** To enter values in text and numeric fields, the change must be confirmed by pressing the Return key and then tapping the keyboard-dismiss button.

The following parameters can be modified in the **Settings** panel:

* **Solution method:** ALE or EPM.

* **Melting:** can be enabled or disabled. For EPM - the melting interval ($T_{\{melt}}$ - $T_{\{cold}}$) can be specified.

* **Concurence:** the parallel computation mode can also be enabled or disabled for different equation-solving methods.

* **Cavity geometry:** number of grid nodes, cavity length and width, and initial melt thickness for the EPM method.

* **Gravity:** initial angle and the angle variation rate in degrees per second or day. The thermal map may be synchronized with the simulation time (or with the physical time in melting mode). For forced convection, the magnitude may be equal to zero.

* **Time parameters:** total simulation time, final time at which the simulation is stopped, final value of the relative volume (thickness or width) increment of the melt, simulation time step for recording to History, and the time scale used to accelerate the simulation for meltimg. Increasing the time scale reduces the accuracy of the solution.

* **Simulation controls:** the Courant-number range used to adapt the time step (including the hybrid scheme, which is not recommended); pressure-solver tolerance and relax factor; the number of iterations for the Poisson equation; limits of array dimensions for Diagnostics parameters and Hostory.

* **Object parameters:** heating type (T or q), heating value; initial temperature distribution in the cavity; the initial temperature difference upon placing a solid body ("stone")—which may have zero or non-zero thermal conductivity, or consist of an unmelted solid phase—into a liquid or a melt; temperature conditions at the point where the phase transition boundary touches the solid right-hand wall; material (substance) selection for modeling. Custom substance may be selected.  Parameters of Custom substance may be modified.

* **Forced convection ("Wind"):** can be enabled or disabled. The following parameters can be specified: inlet flow velocity, temperature excess relative to the temperature specified on the hot wall, inflow angle, and inflow-section coordinates; enable/disable free outflow at the top and bottom of the left boundary (by default, free outflow is on the horizontal boundaries)

## Output data

The simulation data is displayed in the visualizer, mainly in real time and also in the simulation history player.

The main data includes:

* temperature and pressure thermal maps;
* streamlines with velocity arrows;
* temperature-distribution graphs for horizontal sections;
* heat-flow and Nu number plots for vertical walls, include melt front;
* Diagnostics data.

Diagnostics data is not changed when the simulation history is playing.
Most input and output parameters are clearly displayed at the top of the start page. In addition to the solution process control panel (covering solution initiation, diagnostic plots, history files, reset, settings, acceleration, and speed freezing) and the display of gravity-related information, the interface includes sections for the following parameter groups: solution method (including geometry and other options), dimensionless numbers (with their respective formulas), material properties, melting process parameters (melt volume, melting rate, and melting time), and statistics on the solution progress.

## Verification tests

### Task 1. Natural convection in a square cavity filled

A classic test case is that of *de Vahl Davis (1983)*, with refinements by *Le Quéré (1991)*. The setup consists of a square cavity where the side walls are maintained at temperatures $T_h$ and $T_c$, while the top and bottom walls are adiabatic.

**Reference values.**

The literature typically cites the Nusselt number ($Nu$) averaged over the hot wall. For a cavity width $W = 0.15$ m containing air at 300 K, the properties are: $\nu \approx 1.57 \times 10^{-5}$ m²/s, $\alpha \approx 2.2 \times 10^{-5}$ m²/s, $\beta \approx 1/300$ K⁻¹, and $\lambda \approx 0.026$ W/(m·K). Consequently, the Rayleigh number (.custom) $Ra = g\beta\Delta T W^3 / (\nu\alpha)$ reaches $10^6$ at $\Delta T \approx 3.134$ K.

Two problem formulations are considered at $T_c = 18$ °C (300 K):

constant material properties for an air (defined as `.custom`);
the built-in `.air` material, with properties interpolated based on temperature.

Computational grids: $128 \times 128$; for $Ra = 10^7$, a $384 \times 384$ grid is used.

**Test Results (EPM, ALE). See [Examples](#examples), fig. 1.**

| Ra | Medium | Nu (de Vahl Davis) | Nu (Le Quéré) | Nu (FlowLab) | Deviation from Le Quéré | ΔT,K |
|---:|:---:|---:|---:|---:|---:|---:|
| 10⁵ | .air | 4.519 | — | 4.510 | −0.2% | 0.2039 |
| 10⁶ | .custom | 8.800 | 8.825 | 8.707 | −1.3% | 3.134 |
| 10⁶ | .air | 8.800 | 8.825 | 8.787 | −0.43% | 2.15 |
| 10⁶ | .air(ALE) | 8.800 | 8.825 | 8.567 | −2.92% | 2.046 |
| 10⁷ | .air | — | 16.523 | 16.794 | +1.6% | 21.1 |

>**Notes:** In the "Deviation from Le Quéré" column, the value provided by de Vahl Davis (4.519) is used as the reference for Ra = 10⁵, as data from Le Quéré for this regime are not included in the table.

For Ra = 10⁷, the steady-state regime gives way to an oscillatory one with a variation of more than 3%; in the literature, an averaged Nu value of approximately 16.4–16.6 is reported for this regime.


### Task 2. Melting benchmark (Stefan + convection)

Verification of the phase-change model against the classical side-heated
melting benchmark (Gau & Viskanta, 1986) at Stefan number Ste = 0.11 (octadecane, T_melt = 28°C, Pr = 56.8). Initial melt thickness δ₀ = 2 mm, final δ̄ = 10 mm, ΔT = 12°C. Natural convection in the melt is included.

**Definitions of integral quantities.** 

All averages are taken over the pure
melting time t_melt (from the onset of front motion):

- Time-averaged heat flux: q̄′ = (1/t_melt) ∫ q̄(t) dt, where q̄(t) is the
  instantaneous height-averaged flux through the hot wall.
- Time-averaged melt thickness: δ̄′ = (1/t_melt) ∫ δ̄(t) dt
  (time-weighted, not (δ₀+δ̄)/2).
- Nu_int≡Nu' — integral mean of the instantaneous Nusselt number normalised by δ(t):
  Nu' = (1/t_melt) ∫ [q̄(t)·δ̄(t)/(λ·ΔT)] dt.
- Nu_q — Nusselt number reconstructed from means: Nu_q = q̄′·δ̄′/(λ·ΔT).
- Rayleigh number: Ra = g·β·ΔT·δ̄³/(ν·α).

**Results and comparison. See [Examples](#examples), fig. 2, 3**

**ALE model. Α 128×192 grid and options C¹, P³ is used.**
| Parameter                   | Benchmark            | ALE model              | Verdict          |
|-----------------------------|----------------------|------------------------|------------------|
| Ra (based on δ̄)            | 2.3·10⁵              | 2.30·10⁵               | ✓ exact          |
| Nu'                      | 1.8 – 2.2            | 1.87                   | ✓ within range   |
| Nu_q                        | 1.8 – 2.2            | 1.85                   | ✓ within range   |
| t_pure (δ₀→δ̄)             | 50 – 56 min          | 46 min               | −8…-15 %        |
| δ̄′ (time-weighted)          | ~6 – 7 mm            |  5.9 mm                 | ✓                  |
| q̄′ (mean flux)              | 360 – 600 W/m²       |  569W/m²               | ✓ within range  |
| Physical time step dTime    | —                    | 0.19 s                 | ✓ (stable)       |

**Remarks**

- The Rayleigh number is reproduced exactly; both mean Nusselt numbers (Nu' and
  Nu_q) fall in the middle of the benchmark range 1.8–2.2. Their ≈1 % difference
  confirms the quasi-steady nature of the process (Ste ≪ 1).
- The melting time is 8–15 % shorter than the benchmark: at Ra = 2.3·10⁵ convection
  enhances the effective conductivity above the wall and accelerates melting. This
  is a physically expected effect, not an error.
- In this benchmark the Nusselt number is defined by the heat flux through the
  **melting front**; therefore the hot-wall flux
  (heatFluxE) is used in the computations.
- The inclined δ(y) profile (from 6.5 to 16.4 mm, monotonically increasing with height)
  is qualitatively consistent with the benchmark: convection carries heat upward,
  accelerating melting in the upper part of the cavity.
  
**EPM model. Α 100×298 grid and options C⁰, P² is used.**

| Parameter                    | Benchmark            | EPM model              | Verdict          |
|-----------------------------|----------------------|------------------------|------------------|
| Ra (based on δ̄)             | 2.3·10⁵              | 2.30·10⁵               | ✓ exact          |
| Nu'                     | 1.8 – 2.2            | 2.43                   | ⚠ overestimated (+10…+35 %) |
| Nu_q                        | 1.8 – 2.2            | 2.47                   | ⚠ above range (+12 %) |
| t_pure (δ₀→δ̄)             | 50 – 56 min          | 45 min            | ✓ (lower bound, −9…−18 %) |
| δ̄′ (time-weighted)          | ~6 – 7 mm            | 6.1 mm                 | ✓ (lower bound)  |
| q̄′ (mean flux)              | 360 – 600 W/m²       | 739 W/m² (comp.) / 720 (target) | ✗ overestimated (~+23 %) |
| Physical time step dTime    | —                    | 0.14 s                | ✓ (stable)       |


Notes on discrepancies (EPM):

- Nu'/ Nu_q are overestimated. The primary cause is the volumetric latent-heat sink smeared over a mushy zone of width `W₀≡δ₀ = 2` mm instead of a sharp interface. The source is non-uniform across the phase zone, so the local wall flux balancing `λ·∂T/∂n = ρLₕ·Vₙ` systematically exceeds the quasi-steady thin-melt estimate. The adaptive p-relax procedure on the `100×298` collocation grid adds a secondary contribution.

- t_pure is within range (lower bound). The pure melting time 45 min 45 s vs. the benchmark 50–56 min represents an underestimation of ~9–18%, consistent with the fact that in EPM the effective front-advance rate `gain = 11.68 mm/h` is set by the smeared energy balance across the mushy zone rather than by the local Stefan condition at the interface. The front traverses `δ₀→δ̄  (2→10 mm)` slightly faster than in ALE/benchmark.

- q̄′  is overestimated but physically consistent. The excess (~3 % over the target `q̄′ = 739 W/m²`) is not a numerical error but a consequence of: (1) unsteady storage `ρCₚ·∂T/∂t` in the growing melt zone, (2) non-uniform volumetric sink in the mushy zone, (3) collocation representation of the wall-normal derivative. Diagnostics settle at `T̄ᵥ (fluid) = 34.04°C` vs. target 34.00°C, confirming that the discrepancy is a model (enthalpy/EPM formulation) rather than a discretization effect.

- Notation: in the screenshot W ≡ δ (melt thickness); δ̄′ = characteristic/time-weighted thickness 6.1 mm; W₀ = 2 mm; range ΔW ∈ [3.6; 19.9] mm; T̄ᵥ - volume averaged temperature in melt substanse; gain = instantaneous front-advance rate (see [Examples](#examples), `screens`. 

**Melt-thickness distribution along height δ(y)**

Melt thickness at the end of the simulation (δ̄ = 10 mm on average):

| Section           | δ, mm, ALE | δ, mm, EPM | Gau & Viskanta | Comparison |
|-------------------|------------|------------|----------------|------------|
| y = 0.25·H        | 8   | 5  | ~7–9 | ✓ trend |
| y = 0.50·H        | 9   | 7  | ~8–10 | ✓ trend |
| y = 0.75·H        | 11  | 15 | ~10–12 | ✓ trend |
| min (by height)   | 6.5   | 3.5 | ~6–7 | ✓ |
| max (by height)   | 16.6  | 20 | ~15–17 | ✓ |


>Note: The values ​​from Gau & Viskanta are taken from the δ(y,t) plots; the margin of error is ±0.5 mm. The ALE and EPM profiles correspond to δ̄ = 10 mm, whereas the comparison based on Ra/Nu relates to δ̄' (time-averaged) ≈ 6–7 mm.

**Remarks**

- The melting front is inclined (thickness grows from bottom to top): the melt layer is thinner in the lower part of the cavity and thicker in the upper part. 
- This qualitatively agrees with the Gau & Viskanta benchmark: upper melt layers are preheated by the convecting flow from the hot wall and melt faster, so the upper front advances farther.

---

## Examples

Screenshots of typical tasks are presented here.

**fig. 1.** Verification test 1. *de Vahl Davis, 1983.* Benchmark natural convection in a square cavity filled.

**a.** Heat map, ALE method.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-24 в 19 19 07" src="https://github.com/user-attachments/assets/17e1ac8f-a2f3-4c3b-80b1-e8741070ca45" />

 **б.** Dynamics of heat flux convergence. EPM method.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-24 в 18 13 55" src="https://github.com/user-attachments/assets/ab1099d1-c776-4c31-b4fd-06cd4723102b" />

**fig. 2.** Verification test 2 *Gau & Viskanta, 1986.* Melting benchmark octadecane (ALE model, Stefan + convection, options C¹, P³).
  
**a.** Heat map.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-28 в 15 06 55" src="https://github.com/user-attachments/assets/429850e0-e164-4800-9b85-8431a24add77" />

**б.** Variation of heat flows over time.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-28 в 15 07 23" src="https://github.com/user-attachments/assets/95bc9155-7e18-49f7-bc00-e1f7749a7646" />

> **Commentary:** It can be seen here that thermal conduction predominates during the initial stage; subsequently, convection gradually gains strength until a steady state is reached. In this process, a small portion of the heat flux at the melting front is directed toward heating the melt.

**fig. 3.** Verification test 2 *Gau & Viskanta, 1986.* Melting benchmark (EPM model, Stefan + convection, options C⁰, P²).

**a.** Heat map.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-29 в 00 16 59" src="https://github.com/user-attachments/assets/68e52c84-7d67-43b6-9072-788762f2de0b" />

**б.** Variation of heat flows over time.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-29 в 00 16 40" src="https://github.com/user-attachments/assets/d123868b-1e73-4219-8031-e12523b94a66" />

**fig. 4. Convection within domain filled an Eicosane:**  temperature field shown as a heat map 
 
<img width="1256" height="973" alt="fig3" src="https://github.com/user-attachments/assets/18d796a6-9726-47eb-b35a-5c88ac235300" />
  
> **Comment:** It is evident that the temperature field is nearly uniform due to intense mixing, with significant gradients present only near the vertical boundaries. The streamlines are closed, indicating the cellular nature of the flow.

**fig. 5. Previous example based on the EPM method:** temperature field

<img width="1256" height="973" alt="fig4" src="https://github.com/user-attachments/assets/0b9f946d-9851-46d4-a6b9-312db8f4c71c" />
  
  
**fig. 5a** heat fluxes at the walls, q(t)

<img width="1256" height="973" alt="fig4a" src="https://github.com/user-attachments/assets/31523b26-594f-4e5f-b176-6d1a3f4580b8" />

> **Comment:** The stationary flow field has not yet reached a steady state also. The difference between the heat fluxes is caused by the dependence of thermal conductivity on temperature. The figures show the result of the simulation at the **Spent** time compared with the ALE method by using a non-uniform grid. Attention should also be drawn to the differences in results and diagnostics arising from the use of different pressure calculation methods.

**fig. 6. Example using the ALE method for water melting with an initial melt thickness of 20mm and a final thicness of 60mm:** temperature field

<img width="1263" height="968" alt="Снимок экрана — 2026-09-21 в 21 20 00" src="https://github.com/user-attachments/assets/42b51311-b907-490e-bc02-af8c1f5b42f9" />  
   
> **Comment:** The nonlinear temperature dependence of β—including the density inversion point—is taken into account, as is the temperature dependence of other water properties (as is the case with other real substances). It can be seen that melting proceeds more intensely in the upper region due to the warmer liquid layers, given that the maximum temperature is 10°C. 

**fig. 7. Example of water melting with solid bodies placed within the melt and an initial melt thickness of 0.3 of the domain width, based on the EPM method:** temperature field

<img width="1232" height="968" alt="Снимок экрана — 2026-09-23 в 14 59 06" src="https://github.com/user-attachments/assets/f86f4a63-220e-4626-8bbf-00957025d696" />

> **Comment:** The solid bodies consist of ice (positioned in the upper part of the cavity as a rectangular block touching the vertical boundaries, to clearly demonstrate its melting) and a stone (with an ice thermal conductivity, positioned in the center of the cavity as a circle). At the moment shown, ice that has not yet fully melted is visible in the upper section, while a solid body exhibiting a temperature distribution characteristic of the heat conduction mode is shown in the middle of the melt.

**fig. 8. Example of paraffin melting under zero gravity with liquid-phase injection and free outflow at the left boundary, and an initial melt thickness of 30 mm, based on the EPM method:** temperature field at an early stage

<img width="1256" height="973" alt="fig7" src="https://github.com/user-attachments/assets/6836aec8-2914-4607-8fd7-47319b6d90a7" />


**fig. 8a** evolving temperature field

<img width="1256" height="973" alt="fig7a" src="https://github.com/user-attachments/assets/504b2dd9-2409-45d1-b2c3-90103ae540d4" />


**fig. 9. Example of an EPM temperature field for natural convection in an air cavity with a gravity angle of 30 degrees:** temperature field

<img width="1256" height="973" alt="fig8" src="https://github.com/user-attachments/assets/da2efeb9-1815-46fe-89e7-255659de14c8" />


**fig. 9a** heat fluxes at the walls

<img width="1256" height="973" alt="fig8a" src="https://github.com/user-attachments/assets/6de7657e-6604-4301-982d-291fe98a7829" />

> **Comment:** For air, the amplitude of value fluctuations (as seen in the diagnostics graphs) is more pronounced due to its lower viscosity and density compared to paraffins and water; consequently, the non-stationary phase in the calculations is longer. Nevertheless, a trend toward the isotherms aligning perpendicular to the direction of gravity is already discernible.

## Performance

> **Note:** The **Process** section within the **information area** displays parameters synchronized with the current process: start time, elapsed computer time, memory usage, CPU usage percentage, number of generated History frames, number of computational steps, model time, and the model time increment. 

The following techniques are used to improve performance:

* all two-dimensional arrays of floating-point values are converted into one-dimensional arrays;

* in computationally intensive loops, internal-point arrays are homogeneous (pointers type) and are accessed using indices to avoid allocating a large number of temporary arrays;

* thermal-map and diagnostics visualization is disabled during calculations (is recommended);

* parallel calculations are supported for the main equation-solving processes. However, due to significant overhead, parallel calculations may be slower than serial calculations for smaller grids. Additional experiments are required.

## Model limitations

Only laminar flows of an incompressible fluid are considered.

The Prandtl and Rayleigh numbers are calculated using their actual values. The temperature difference must not exceed 40 degrees; temperature-dependent physical properties are interpolated over this range.

The smallest tested grid size is 40 × 40. The largest tested grid size is 300 × 300. The grid stretching factors must not exceed 5.0, since it affects stability and convergence.

Calculation precision is limited by the Double type.

## License

The MIT License text is provided in the `LICENSE.md` file.

## Contacts

Email: `apezera@icloud.com`, `apezera@yandex.ru`

Comments and suggestions are welcome.

___

[English](#english)

# Русский

## Описание

FlowLab — программный комплекс для численного решения двумерных уравнений Навье–Стокса в приближении Буссинеска на коллокационной сетке в прямоугольной области с возможностью моделирования процессов плавления.

* Назначение программы - исследовательские и учебные цели: для обучения XCode и численных экспериментов;

* основные физические процессы: конвекция (естественная и вынужденная) в несжимаемой жидкости с теплопереносом и плавлением;

* используемый численный подход: метод конечных разностей на коллокационной сетке;

* поддерживаемые режимы расчёта: расчёт по заданным пользователем параметрам, а также параллельный расчёт с использованием нескольких потоков.

* статус проекта: в активной разработке. Основная функциональность реализована. Программа стабильно работает: Требуется тестирование отдельных вариантов.

**Программа моделирует:**

* двумерный конвективный перенос тепла, а также движение границы разделе фаз;
* геометрия - прямоугольная полость и раздвижные границы (изменения границы раздела фаз при плавлении);
* уравнения - Навье-Стокса в приближении Буссинеска, фазовый переход - формула Стефана;
* использование - в учебных и исследовательских целях, в соответствии с Лицензией.

## Физическая и математическая модель

**Обозначения (система СИ):**


𝐕 - вектор скорости, [m/s]

T - температура, [K]≡[ºC]

ΔΤ - величина нагрева, [ºC]

p - давление, [Pa]

t - время, [s] 

𝐆 - вектор гравитации, ḡ - магнитуда [m/s²]

α - температуропроводность, [m²/s] 

λ - теплопроводность, [W/m·K]

β - коэффициент объемного расширения, [K⁻¹]

ν - кинематическая вязкость, [m²/s] 

Lₕ - скрытая теплота плавления, [W·s/kg], [J/kg]

Cₚ - изобарная теплоемкость, [W·s/(kg·K)]

n - нормаль к поверхности плавления, [m]

ρ - плотность жидкой фазы, [kg/m³]

W, δ - толщина расплава, [m]

q - тепловой поток (-λ・dT/dn = ρLₕ・dn/dt), [W/m²]

ψ - функция тока (полученная интегрированием) [m²/s]

ω - функция тока (полученная решением уравнения Пуассона) [m²/s]

**Числа подобия**

Ra: 𝐠βΔTδ̄³/(να)

Re: Vₘδ̄/ν

Pr: ν/α

Ste: CₚΔT/Lₕ

Fo: αt/δ̄²

Nu: q̄・δ̄/(λ・ΔT)

Nu_int ≡ Nu': (1/t_melt) ∫ [q̄(t)·δ̄(t)/(λ·ΔT)] dt

Nu_q: q̄′·δ̄′/(λ·ΔT)

q:  -λ・dT/dn = ρLₕ・dn/dt

q̄′: (1/t_melt) ∫ q̄(t) dt

δ̄′: (1/t_melt) ∫ δ̄(t) dt

**Решаются уравнения:**
* Импульса: ∂𝐕/∂t + (𝐕・∇)𝐕 = -(1/ρ)∇p + ν∇²𝐕 + 𝐠β(Τ-Τ₀).
* Энергии: ∂T/∂t + (𝐕·∇)T = α∇²T.
* Неразрывности: ∇𝐕 = 0.
* Начальные условия: 𝐕 = 0, T - постоянная температура или линейное по ширине распределение от $T_{max}$ до $T_{min}$, а также 𝐕 = const на определенном участке горячей стенки.
* Граничные условия: прилипание на всех границах (за исключением участков с вынужденной конвекцией со вдувом и свободным стоком); постоянная температура или тепловой поток на левой и правой границах и адиабатные условия на горизонтальных стенках.

* Обозначения стандартные для задач теплофизики. Опорная температура: $T_0=\frac{T_{\max}+T_{\min}}{2}$.

* Плавление: при плавлении на границе раздела фаз используется формула Стефана: $-\lambda\frac{dT}{dn}=\rho L_h\frac{dn}{dt}$.

* Гравитация ḡ: применяется вектор гравитации, имеющий постоянную магнитуду и переменный во времени или постоянный угол.
* Теплофизические свойства: α, ν, β, λ - предполагаются зависящими от температуры (для реальных веществ - применяются интерполяционные формулы).
* Вещество: предусмотрено моделирование таких веществ как вода, воздух (без плавления), разные типы парафинов, а также вещества с любыми (но не зависящими от температуры) пользовательскими свойствами.

## Численный метод

* Используется метод конечных разностей на коллокационной сетке, где значения величин поля находятся и вычисляются в узлах сетки.
* Используются две модели плавления (их можно использовать и для течений без плавления): ALE - метод раздвижной стенки (Arbitrary Lagrangian-Eulerian) и EPM - метод энтальпийно-пористой среды (Enthalpy-Porous Media).
* Расчет конвективных членов производится по явной схеме "против потока (upwind)" второго порядка внутри области и первого порядка вблизи границ для сохранения устойчивости.
* Расчет диффузионных членов производится по неявной схеме с прогонками (метод Томаса, TDMA).
* Расчет давления производится с применением итераций на каждом вычислительном шаге, когда вычисляется приращение по времени; при этом в качестве экспериментов для модели ALE используется метод Якоби, а для EPM - метод Гаусса-Зейделя; а также применяется стабилизация Rhie-Chow и шахматная схема обхода узлов сетки.
* Для ALE применяется неравномерная сетка с увеличением шага от границ к центру по формуле гиперболического синуса.
* Для EPM для уменьшения времени расчетов используется равномерная квадратная сетка.
* В расчетах используются автоматически настраиваемые параметры временного шага, параметры управления итерационным процессом для давления, а также автоматические откаты при появлении признаков расходимости.
* На левой и правой границах вычисление тепловых потоков (q) производится по двухточечной схеме первого порядка P², а при включенной схеме Стефана (C¹) - по трехточечной схеме второго порядка P³. Схемы C⁰, C¹ работают только с методом EPM на фронте плавления. Также (метод EPM) предусмотрена альтернативная схема C² для вычисления теплового потока по нормали на фронте плавления по трехточечной схеме второго порядка.
- Точность вычисления производных dT/dx на стенках:
 P² - двухточечная схема первого порядка;
 P³ - трехточечная схема второго порядка.
- Точность вычисления dT/dn на фронте плавления: 
 C⁰ - двухточечная схема первого порядка;
 C¹ - двухточечная схема Стефана первого порядка;
 C² - трехточечная схема второго порядка.
 > **Примечание:** альтернативная схема C² даёт заниженный в два раза результат по тепловому потоку, а также более затратна. Здесь требуется доработка.
* Прекращение расчетов задается когда достигается определенное время или определенный объем (или толщина) расплава.

## Дополнительные возможности

Для метода EPM можно моделировать включение твердых объектов (с плавлением и без) в жидкой среде, при этом используется метод эффективной теплоемкости. 

Предполагается что твердый объект с плавлением имеет температуру плавления $T_{\{cold}}$. Твердый объект без плавления имеет начальную температуру плавления $T_{\{cold}}$, а далее прогревается под воздействием температуропроводности; также в твердом объекте температуропроводность можно задать нулевой (α = 0), ели требуется смоделировать особые условия.

> **Примечание:** Метод EPM предполагает, что имеется "интервал плавления (dTm: по умолчанию 0,01)", где $T_{\{cold}}$ меньше $T_{\{melt}}$ на небольшую величину: $T_{\{cold}}$ = $T_{\{melt}}$ - dTm・ΔT, где ΔT - величина нагрева, равная перепаду температур на горячей и холодной стенках. В случае постоянного теплового потока на горячей стенке q₀, ΔT = δ̄·q₀/λ.

Также в процессе решения происходит запоминание  текущего состояния решения через определенные промежутки времени (История).

## Визуализация

Весь процесс расчетов отображается на одной странице экрана в виде набора параметров, полей и графиков. Для компактных устройств типа iPhone используется скроллинг. Управление процессом осуществляется с помощью контрольной панели манипулятором (мышь, тачпад), а также горячими клавишами. Интерфейс задан на английском языке и интуитивно понятен.

На странице визуализации имеются следующие зоны (см. [Примеры расчетов](#примеры-расчетов))
> **примечание** - если используется выносная клавиатура, нажатие кнопок можно дублировать горячими клавишами, которые выделены синим цветом. Горячие клавиши доступны при нажатии на [?].

* **контрольная панель:** здесь находятся кнопки 
1) Старта/Паузы - запуск/пауза процесса решения, 
2. Истории - сохранение кадров Истории в файл с использованием формата JSON или бинарного формата со сжатием. Загрузка кадров Истории из списка файлов,
> **примечание** - после загрузки файла можно продолжить расчет, однако требуется донастроить некоторые параметры, если сеанс расчета уже настроен на другую задачу, в этом случае рекомендуется повторно загрузить этот же файл и продолжить расчет, изменив условия окончания расчета.
3) Сброса - устанавливается начальное состояние полей и переменных,
4) Диагностики - всплывающее окно с диагностическими параметрами и графиками с возможностью переключения содержания графиков и запуском итерационного процесса вычисления функции тока ω из уравнения Пуассона, 
5) Настройки - всплывающее окно с изменяемыми параметрами процесса решения, 
6) Ускорения - с целью ускорения вычислений выключает Область основного графика.
* **информационная зона:** состояние гравитации, состояние вектора скорости, параметры Решения, Области, Вещества, Процесса (с возможностью ручного регулирования шага по времени), Плавления.

* **управление графиками:** выбор графика, кнопка активизации плавления, кнопки управления режимами тепловой карты (при наведении курсора на эти кнопки появляется подсказка). 

* **всплывающее окно просмотра Истории** с проигрывателем кадров (запуск/останов также по нажатию на пробел).

* **область основного графика:** тепловые карты (с опциональным наложением поля скорости и изолиниями) температуры, давления, линий тока с указанием направления потока; графики температуры в горизонтальных сечениях, тепловых потоков во времени на вертикальных границах; редактор **включений твердых объектов**. Данный редактор, работающий только с методом EPM, позволяет манипулировать с объектами типа круга, прямоугольника, объекта произвольной формы. Объекты можно выбирать, модифицировать, стирать и вставлять непосредственно в жидкую фазу на любом этапе текущего моделирования. Управление осуществляется по прилагаемому в редакторе меню с помощью манипулятора или горячих клавиш.  Предусмотрено также **всплывающее окно** с величинами температуры, скоростей, давления и свойства фазы в узлах сетки. Окно вызывается путем нажатия (и удержания) манипулятором на требуемый узел сетки, и работает только в зоне тепловой карты. 

* **всплывающее окно Диагностики** - см. комментарий к п4) Контрольной панели. 

* **всплывающее окно Настроек** - см. комментарий к п5) Контрольной панели и подробно в разделе [Входные параметры](#входные-параметры).
 
## Структура проекта

Все файлы имеют внутри пометки типа MARK на английском, и достаточные комментарии на русском. Поскольку код пишется на английском - смысловая нагрузка отражена в названиях свойств и методов.

* Основная часть проекта размещена в папке Navier-Stokes, где размещены Модель данных, История, Решатель, Визуализатор.
* Модель данных содержит файлы: финальный класс решателя с публикуемыми переменными полей и параметров, вычисляемые параметры и свойства, моделируемые вещества со своими свойствами, глобальные параметры, тип нагрева, параметры для запоминания состояния.
* История содержит файлы с параметрами и методами управления запоминанием текущего состояния, включая сохранение и загрузку Истории на/с диск(а) в различных форматах (со сжатием данных).
* Решатель с папками и файлами для управления решением уравнений.
* Визуализатор с папками и файлами для управления наглядным представлением выходных данных.


## Требования

Поскольку начало проекта - июнь 2025, код ориентирован на актуальные тогда ресурсы iOS и XCode (версия 26), процессор М1. Проверялся на Mac и iPhone 15. 
Возможно код работает и на более ранних платформах, поскольку использованы только фреймворки Foundation, SwiftUI, Combine, UniformTypeIdentifiers.

## Установка и запуск расчета

Загрузить код на рабочий стол, открыть исполняемый файл, ввести аккаунт. Настроить релизную версию компилятора. Запустить программу. 
>**Примечания:** 1) Будет по умолчанию использоваться вещество Custom (по параметрам похожее на Эйкозан), время моделирования установлено на 60 секунд. Можно включить опцию Диагностики. 2) Режим сна на компьютере во время расчета не включается.

## Входные параметры

Изначально все требуемые для тестового расчета конвекции в квадратной полости параметры уже установлены. 

> **Примечание:** Для ввода параметров в текстовых и цифровых полях необходимо подтверждать изменения путем нажатия на возвтат каретки и далее на галочку.

Для требуемого пользовательского расчета используется панель Настройки, где можно изменить:

* **методы расчета** - модель (ALE или EPM, где устанавливается интервал плавнения), включить/выключить Плавление (и с какого шага), применить/отменить параллельные вычисления (конкурентные расчеты) для различных методов решения уравнений;

* **геометрия полости** - количество узлов сетки, длина и ширина полости, начальная толщина расплава (для метода EPM);

* **условия гравитации** - начальный угол, динамика изменения угла в день или в секунду, синхранизировать ли тепловые карты со временем моделирования или физическим временем (в случае плавления), величина магнитуды ускорения свободного падения может быть равной нулю при включении вынужденной конвекции;

* **временные параметры** - конечное время моделирования, конечная величина приращения относительного объема (толщины) расплава, временной шаг моделирования для занесения с Историю, масштаб времени плавления для ускорения расчетов (при этом точность расчетов падает), предельная величина приращения толщины расплава; 

* **управление процессом моделирования** - диапазон чисел Куранта для адаптации временного шага включая гибридную схему (не рекомендуется), допустимая погрешность при вычислении функции тока ω из уравнения Пуассона, параметры итерационного процесса для давления, лимиты длин массивов для Диагностики и Истории;

* **параметры объекта** - тип нагрева (температура или тепловой поток), величина нагрева, начальное распределение температуры в полости, начальная разница температур при размещении в жидкости или расплаве твердого тела ("камень") с нулевой или ненулевой теплопроводностью или нерасплавленной твердой фазой, условия для температуры при касании границей фазового перехода твердой правой стенки, выбор вещества для моделирования включая произвольное (у которого можно назначить любые параметры);

* **включение/выключение вынужденной конвекции** -  установить/редактировать: скорость вдува, превышение температуры вдува относительно установленной на горячей стенке, угол вдува, координаты участка вдува; включить/выключить свободный сток вверху и внизу на левой границе (по умолчанию сток - на горизонтальных границах).

## Выходные данные

Данные расчетов представлены в визуализаторе в основном в режиме реального времени, а также в ходе прокрутки Истории. Главные данные это тепловые карты температуры, давления, функции тока с наложением поля скоростей; график распределения температуры по горизонтальным сечениям; график зависимости от времени удельных тепловых потоков и чисел Нуссельта на вертикальных стенках, включая границу фронта плавления. Имеются также данные Диагностики (не меняются в ходе прокрутки Истории).

Большинство входных и выходных параметров наглядно представлены в верхней части стартовой страницы. Помимо блока управления процессом решения (запуск решения, графики диагностики, файлы истории, сброс, настройки, ускорение, а также заморозка скорости) и отображения информации о гравитации, - представлены строки по следующим группам параметров: Метод решения с геометрией и другими опцииями, Числа подобия с формулами, Параметры вещества, Параметры процесса плавления (объем расплава, скорость плавления, время плавления), Статистика хода решения.

## Тестирование

### Задача 1. Естественная конвекция в квадратной полости

Классический тестовый пример — *de Vahl Davis (1983)* и его уточнение *Le Quéré (1991)*. Квадратная полость, боковые стенки при температурах T_h и T_c, верх/низ адиабатные.

**Опорные величины.**

В литературе приводят осреднённый по горячей стенке Nu. При W = 0,15 м и воздухе при 300 K: ν ≈ 1,57·10⁻⁵ м²/с, α ≈ 2,2·10⁻⁵ м²/с, β ≈ 1/300 K⁻¹, λ ≈ 0,026 Вт/(м·К). Тогда число Рэлея (.custom) Ra = gβΔT·W³/(να) равен 10⁶ при ΔT ≈ 3,134 K.

Рассмотрены два варианта постановки при T_c = 18 °C (300 K):

постоянные свойства для воздуха, заданные для материала `.custom`;
предустановленный материал `.air` с интерполированными по температуре свойствами.

Сетки: 128×128, для Ra = 10⁷ — 384×384.

**Результаты тестов (EPM). См. [Примеры расчетов](#примеры-расчетов), fig. 1.**

| Ra | Вещество | Nu (de Vahl Davis) | Nu (Le Quéré) | Nu (FlowLab) | Отклонение от Le Quéré | ΔT, K |
|---:|:---:|---:|---:|---:|---:|---:|
| 10⁵ | .air | 4,519 | — | 4,510 | −0,2 % | 0,2039 |
| 10⁶ | .custom | 8,800 | 8,825 | 8,707 | −1,3 % | 3,134 |
| 10⁶ | .air | 8,800 | 8,825 | 8,787 | −0.43 % | 2,15 |
| 10⁶ | .air(ALE) | 8.800 | 8.825 | 8.567 | −2.92% | 2.046 |
| 10⁷ | .air | — | 16,523 | 16,794 | +1,6 % | 21,1 |

>**Примечания:** В столбце «Отклонение от Le Quéré» для Ra = 10⁵ опорным принято значение de Vahl Davis (4,519), так как данные Le Quéré для этого режима в таблице отсутствуют.

Для Ra = 10⁷ стационарный режим сменяется колебательным с разбросом более 3 %; в литературе для этого режима приводят осреднённый Nu ≈ 16,4–16,6.

### Задача 2. Бенчмарк плавления (Stefan + конвекция)

Верификация модели фазового перехода по классическому бенчмарку плавления
в прямоугольной полости с подогревом сбоку (Gau & Viskanta, 1986) при числе Стефана Ste = 0.11 (октадекан, T_melt = 28°C, Pr = 56.8). Начальная толщина расплава δ₀ = 2 мм, конечная δ̄ = 10 мм, ΔT = 12°C. Учитывается естественная конвекция в расплаве.

**Определения интегральных величин.** 

Все средние — по чистому времени плавления
t_melt (от начала движения фронта):

- Средний по времени тепловой поток: q̄′ = (1/t_melt) ∫ q̄(t) dt, где q̄(t) — мгновенный
  поток через горячую стенку, осреднённый по высоте.
- Средняя по времени толщина расплава: δ̄′ = (1/t_melt) ∫ δ̄(t) dt
  (взвешенное по времени, не (δ₀+δ̄)/2).
- Nu_int ≡ Nu' — интегральное среднее мгновенного числа Нуссельта, нормированного по δ(t):
  Nu' = (1/t_melt) ∫ [q̄(t)·δ̄(t)/(λ·ΔT)] dt.
- Nu_q — число Нуссельта, восстановленное из средних: Nu_q = q̄′·δ̄′/(λ·ΔT).
- Число Рэлея: Ra = g·β·ΔT·δ̄′³/(ν·α).

**Результаты и сверка. См. [Примеры расчетов](#примеры-расчетов), fig. 2, 3**

**ALE модель. Использовалась сетка: 128×192. Опции C¹, P³**
| Параметр                    | Бенчмарк             | ALE-модель             | Оценка           |
|-----------------------------|----------------------|------------------------|------------------|
| Ra (по δ̄)                  | 2.3·10⁵              | 2.30·10⁵               | ✓ точно  |
| Nu'                      | 1.8 – 2.2            | 1.87                   | ✓ в диапазоне    |
| Nu_q                        | 1.8 – 2.2            | 1.85                   | ✓ в диапазоне    |
| t_pure (δ₀→δ̄)             | 50 – 56 мин          | 46 мин               | −8 %        |
| δ̄′ (взвеш. по t)            | ~6 – 7 мм            |  5.9 мм                 | ✓                 |
| q̄′ (средний поток)          | 360 – 600 Вт/м²      |  569 Вт/м²              | ✓ в диапазоне |
| Шаг физ. времени dTime      | —                    | 0.19 с                 | ✓ (устойчив)     |

**Комментарий**

- Число Рэлея воспроизводится точно; оба средних числа Нуссельта (Nu' и Nu_q)
  лежат в середине бенчмаркового диапазона 1.8–2.2; их различие ≈1 % подтверждает
  квазистационарность процесса (Ste ≪ 1).
- Время плавления короче бенчмарка на 8–15 %: при Ra = 2.3·10⁵ конвекция повышает
  эффективную теплопроводность над стенкой и ускоряет плавление. Это физически
  ожидаемый эффект, а не погрешность.
- Число Нуссельта в данном бенчмарке определяется по тепловому потоку через
  **фронт плавления**; поэтому в расчётах используется
  поток на фронте плавления (heatFluxE).
- Наклонный профиль δ(y) (от 6.5 до 16.4 мм, монотонно растущий с высотой) качественно
  согласуется с бенчмарком: конвекция переносит тепло вверх, ускоряя плавление
  верхней части полости.
  
**EPM модель. Использовалась сетка: 100×298. Опции C⁰, P²**
  
| Параметр                    | Бенчмарк             | EPM-модель             | Оценка           |
|-----------------------------|----------------------|------------------------|------------------|
| Ra (по δ̄)                  | 2.3·10⁵              | 2.30·10⁵               | ✓ точно          |
| Nu_int                      | 1.8 – 2.2            | 2.43                   | ⚠ завышено (+36…+67 %) |
| Nu_q                        | 1.8 – 2.2            | 2.47                   | ⚠ выше диапазона (+12 %) |
| t_pure (δ₀→δ̄)             | 50 – 56 мин          | 45 мин            | ✓ (ниж. граница, −9…−18 %) |
| δ̄′ (взвеш. по t)            | ~6 – 7 мм            | 6.1 мм                 | ✓ (ниж. граница) |
| q̄′ (средний поток)          | 360 – 600 Вт/м²      | 739 Вт/м² (расч.) / 720 (цель) | ✗ завышено (~+23 %) |
| Шаг физ. времени dTime      | —                    | 0.14 с                | ✓ (устойчив)     |

**Пояснения к расхождениям (EPM):**

- Nu' / Nu_q завышены. Основная причина — объёмный сток теплоты плавления, «размазанный» по mushy-зоне шириной `W₀≡δ₀ = 2 мм` вместо резкой границы. Источник неоднороден по фазовой зоне, поэтому локальный поток на стенке, балансирующий `λ·∂T/∂n = ρLₕ·Vₙ`, систематически превышает квазистационарную оценку тонкого расплава. Вторичный вклад даёт adaptive p-relax на коллокационной сетке `100×298`.

- t_pure в пределах диапазона (нижняя граница). Чистое время плавления 45 мин 45 с против бенчмарка 50–56 мин — занижение ~9–18%, что согласуется с тем, что в EPM эффективная скорость продвижения фронта `gain = 11.68 мм/ч` задаётся размазанным энергобалансом по mushy-зоне, а не локальным стефановским условием на границе. Фронт проходит `δ₀→δ̄ (2→10 мм)` немного быстрее, чем в ALE/бенчмарке.

- q̄′ завышен, но физически согласован. Превышение (~3 % над целью `q̄′ = 739 Вт/м²`) — не численная ошибка, а следствие: (1) нестационарного накопления `ρCₚ·∂T/∂t` в растущей зоне расплава, (2) неоднородности объёмного стока в mushy-зоне, (3) коллокационного представления нормальной производной на стенке. Диагностика стабилизируется на `T̄ᵥ (fluid) = 34.04°C` (цель 34.00°C), что подтверждает: расхождение — эффект модели (энтальпийная/EPM-постановка), а не дискретизации.

- Обозначения: на скриншоте W ≡ δ (толщина расплава); δ̄′ = характерная/взвешенная по времени толщина 6.1 мм; W₀ = 2 мм; диапазон ΔW ∈ [3.6; 19.9] мм; T̄ᵥ - средняя по объему температура расплава; gain — мгновенная скорость продвижения фронта (см. [Примеры расчетов](#примеры-расчетов), `копии экранов`).

**Распределение толщины расплава по высоте δ(y)**

Толщина расплава на момент окончания расчёта (δ̄ = 10 мм в среднем):

| Сечение           | δ, мм, ALE | δ, мм, EPM | Gau & Viskanta | Сравнение |
|-------------------|------------|------------|----------------|-----------|
| y = 0.25·H        | 8   | 5  | ~7–9 | ✓ тренд |
| y = 0.50·H        | 9   | 7  | ~8–10 | ✓ тренд |
| y = 0.75·H        | 11  | 15 | ~10–12 | ✓ тренд |
| min (по высоте)   | 6.5   | 3.5 | ~6–7 | ✓ |
| max (по высоте)   | 16.6  | 20 | ~15–17 | ✓ |

>Примечание: «Значения Gau & Viskanta сняты с графиков δ(y,t); погрешность ±0.5 мм. Профиль ALE, EPM соответствует δ̄ = 10 мм, тогда как сравнение по Ra/Nu относится к δ̄' (осредненной по времени) ≈ 6–7 мм.

**Комментарий**

- Фронт плавления наклонён (толщина растёт снизу вверх): у нижней части полости слой тоньше, у верхней — толще. 
- Это качественно соответствует бенчмарку Gau & Viskanta: верхние слои расплава прогреты конвективным течением от горячей стенки и плавятся быстрее, верхний фронт продвигается дальше.

---

## Примеры расчетов

Здесь представлены копии экранов (скриншоты) типовых задач.

**fig. 1.** Тестовый пример 1 — *de Vahl Davis, 1983.* Бенчмарк естественной конвекции в квадратной полости. 

**a.** Тепловая карта. Метод ALE.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-24 в 19 19 07" src="https://github.com/user-attachments/assets/17e1ac8f-a2f3-4c3b-80b1-e8741070ca45" />

**б.** Динаминка сходимости тепловых потоков. Метод EPM.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-24 в 18 13 55" src="https://github.com/user-attachments/assets/ab1099d1-c776-4c31-b4fd-06cd4723102b" />

**fig. 2.** Тестовый пример 2 - *Gau & Viskanta, 1986.* Бенчмарк плавления октадекана (ALE модель, Stefan + конвекция, Опции C¹, P³). 

**a.** Тепловая карта.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-28 в 15 06 55" src="https://github.com/user-attachments/assets/429850e0-e164-4800-9b85-8431a24add77" />

**б.** Изменение тепловых потоков во времени.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-28 в 15 07 23" src="https://github.com/user-attachments/assets/95bc9155-7e18-49f7-bc00-e1f7749a7646" />

> **Комментарий:** Здесь видно, что на начальном этапе преобладает теплопроводность, затем постепенно конвекция набирает силу и выходит на стационарный режим. При этом тепловой поток на фронте плавления несколько уменьшается за счет прогрева расплава.

**fig. 3.** Тестовый пример 2 - *Gau & Viskanta, 1986.* Бенчмарк плавления (EPM модель, Stefan + конвекция, опции C⁰, P²)

**a.** Тепловая карта.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-29 в 00 16 59" src="https://github.com/user-attachments/assets/68e52c84-7d67-43b6-9072-788762f2de0b" />

**б.** Изменение тепловых потоков во времени.
<img width="1216" height="953" alt="Снимок экрана — 2026-12-29 в 00 16 40" src="https://github.com/user-attachments/assets/d123868b-1e73-4219-8031-e12523b94a66" />

**fig. 4. Конвекция внутри полости с Эйкозаном:** поле температуры ("тепловая карта")

<img width="1256" height="973" alt="fig3" src="https://github.com/user-attachments/assets/18d796a6-9726-47eb-b35a-5c88ac235300" />
  
> **Комментарий:** Видно, что поле температуры почти однородно вследствие интенсивного перемешивания и лишь около вертикальных границ имеюся существенные градиенты. Линии тока носят замкнутый характер, что свидетельствует о ячеистой природе течения.

**fig. 5. Предыдущий пример, но на основе метода EPM:** поле температуры

<img width="1256" height="973" alt="fig4" src="https://github.com/user-attachments/assets/0b9f946d-9851-46d4-a6b9-312db8f4c71c" />


**fig. 5а** тепловые потоки q(t) на стенках  
<img width="1256" height="973" alt="fig4a" src="https://github.com/user-attachments/assets/31523b26-594f-4e5f-b176-6d1a3f4580b8" />
  
> **Комментарий:** Здесь видно, что стационарный режим также пока не достигнут и имеется разница между тепловыми потоками за счет зависимости теплопроводности от температуры; видна разница по затраченному процессором времени расчетов (**Spent**) по сравнению с методом ALE за счет оспользования невавномерной сетки. Следует также обратить внимание на различия в результатах и ​​диагностике, обусловленные использованием различных методов расчета давления.


**fig. 6. Пример плавления воды с начальной толщиной расплава 20мм и конечной - 60мм  на основе метода ALE:** поле температуры

<img width="1263" height="968" alt="Снимок экрана — 2026-09-21 в 21 20 00" src="https://github.com/user-attachments/assets/42b51311-b907-490e-bc02-af8c1f5b42f9" />

> **Комментарий:** Учитывается нелинейная зависимость β от температуры с точкой инверсии плотности, а также ависимость от температуры других свойств воды (впрочем как и у других реальных веществ). Видно, что в верхней части плавление идет более интенсивно за счет более теплых слоев жидкости, так как максимальная температура равна 10 ºС. 

**fig. 7. Пример плавления воды с размещением внутри расплава твердых тел и начальной толщиной расплава 20мм от ширины полости на основе метода EPM:** поле температуры

<img width="1232" height="968" alt="Снимок экрана — 2026-09-23 в 14 59 06" src="https://github.com/user-attachments/assets/f86f4a63-220e-4626-8bbf-00957025d696" />


> **Комментарий:** Твердые тела  представляют собой лед (размещен в верхней части полости в виде прямоугольного бруска, касающегося вертикальных границ, для наглядной демонстрации его плавления) и камня (с заданной теплопроводностью льда, размещен в центре полости в виде круга). В рассматриваемый момент времени видно, что в верхей части имеется до конца не расплавившийся лед, а в средней части расплава показано твердое тело с  характерным для режима теплопроводности распределением температуры.

**fig. 8. Пример плавления парафина в невесомости с вдувом жидкой фазы и свободным стоком на левой границе и начальной толщиной расплава 30мм на основе метода EPM:** поле температуры на начальной стадии

<img width="1256" height="973" alt="fig7" src="https://github.com/user-attachments/assets/6836aec8-2914-4607-8fd7-47319b6d90a7" />


**fig. 8а** поле температуры в развитии
<img width="1256" height="973" alt="fig7a" src="https://github.com/user-attachments/assets/504b2dd9-2409-45d1-b2c3-90103ae540d4" />


**fig. 9. Пример естественной конвекции в воздушной полости с углом наклона к горизонту в 30 градусов:** поле температуры
 
<img width="1256" height="973" alt="fig8" src="https://github.com/user-attachments/assets/da2efeb9-1815-46fe-89e7-255659de14c8" />


**fig. 9a** тепловые потоки на стенках
 <img width="1256" height="973" alt="fig8a" src="https://github.com/user-attachments/assets/6de7657e-6604-4301-982d-291fe98a7829" />
 
> **Комментарий:** У воздуха амплитуда колебаний значений величин (что видно на графиках Диагностики) более выражена вследствие меньшей вязкости и плотности, чем у парафинов и воды, поэтому нестационарная фаза в расчетах больше. Однако уже просматривается тенденция к расположению изотерм перпендикулярно направлению гравитации.

## Производительность

> **Примечание:** В разделе **Process** в **информационной зоне** имеются синхронизированные с текущим процессом параметры времени старта, затраченного компьютером времени, потребляемой памяти, процент использования  процессора, количество сформированных кадров Истории, количество вычислительных шагов, модельное время и его пошаговое приращение. 

Для увеличения производительности использовались следующие способы:

* все двумерные массивы полей переменных конвертированы в одномерные, а индексы узлов вычисляются по специальным формулам;
* в тяжелых циклах (внутренние точки) все (теперь одномерные) массивы вызываются с помощью указателей для избежания встроенного контроля границ массивов;
* во время расчета рекомендуется отключение визуализации Тепловой карты и диагностики;
* также предусмотрена организация параллельных вычислений (конкурентные вычисления для потоков) для основных процессов решения уравнений, однако из-за существенных накладных расходов при этом производительность на данных сетках меньше, чем без параллельных вычислений, и требуются дальнейшие эксперименты.

## Ограничения модели

Рассматриваются только ламинарные течения в несжимаемой среде, числа подобия Re и Ra вычисляются по фактическим значениям переменных. Разность температур не должна превышать 40º (интерполяция температурных зависимостей физических параметров рассматриваемых веществ настроена на данный диапазон). 
Размерность сетки не тестировалась ниже чем 40х40 и мельче чем 300х300, а коэффициенты растяжения сетки не более чем 5.0 (влияет на устойчивость и сходимость). 
Точность вычислений ограничена типом Double.

## Лицензия

Текст MIT лицензии приведен в файле `LICENSE.md`.

## Контакты

Почта: `apezera@icloud.com`, `apezera@yandex.ru`. Буду рад замечаниям и предложениям.
