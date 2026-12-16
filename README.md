
# ⚡ EV-TWOWHEELER-SIMULINK-MODEL

### Battery-to-Wheel Simulation of a Lightweight Electric Two-Wheeler
*MATLAB R2024b · Simulink · Simscape Electrical · Simscape Battery*

---

## 📌 Project Overview

This project models a **lightweight electric two-wheeler** in MATLAB/Simulink,
following the complete energy path from the battery to the wheel:

**Battery pack → Battery Management System → Three-phase MOSFET inverter → BLDC motor → Vehicle road load**

The model combines a MATLAB design script (road load, drive cycle, battery sizing,
motor requirements) with a Simulink model of the real power-electronic parts:
a Simscape battery pack, a six-step commutated inverter with PWM, a PI speed
controller, and a Battery Management System (BMS) that can stop the motor when
a fault occurs.

## 🎯 Objectives

1. Size the battery pack and motor from vehicle requirements (road load, gradient, drive cycle).
2. Model the battery with real cell data (Simscape Battery, 23S13P pack of Molicel P45B cells).
3. Build a **battery-fed BLDC drive** with real components, not only a behavioral model:
   MOSFET inverter, six-step commutation, PWM duty control, and a PI speed loop.
4. Measure battery voltage, current, power and energy, and motor torque, speed and power.
5. Implement a **BMS** with SOC estimation (Extended Kalman Filter and coulomb counting),
   over-voltage, under-voltage, over-current, over-temperature and sensor-fault protection.
6. Verify that every protection fault **latches and stops the inverter**, bringing the pack current to zero.
7. Compare simulation results with the analytical design calculations.
8. Extend the project with cell balancing and a CAN-based BMS–charger–vehicle messaging layer.

## 🚲 Design Targets

| Item | Target |
|---|---|
| Total mass | 200 kg (vehicle 110 + rider 75 + payload 15) |
| Top speed | 90 km/h |
| Range | 150 km |
| Maximum gradient | 15° |
| Acceleration | 0–40 km/h in 3.5 s |
| Battery pack | 23S13P, Molicel P45B cells |
| Motor (design goal) | about 10.3 kW rated, 15 kW peak, 55 N·m peak, 6000 rpm |

*********These are design targets from the sizing script. Full-speed validation of the
Simulink motor model is ongoing.************

## 🧩 What Is Built

| Module | Status |
|---|---|
| Road-load, drive-cycle and energy design script (MATLAB) | ✅ Done |
| Battery pack sizing, SOC–voltage and voltage-sag analysis | ✅ Done |
| Behavioral vehicle and battery model (120 s driving cycle) | ✅ Done |
| Six-step BLDC drive: battery → inverter → motor | ✅ Done, tuning in progress |
| BMS: EKF SOC, OV/UV/OC/OT/sensor faults, latch, inverter shutdown | ✅ Done (simulation) |
| BLDC motor design in MATLAB | 🔧 In progress |
| Cell balancing | 🔜 Planned |
| CAN messaging: BMS ↔ charger ↔ vehicle | 🔜 Planned |

## 📊 Highlights from Simulation

- The 120 s driving cycle gives about 45.6 Wh of energy, within about 3% of the design script's net figure of 46.9 Wh.
- The EKF started 30 points off the true SOC (60% against 90%) and settled within 0.16% over the 120 s run.
- In fault-injection tests, OV, UV, OC, OT and sensor faults each tripped within about 160 ms and the pack current dropped to 0 A.

## 🛠️ Tools and Skills

MATLAB · Simulink · Simscape Electrical · Simscape Battery · Stateflow · BLDC motor control ·
PWM · Battery modelling · Kalman filtering · Fault detection and protection logic

## 🔎TWO-WHEELER EV's FULL SPECIFICATIONS  FROM  SCRIPTS OUTPUTS
## Vehicle Specifications

| Parameter | Value |
|:---|:---:|
| Vehicle Mass | 110 kg |
| Rider Mass | 75 kg |
| Payload Mass | 15 kg |
| **Total Design Mass** | **200 kg** |
| Wheel Radius | 0.15 m |
| Wheelbase | 1.30 m |
| Maximum Speed | 90 km/h (25 m/s) |
| 0–40 km/h Acceleration Time | 3.5 s |
| Acceleration | 3.17 m/s² |
| Maximum Gradeability | 15° |
| Required Driving Range | 150 km |
| Drag Coefficient (Cd) | 0.65 |
| Frontal Area | 0.60 m² |
| Rolling Resistance Coefficient (Crr) | 0.015 |
## Battery Specifications

| Parameter | Value |
|:---|:---:|
| Battery Configuration | 23S13P (299 Cells) |
| Cell Type | Molicel INR21700-P45B |
| Nominal Voltage | 82.8 V |
| Maximum Voltage (Full Charge) | 96.6 V |
| Minimum Usable Voltage | 69.0 V |
| Battery Capacity | 65.0 Ah |
| Total Battery Energy | 5.382 kWh |
| Usable Energy (10–100% SOC) | 4.844 kWh |
| Pack Internal Resistance | 35.38 mΩ |
| Peak Current (0–40 km/h Acceleration) | 124.94 A |
## Motor Specifications

| Parameter | Value |
|:---|:---:|
| Rated Power | 10.3 kW |
| Peak Power | 15.0 kW |
| Peak Torque | 55 Nm |
| Continuous Torque | 35 Nm |
| Maximum Speed | 6000 RPM |
| Base Speed | 2604.4 RPM |
| Gear Ratio | 3:1 |
| Drivetrain Efficiency | 90% |
| Motor Efficiency | 92% |

## 🔒 Note

The Simulink model files are kept private. This section is a showcase of the
project.
 ## simulation video ##
https://github.com/user-attachments/assets/08d9e5b8-ea22-4edd-a911-1b27a181d371


**Author:** Dinesh Kumar S
