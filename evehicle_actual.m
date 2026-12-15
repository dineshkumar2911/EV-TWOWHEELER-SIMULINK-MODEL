%% LIGHTWEIGHT 2-WHEELER EV
% Phase 1 - Vehicle Specifications

clear;
clc;
close all;

%% Vehicle Parameters

vehicleMass = 110;       % kg
riderMass   = 75;        % kg
payloadMass = 15;        % kg

wheelRadius = 0.15;      % m
wheelbase   = 1.30;      % m

Cd = 0.65;               % aerodynamic drag coefficient

frontalArea = 0.60;      % m^2
Crr = 29.3/((110+75+15)*9.81);  % rolling resistance coefficient -> 29.3 N, same as Constant3 in actual_motor.slx

maxSpeed = 90;           % km/h
accelerationTime = 3.5;  % seconds for 0-40 km/h

continuousGrade = 10;    % degrees
maximumGrade = 15;       % degrees

requiredRange = 150;    % km

motorEfficiency = 0.92;
batteryEfficiency = 0.90;

%% Battery Cell Parameters

cellVoltage = 3.6;       % V
cellCapacity = 4.493;    % Ah  (AH of the cell in mybatterylib.Modules.ModuleType1, used by actual_motor.slx)
%% Total Vehicle Mass

totalMass = vehicleMass + riderMass + payloadMass;

fprintf('\nTotal design mass  : %.1f kg\n', totalMass);
%% Speed Conversion

maxSpeed_mps = maxSpeed / 3.6;

fprintf('Maximum speed      : %.2f m/s\n', maxSpeed_mps);
%% Acceleration Calculation

targetAccelerationSpeed = 40 / 3.6;  % m/s

acceleration = targetAccelerationSpeed / accelerationTime;

fprintf('0-40 km/h acceleration : %.2f m/s^2\n', acceleration);

%% Display Parameters

fprintf('\n=====================================\n');
fprintf('   LIGHTWEIGHT 2-WHEELER EV DESIGN\n');
fprintf('=====================================\n\n');

fprintf('Vehicle mass       : %.1f kg\n', vehicleMass);
fprintf('Rider mass         : %.1f kg\n', riderMass);
fprintf('Payload mass       : %.1f kg\n', payloadMass);

fprintf('Wheel radius       : %.2f m\n', wheelRadius);
fprintf('Wheelbase          : %.2f m\n', wheelbase);

fprintf('Maximum speed      : %.1f km/h\n', maxSpeed);
fprintf('Required range     : %.1f km\n', requiredRange);

fprintf('Maximum grade      : %.1f degrees\n', maximumGrade);

fprintf('\nBattery cell:\n');
fprintf('Cell voltage       : %.1f V\n', cellVoltage);
fprintf('Cell capacity      : %.1f Ah\n', cellCapacity);

fprintf('\n=====================================\n');
%% STEP 2 - Force Calculations

% Physical constants
g = 9.81;              % gravitational acceleration (m/s^2)
airDensity = 1.225;   % air density (kg/m^3)

%% 1. Rolling Resistance

rollingForce = Crr * totalMass * g;

%% 2. Aerodynamic Drag

aeroForce = 0.5 * airDensity * Cd * frontalArea * maxSpeed_mps^2;

%% 3. Grade Force

gradeAngle = maximumGrade;

gradeForce = totalMass * g * sind(gradeAngle);

%% 4. Acceleration Force

accelerationForce = totalMass * acceleration;

%% Total Force

totalForce = rollingForce + aeroForce + gradeForce + accelerationForce;

%% Display Results

fprintf('\n=====================================\n');
fprintf('           FORCE CALCULATIONS\n');
fprintf('=====================================\n');

fprintf('Rolling resistance : %.2f N\n', rollingForce);
fprintf('Aerodynamic drag   : %.2f N\n', aeroForce);
fprintf('Grade force        : %.2f N\n', gradeForce);
fprintf('Acceleration force : %.2f N\n', accelerationForce);

fprintf('-------------------------------------\n');
fprintf('TOTAL FORCE        : %.2f N\n', totalForce);
fprintf('=====================================\n');
%% STEP 3 - Wheel Torque Calculation

% Wheel torque required
wheelTorque = totalForce * wheelRadius;
%% STEP 4 - Motor Torque Calculation

% Initial drivetrain assumptions
gearRatio = 3.0;          % 3:1 reduction
drivetrainEfficiency = 0.90;

% Calculate motor torque
motorTorque = wheelTorque / ...
    (gearRatio * drivetrainEfficiency);
%% STEP 4A - Flat Road at 40 km/h

testSpeed_40 = 40 / 3.6;       % convert km/h to m/s

% Rolling resistance
rollingForce_40 = Crr * totalMass * g;

% Aerodynamic drag
aeroForce_40 = 0.5 * airDensity * Cd * frontalArea * testSpeed_40^2;

% No hill and no acceleration
gradeForce_40 = 0;
accelerationForce_40 = 0;

% Total force
totalForce_40 = rollingForce_40 + ...
                aeroForce_40 + ...
                gradeForce_40 + ...
                accelerationForce_40;

% Wheel power
wheelPower_40 = totalForce_40 * testSpeed_40;

% Motor input power
motorPower_40 = wheelPower_40 / drivetrainEfficiency;

% Convert to kW
motorPower_40_kW = motorPower_40 / 1000;
%% STEP 4B - Flat Road Speed Comparison

% Test speeds
speed_kmh = [40 60 90];
speed_mps = speed_kmh / 3.6;

% Rolling resistance
rollingForce_speed = Crr * totalMass * g;

% Aerodynamic drag
aeroForce_speed = 0.5 * airDensity * Cd * frontalArea .* speed_mps.^2;

% Total force on flat road
totalForce_speed = rollingForce_speed + aeroForce_speed;

% Wheel power
wheelPower_speed = totalForce_speed .* speed_mps;

% Motor input power
motorPower_speed = wheelPower_speed / drivetrainEfficiency;

% Convert to kW
motorPower_speed_kW = motorPower_speed / 1000;
%% STEP 4C - 0 to 40 km/h Acceleration

% Target speed
accelSpeed_kmh = 40;
accelSpeed_mps = accelSpeed_kmh / 3.6;

% Acceleration force
accelForce = totalMass * acceleration;

% Rolling resistance
rollingForce_accel = Crr * totalMass * g;

% Aerodynamic drag at 40 km/h
aeroForce_accel = 0.5 * airDensity * Cd * ...
                  frontalArea * accelSpeed_mps^2;

% Total force required at 40 km/h
totalForce_accel = accelForce + ...
                   rollingForce_accel + ...
                   aeroForce_accel;

% Wheel power at 40 km/h
wheelPower_accel = totalForce_accel * accelSpeed_mps;

% Motor input power
motorPower_accel = wheelPower_accel / drivetrainEfficiency;

% Convert to kW
motorPower_accel_kW = motorPower_accel / 1000;

%% Wheel Torque

wheelTorque_accel = totalForce_accel * wheelRadius;

%% Motor Torque

motorTorque_accel = wheelTorque_accel / ...
                    (gearRatio * drivetrainEfficiency);
%% STEP 4D - 10 Degree Hill Climbing

% Hill climbing test condition
hillSpeed_kmh = 30;
hillSpeed_mps = hillSpeed_kmh / 3.6;

hillAngle = 10;     % degrees

%% 1. Rolling Resistance

rollingForce_hill = Crr * totalMass * g;

%% 2. Aerodynamic Drag

aeroForce_hill = 0.5 * airDensity * Cd * ...
                 frontalArea * hillSpeed_mps^2;

%% 3. Grade Force

gradeForce_hill = totalMass * g * sind(hillAngle);

%% 4. Total Force

totalForce_hill = rollingForce_hill + ...
                  aeroForce_hill + ...
                  gradeForce_hill;

%% 5. Wheel Torque

wheelTorque_hill = totalForce_hill * wheelRadius;

%% 6. Motor Torque

motorTorque_hill = wheelTorque_hill / ...
                   (gearRatio * drivetrainEfficiency);

%% 7. Wheel Mechanical Power

wheelPower_hill = totalForce_hill * hillSpeed_mps;

%% 8. Motor Mechanical Power

motorPower_hill = wheelPower_hill / drivetrainEfficiency;

motorPower_hill_kW = motorPower_hill / 1000;
%% STEP 4E - 15 Degree Maximum Hill

% Maximum grade test condition
maxHillSpeed_kmh = 20;
maxHillSpeed_mps = maxHillSpeed_kmh / 3.6;

maxHillAngle = 15;       % degrees

%% 1. Rolling Resistance

rollingForce_maxHill = Crr * totalMass * g;

%% 2. Aerodynamic Drag

aeroForce_maxHill = 0.5 * airDensity * Cd * ...
                    frontalArea * maxHillSpeed_mps^2;

%% 3. Grade Force

gradeForce_maxHill = totalMass * g * ...
                     sind(maxHillAngle);

%% 4. Total Force

totalForce_maxHill = rollingForce_maxHill + ...
                     aeroForce_maxHill + ...
                     gradeForce_maxHill;

%% 5. Wheel Torque

wheelTorque_maxHill = totalForce_maxHill * wheelRadius;

%% 6. Motor Torque

motorTorque_maxHill = wheelTorque_maxHill / ...
                      (gearRatio * drivetrainEfficiency);

%% 7. Wheel Mechanical Power

wheelPower_maxHill = totalForce_maxHill * ...
                     maxHillSpeed_mps;

%% 8. Motor Mechanical Power

motorPower_maxHill = wheelPower_maxHill / ...
                     drivetrainEfficiency;

motorPower_maxHill_kW = motorPower_maxHill / 1000;
%% STEP 5 - MOTOR REQUIREMENT COMPARISON

%% Flat Road Test Points

testSpeeds = [40 60 90];     % km/h

flatMotorTorque = zeros(size(testSpeeds));
flatMotorPower = zeros(size(testSpeeds));

for i = 1:length(testSpeeds)

    % Convert speed
    v = testSpeeds(i) / 3.6;

    % Rolling resistance
    Frolling = Crr * totalMass * g;

    % Aerodynamic drag
    Faero = 0.5 * airDensity * Cd * ...
            frontalArea * v^2;

    % Flat road -> no grade
    Ftotal = Frolling + Faero;

    % Wheel torque
    Twheel = Ftotal * wheelRadius;

    % Motor torque
    Tmotor = Twheel / ...
             (gearRatio * drivetrainEfficiency);

    % Wheel power
    Pwheel = Ftotal * v;

    % Motor mechanical power
    Pmotor = Pwheel / drivetrainEfficiency;

    % Store results
    flatMotorTorque(i) = Tmotor;
    flatMotorPower(i) = Pmotor / 1000;
end
%% STEP 6 - BATTERY POWER CALCULATION

% Motor electrical power
batteryPower_40 = motorPower_40 / motorEfficiency;

batteryPower_60 = flatMotorPower(2) * 1000 ...
                  / motorEfficiency;

batteryPower_90 = flatMotorPower(3) * 1000 ...
                  / motorEfficiency;

batteryPower_accel = motorPower_accel ...
                     / motorEfficiency;

batteryPower_hill = motorPower_hill ...
                    / motorEfficiency;

batteryPower_maxHill = motorPower_maxHill ...
                       / motorEfficiency;

%% Include battery efficiency

batteryInput_40 = batteryPower_40 / batteryEfficiency;
batteryInput_60 = batteryPower_60 / batteryEfficiency;
batteryInput_90 = batteryPower_90 / batteryEfficiency;

batteryInput_accel = batteryPower_accel / ...
                     batteryEfficiency;

batteryInput_hill = batteryPower_hill / ...
                    batteryEfficiency;

batteryInput_maxHill = batteryPower_maxHill / ...
                       batteryEfficiency;
%% STEP 7 - SIMPLE DRIVING CYCLE

% Simulation time
dt = 0.1;                 % time step (seconds)
totalTime = 120;          % total cycle time (seconds)

time = 0:dt:totalTime;

% Speed vector in km/h
speed_kmh = zeros(size(time));

%% 1. 0-40 km/h acceleration

idx = time <= 10;

speed_kmh(idx) = ...
    40 * time(idx) / 10;

%% 2. 40 km/h cruising

idx = time > 10 & time <= 40;

speed_kmh(idx) = 40;

%% 3. 40-60 km/h acceleration

idx = time > 40 & time <= 50;

speed_kmh(idx) = ...
    40 + (60-40) * ...
    (time(idx)-40) / 10;

%% 4. 60 km/h cruising

idx = time > 50 & time <= 80;

speed_kmh(idx) = 60;

%% 5. 60-40 km/h deceleration

idx = time > 80 & time <= 90;

speed_kmh(idx) = ...
    60 - (60-40) * ...
    (time(idx)-80) / 10;

%% 6. 40 km/h cruising

idx = time > 90;

speed_kmh(idx) = 40;

%% Convert speed to m/s

speed_mps = speed_kmh / 3.6;

%% Plot Driving Cycle

figure;

plot(time, speed_kmh, 'LineWidth', 2);

xlabel('Time (s)');
ylabel('Vehicle Speed (km/h)');
title('STEP 7 - Simple EV Driving Cycle');

grid on;
%% STEP 7B - Vehicle Acceleration

acceleration_cycle = gradient(speed_mps, dt);

fprintf('\n============================================\n');
fprintf('          DRIVING CYCLE INFORMATION\n');
fprintf('============================================\n');

fprintf('Cycle duration      : %.1f seconds\n', totalTime);
fprintf('Maximum speed       : %.1f km/h\n', max(speed_kmh));
fprintf('Maximum acceleration: %.2f m/s^2\n', ...
        max(acceleration_cycle));
fprintf('Maximum deceleration: %.2f m/s^2\n', ...
        min(acceleration_cycle));

fprintf('============================================\n');
%% STEP 7C - Force Calculation During Driving Cycle

% Rolling resistance
rollingForce_cycle = ...
    Crr * totalMass * g;

% Aerodynamic drag
aeroForce_cycle = ...
    0.5 * airDensity * Cd * ...
    frontalArea .* speed_mps.^2;

% Acceleration force
accelerationForce_cycle = ...
    totalMass .* acceleration_cycle;

% Flat road
gradeForce_cycle = zeros(size(time));

% Total force
totalForce_cycle = ...
    rollingForce_cycle + ...
    aeroForce_cycle + ...
    accelerationForce_cycle;

%% Plot Forces

figure;

plot(time, totalForce_cycle, 'LineWidth', 2);

xlabel('Time (s)');
ylabel('Total Tractive Force (N)');
title('Required Tractive Force During Driving Cycle');

grid on;
%% STEP 7D - Wheel Power

wheelPower_cycle = ...
    totalForce_cycle .* speed_mps;

%% Plot Wheel Power

figure;

plot(time, wheelPower_cycle / 1000, ...
     'LineWidth', 2);

xlabel('Time (s)');
ylabel('Wheel Power (kW)');
title('Wheel Mechanical Power');

grid on;
%% STEP 7E - Motor and Battery Power

% Motor mechanical power
motorMechanicalPower_cycle = ...
    wheelPower_cycle / drivetrainEfficiency;

% Motor electrical input
motorElectricalPower_cycle = ...
    motorMechanicalPower_cycle / motorEfficiency;

% Battery power
batteryPower_cycle = ...
    motorElectricalPower_cycle / batteryEfficiency;

%% Plot Battery Power

figure;

plot(time, batteryPower_cycle / 1000, ...
     'LineWidth', 2);

xlabel('Time (s)');
ylabel('Battery Power (kW)');
title('Battery Power During Driving Cycle');

grid on;
%% STEP 7F - Energy Consumption

% Positive battery power = energy consumed
positiveBatteryPower = max(batteryPower_cycle, 0);

% Energy consumed in Wh
energyConsumed_Wh = ...
    trapz(time, positiveBatteryPower) / 3600;

fprintf('\n============================================\n');
fprintf('          ENERGY CONSUMPTION\n');
fprintf('============================================\n');

fprintf('Energy consumed : %.2f Wh\n', ...
        energyConsumed_Wh);

fprintf('Energy consumed : %.3f kWh\n', ...
        energyConsumed_Wh / 1000);

fprintf('============================================\n');
%% STEP 7G - Distance Travelled

distance_m = trapz(time, speed_mps);

distance_km = distance_m / 1000;

fprintf('\nDistance travelled : %.3f km\n', ...
        distance_km);
%% STEP 7H - Energy Consumption in Wh/km

energyPerKm = ...
    energyConsumed_Wh / distance_km;

fprintf('Energy consumption : %.2f Wh/km\n', ...
        energyPerKm);
%% STEP 8 - BATTERY ENERGY REQUIREMENT

% Required vehicle range
range_km = requiredRange;

% Battery energy required based on driving cycle
requiredEnergy_Wh = energyPerKm * range_km;

requiredEnergy_kWh = requiredEnergy_Wh / 1000;

%% Battery reserve

batteryReserve = 0.10;       % 10% reserve

% Total nominal battery energy
batteryEnergy_kWh = ...
    requiredEnergy_kWh / (1 - batteryReserve);
%% STEP 8D - BATTERY CELL CONFIGURATION

% Target battery voltage
targetBatteryVoltage = 72;       % V

% Number of cells in series
seriesCells = round(targetBatteryVoltage / cellVoltage);

% Required battery capacity
requiredBatteryAh = ...
    (batteryEnergy_kWh * 1000) / targetBatteryVoltage;

% Number of parallel cells
parallelCells = ceil( ...
    requiredBatteryAh / cellCapacity);

%% Actual battery specifications

actualBatteryVoltage = ...
    seriesCells * cellVoltage;

actualBatteryAh = ...
    parallelCells * cellCapacity;

actualBatteryEnergy_Wh = ...
    actualBatteryVoltage * actualBatteryAh;

actualBatteryEnergy_kWh = ...
    actualBatteryEnergy_Wh / 1000;

totalCells = seriesCells * parallelCells;
%% STEP 9 - REGENERATIVE BRAKING

% Regenerative braking efficiency
regenEfficiency = 0.70;

%% Identify braking periods

% Negative wheel power means vehicle is decelerating
brakingPower = min(wheelPower_cycle, 0);

%% Mechanical energy available during braking

regenMechanicalPower = abs(brakingPower);

%% Energy recovered by regenerative braking

regenEnergy_Wh = ...
    trapz(time, regenMechanicalPower) ...
    * regenEfficiency / 3600;

%% Net battery energy

netEnergy_Wh = ...
    energyConsumed_Wh - regenEnergy_Wh;

%% Net energy consumption

netEnergyPerKm = ...
    netEnergy_Wh / distance_km;
%% STEP 10 - BATTERY CURRENT AND C-RATE ANALYSIS

% Battery voltage
batteryVoltage = actualBatteryVoltage;

% Battery capacity
batteryCapacity_Ah = actualBatteryAh;

%% Battery Current Calculation

batteryCurrent_40 = batteryInput_40 / batteryVoltage;

batteryCurrent_60 = batteryInput_60 / batteryVoltage;

batteryCurrent_90 = batteryInput_90 / batteryVoltage;

batteryCurrent_accel = batteryInput_accel / batteryVoltage;

batteryCurrent_hill = batteryInput_hill / batteryVoltage;

batteryCurrent_maxHill = ...
    batteryInput_maxHill / batteryVoltage;

%% C-Rate Calculation

cRate_40 = batteryCurrent_40 / batteryCapacity_Ah;

cRate_60 = batteryCurrent_60 / batteryCapacity_Ah;

cRate_90 = batteryCurrent_90 / batteryCapacity_Ah;

cRate_accel = ...
    batteryCurrent_accel / batteryCapacity_Ah;

cRate_hill = ...
    batteryCurrent_hill / batteryCapacity_Ah;

cRate_maxHill = ...
    batteryCurrent_maxHill / batteryCapacity_Ah;
%% STEP 11 - CELL DISCHARGE CAPABILITY ANALYSIS

% Peak battery current
peakBatteryCurrent = max([ ...
    batteryCurrent_40, ...
    batteryCurrent_60, ...
    batteryCurrent_90, ...
    batteryCurrent_accel, ...
    batteryCurrent_hill, ...
    batteryCurrent_maxHill]);

% Current required from each parallel cell
cellCurrentRequired = ...
    peakBatteryCurrent / parallelCells;

% Required cell C-rate
cellCRateRequired = ...
    cellCurrentRequired / cellCapacity;
%% STEP 12 - CELL SAFETY MARGIN ANALYSIS

% Assumed cell continuous discharge capability
cellContinuousCRate = 3.0;     % C

% Assumed design safety margin
safetyMargin = 1.20;           % 20% margin

% Maximum allowable current per cell
maxCellCurrent = ...
    cellCapacity * cellContinuousCRate;

% Required current including safety margin
requiredCellCurrentWithMargin = ...
    cellCurrentRequired * safetyMargin;

% Check cell capability
cellCapabilityOK = ...
    requiredCellCurrentWithMargin <= maxCellCurrent;

%% Required parallel cells with safety margin

requiredParallelCells = ceil( ...
    (peakBatteryCurrent * safetyMargin) / maxCellCurrent);
%% STEP 13 - BATTERY CONFIGURATION OPTIMIZATION
%
% Objective:
% Automatically find the minimum-cell battery configuration
% satisfying:
%   1. Required battery energy
%   2. Target battery voltage
%   3. Peak battery current
%   4. Cell continuous C-rate
%   5. Design safety margin
%
% Configuration format:
%   NsP
%   Example: 20S15P = 20 cells in series and 15 cells in parallel

fprintf('\n');
fprintf('============================================================\n');
fprintf('        STEP 13 - BATTERY CONFIGURATION OPTIMIZATION\n');
fprintf('============================================================\n');

%% 13.1 Optimization Search Limits

% Series-cell search range
minSeriesCells = 18;
maxSeriesCells = 30;

% Parallel-cell search range
minParallelCells = 1;
maxParallelCells = 20;

%% 13.2 Design Requirements

% Required nominal battery energy
requiredEnergy_kWh_opt = batteryEnergy_kWh;

% Required nominal battery voltage
requiredVoltage_V_opt = targetBatteryVoltage;

% Peak battery current
requiredPeakCurrent_A_opt = peakBatteryCurrent;

% Cell continuous discharge capability
cellCRateLimit_opt = cellContinuousCRate;

% Cell maximum continuous current
maxCellCurrent_opt = ...
    cellCapacity * cellCRateLimit_opt;

% Safety margin
safetyMargin_opt = safetyMargin;

% Required current per cell including safety margin
requiredCellCurrentWithMargin_opt = ...
    (requiredPeakCurrent_A_opt / minParallelCells) ...
    * safetyMargin_opt;

%% 13.3 Create Optimization Result Storage

optimizationResults = [];

resultIndex = 0;

%% 13.4 Search All Battery Configurations

for Ns = minSeriesCells:maxSeriesCells

    % Battery voltage for this number of series cells
    candidateVoltage = Ns * cellVoltage;

    for Np = minParallelCells:maxParallelCells

        % Battery capacity
        candidateCapacity_Ah = ...
            Np * cellCapacity;

        % Battery energy
        candidateEnergy_Wh = ...
            candidateVoltage * candidateCapacity_Ah;

        candidateEnergy_kWh = ...
            candidateEnergy_Wh / 1000;

        % Current required from each cell
        candidateCellCurrent_A = ...
            requiredPeakCurrent_A_opt / Np;

        % Cell C-rate
        candidateCellCRate = ...
            candidateCellCurrent_A / cellCapacity;

        % Current including safety margin
        candidateCellCurrentWithMargin_A = ...
            candidateCellCurrent_A * safetyMargin_opt;

        % Total number of cells
        candidateTotalCells = ...
            Ns * Np;

        %% Individual Requirement Checks

        voltageOK = ...
            candidateVoltage >= requiredVoltage_V_opt;

        energyOK = ...
            candidateEnergy_kWh >= requiredEnergy_kWh_opt;

        currentOK = ...
            candidateCellCurrentWithMargin_A ...
            <= maxCellCurrent_opt;

        cRateOK = ...
            (candidateCellCRate * safetyMargin_opt) ...
            <= cellCRateLimit_opt;

        %% Overall PASS/FAIL

        configurationOK = ...
            voltageOK && ...
            energyOK && ...
            currentOK && ...
            cRateOK;

        %% Store Results

        resultIndex = resultIndex + 1;

        optimizationResults(resultIndex,1) = Ns;
        optimizationResults(resultIndex,2) = Np;
        optimizationResults(resultIndex,3) = candidateTotalCells;
        optimizationResults(resultIndex,4) = candidateVoltage;
        optimizationResults(resultIndex,5) = candidateCapacity_Ah;
        optimizationResults(resultIndex,6) = candidateEnergy_kWh;
        optimizationResults(resultIndex,7) = candidateCellCurrent_A;
        optimizationResults(resultIndex,8) = candidateCellCRate;
        optimizationResults(resultIndex,9) = ...
            candidateCellCurrentWithMargin_A;
        optimizationResults(resultIndex,10) = ...
            double(voltageOK);
        optimizationResults(resultIndex,11) = ...
            double(energyOK);
        optimizationResults(resultIndex,12) = ...
            double(currentOK);
        optimizationResults(resultIndex,13) = ...
            double(cRateOK);
        optimizationResults(resultIndex,14) = ...
            double(configurationOK);

    end
end

%% 13.5 Find Valid Configurations

validRows = optimizationResults( ...
    optimizationResults(:,14) == 1, :);

%% Check Whether Any Configuration Passed

if isempty(validRows)

    fprintf('\n');
    fprintf('WARNING: NO VALID BATTERY CONFIGURATION FOUND.\n');
    fprintf('Increase the S/P search limits in STEP 13.\n');
    fprintf('============================================================\n');

else

    %% 13.6 Find Minimum-Cell Configuration

    % Minimum total number of cells
    minimumCellCount = ...
        min(validRows(:,3));

    minimumCellRows = ...
        validRows(validRows(:,3) == minimumCellCount,:);

    %% If multiple configurations have the same
    % number of cells, choose the one with
    % voltage closest to the target voltage.

    voltageDifference = ...
        abs(minimumCellRows(:,4) - requiredVoltage_V_opt);

    [~, bestIndex] = min(voltageDifference);

    optimalConfiguration = ...
        minimumCellRows(bestIndex,:);

    %% Extract Optimal Configuration

    optimalSeriesCells = ...
        optimalConfiguration(1);

    optimalParallelCells = ...
        optimalConfiguration(2);

    optimalTotalCells = ...
        optimalConfiguration(3);

    optimalVoltage = ...
        optimalConfiguration(4);

    optimalCapacity_Ah = ...
        optimalConfiguration(5);

    optimalEnergy_kWh = ...
        optimalConfiguration(6);

    optimalCellCurrent_A = ...
        optimalConfiguration(7);

    optimalCellCRate = ...
        optimalConfiguration(8);

    optimalCellCurrentWithMargin_A = ...
        optimalConfiguration(9);

    %% 13.7 Calculate Additional Information

    energyMargin_kWh = ...
        optimalEnergy_kWh - requiredEnergy_kWh_opt;

    energyMargin_percent = ...
        (energyMargin_kWh / requiredEnergy_kWh_opt) * 100;

    voltageDifference_V = ...
        optimalVoltage - requiredVoltage_V_opt;

    currentMargin_A = ...
        maxCellCurrent_opt ...
        - optimalCellCurrentWithMargin_A;

    currentMargin_percent = ...
        (currentMargin_A / maxCellCurrent_opt) * 100;

    %% 13.8 Display Optimization Requirements

    fprintf('\n');
    fprintf('------------------------------------------------------------\n');
    fprintf('                 OPTIMIZATION REQUIREMENTS\n');
    fprintf('------------------------------------------------------------\n');

    fprintf('Required battery energy       : %.3f kWh\n', ...
        requiredEnergy_kWh_opt);

    fprintf('Target battery voltage        : %.1f V\n', ...
        requiredVoltage_V_opt);

    fprintf('Peak battery current          : %.2f A\n', ...
        requiredPeakCurrent_A_opt);

    fprintf('Cell capacity                 : %.2f Ah\n', ...
        cellCapacity);

    fprintf('Cell continuous C-rate limit  : %.2f C\n', ...
        cellCRateLimit_opt);

    fprintf('Safety margin                 : %.0f %%\n', ...
        (safetyMargin_opt - 1) * 100);

    fprintf('Maximum cell current          : %.2f A\n', ...
        maxCellCurrent_opt);

    %% 13.9 Display Optimal Configuration

    fprintf('\n');
    fprintf('============================================================\n');
    fprintf('                 OPTIMAL BATTERY CONFIGURATION\n');
    fprintf('============================================================\n');

    fprintf('Series cells                  : %d S\n', ...
        optimalSeriesCells);

    fprintf('Parallel cells                : %d P\n', ...
        optimalParallelCells);

    fprintf('Total cells                   : %d\n', ...
        optimalTotalCells);

    fprintf('Actual battery voltage        : %.1f V\n', ...
        optimalVoltage);

    fprintf('Battery capacity              : %.1f Ah\n', ...
        optimalCapacity_Ah);

    fprintf('Battery energy                : %.3f kWh\n', ...
        optimalEnergy_kWh);

    fprintf('------------------------------------------------------------\n');

    fprintf('Peak battery current          : %.2f A\n', ...
        requiredPeakCurrent_A_opt);

    fprintf('Peak current per cell        : %.2f A\n', ...
        optimalCellCurrent_A);

    fprintf('Current per cell + margin    : %.2f A\n', ...
        optimalCellCurrentWithMargin_A);

    fprintf('Cell C-rate                  : %.2f C\n', ...
        optimalCellCRate);

    fprintf('Cell C-rate + margin         : %.2f C\n', ...
        optimalCellCRate * safetyMargin_opt);

    fprintf('------------------------------------------------------------\n');

    fprintf('Energy margin                 : %.3f kWh\n', ...
        energyMargin_kWh);

    fprintf('Energy margin                 : %.1f %%\n', ...
        energyMargin_percent);

    fprintf('Voltage difference            : %.2f V\n', ...
        voltageDifference_V);

    fprintf('Cell current margin           : %.2f A\n', ...
        currentMargin_A);

    fprintf('Cell current margin           : %.1f %%\n', ...
        currentMargin_percent);

    fprintf('------------------------------------------------------------\n');

    fprintf('OPTIMIZATION RESULT            : PASS\n');

    fprintf('============================================================\n');

    %% 13.10 Display Candidate Configurations

    fprintf('\n');
    fprintf('============================================================\n');
    fprintf('       VALID BATTERY CONFIGURATIONS\n');
    fprintf('============================================================\n');

    fprintf('%-8s %-8s %-10s %-12s %-12s %-12s\n', ...
        'Series', ...
        'Parallel', ...
        'Cells', ...
        'Voltage(V)', ...
        'Energy(kWh)', ...
        'Cell C-rate');

    fprintf('------------------------------------------------------------\n');

    % Sort valid configurations by total cell count
    validRowsSorted = ...
        sortrows(validRows,[3 4]);

    % Display up to first 20 valid configurations
    numberToDisplay = ...
        min(20,size(validRowsSorted,1));

    for i = 1:numberToDisplay

        fprintf('%-8.0f %-8.0f %-10.0f %-12.1f %-12.3f %-12.2f\n', ...
            validRowsSorted(i,1), ...
            validRowsSorted(i,2), ...
            validRowsSorted(i,3), ...
            validRowsSorted(i,4), ...
            validRowsSorted(i,6), ...
            validRowsSorted(i,8));

    end

    fprintf('============================================================\n');

    %% 13.11 Compare With Existing Configuration

    existingSeriesCells = seriesCells;
    existingParallelCells = parallelCells;

    existingTotalCells = ...
        existingSeriesCells * existingParallelCells;

    fprintf('\n');
    fprintf('============================================================\n');
    fprintf('       EXISTING vs OPTIMIZED CONFIGURATION\n');
    fprintf('============================================================\n');

    fprintf('\nExisting configuration:\n');

    fprintf('Configuration       : %dS%dP\n', ...
        existingSeriesCells, ...
        existingParallelCells);

    fprintf('Total cells         : %d\n', ...
        existingTotalCells);

    fprintf('Battery voltage     : %.1f V\n', ...
        actualBatteryVoltage);

    fprintf('Battery capacity    : %.1f Ah\n', ...
        actualBatteryAh);

    fprintf('Battery energy      : %.3f kWh\n', ...
        actualBatteryEnergy_kWh);

    fprintf('\nOptimized configuration:\n');

    fprintf('Configuration       : %dS%dP\n', ...
        optimalSeriesCells, ...
        optimalParallelCells);

    fprintf('Total cells         : %d\n', ...
        optimalTotalCells);

    fprintf('Battery voltage     : %.1f V\n', ...
        optimalVoltage);

    fprintf('Battery capacity    : %.1f Ah\n', ...
        optimalCapacity_Ah);

    fprintf('Battery energy      : %.3f kWh\n', ...
        optimalEnergy_kWh);

    fprintf('------------------------------------------------------------\n');

    cellsSaved = ...
        existingTotalCells - optimalTotalCells;

    if cellsSaved > 0

        fprintf('Cells saved         : %d\n', ...
            cellsSaved);

        fprintf('Cell reduction      : %.1f %%\n', ...
            (cellsSaved / existingTotalCells) * 100);

    elseif cellsSaved == 0

        fprintf('Cells saved         : 0\n');
        fprintf('Configuration cell count is unchanged.\n');

    else

        fprintf('Additional cells    : %d\n', ...
            abs(cellsSaved));

        fprintf('Optimization found a safer valid configuration.\n');

    end

    fprintf('============================================================\n');

end

%% 13.12 Final Design Summary

fprintf('\n');
fprintf('============================================================\n');
fprintf('             STEP 13 FINAL DESIGN SUMMARY\n');
fprintf('============================================================\n');

if isempty(validRows)

    fprintf('STATUS : NO VALID CONFIGURATION FOUND\n');

else

    fprintf('Optimal configuration : %dS%dP\n', ...
        optimalSeriesCells, ...
        optimalParallelCells);

    fprintf('Total cells           : %d\n', ...
        optimalTotalCells);

    fprintf('Battery voltage       : %.1f V\n', ...
        optimalVoltage);

    fprintf('Battery capacity      : %.1f Ah\n', ...
        optimalCapacity_Ah);

    fprintf('Battery energy        : %.3f kWh\n', ...
        optimalEnergy_kWh);

    fprintf('Peak current          : %.2f A\n', ...
        requiredPeakCurrent_A_opt);

    fprintf('Current per cell      : %.2f A\n', ...
        optimalCellCurrent_A);

    fprintf('Cell C-rate           : %.2f C\n', ...
        optimalCellCRate);

    fprintf('Safety margin         : %.0f %%\n', ...
        (safetyMargin_opt - 1) * 100);

    fprintf('------------------------------------------------------------\n');

    if optimalCellCurrentWithMargin_A <= maxCellCurrent_opt

        fprintf('CELL CURRENT          : PASS\n');

    else

        fprintf('CELL CURRENT          : FAIL\n');

    end

    if optimalEnergy_kWh >= requiredEnergy_kWh_opt

        fprintf('ENERGY REQUIREMENT    : PASS\n');

    else

        fprintf('ENERGY REQUIREMENT    : FAIL\n');

    end

    if optimalVoltage >= requiredVoltage_V_opt

        fprintf('VOLTAGE REQUIREMENT   : PASS\n');

    else

        fprintf('VOLTAGE REQUIREMENT   : FAIL\n');

    end

    fprintf('------------------------------------------------------------\n');
    fprintf('OVERALL DESIGN        : PASS\n');
    fprintf('============================================================\n');

end
%% STEP 14 - BATTERY OPERATING VOLTAGE & SOC RANGE
%
% This section calculates the battery voltage at different SOC levels
% using the optimized battery configuration from STEP 13.
%
% Optimized configuration:
%   23S13P
%
% NOTE:
% The cell voltage values below are a simplified design model.
% Later, these should be replaced with actual cell OCV/SOC data
% from the selected cell datasheet.

fprintf('\n');
fprintf('============================================================\n');
fprintf('       STEP 14 - BATTERY OPERATING VOLTAGE & SOC\n');
fprintf('============================================================\n');

%% 14.1 Use Optimized Configuration

if isempty(validRows)

    fprintf('\nERROR: No valid battery configuration was found in STEP 13.\n');
    fprintf('STEP 14 cannot continue.\n');

else

    % Use optimized configuration from STEP 13
    Ns_opt = optimalSeriesCells;
    Np_opt = optimalParallelCells;

    totalCells_opt = Ns_opt * Np_opt;

    %% 14.2 Cell Voltage Model

    % Maximum cell voltage
    cellMaxVoltage = 4.20;       % V

    % Nominal cell voltage
    cellNominalVoltage = 3.60;   % V

    % Minimum usable cell voltage
    cellMinVoltage = 3.00;       % V

    %% 14.3 Battery Voltage Limits

    % Maximum pack voltage
    maxPackVoltage = ...
        Ns_opt * cellMaxVoltage;

    % Nominal pack voltage
    nominalPackVoltage = ...
        Ns_opt * cellNominalVoltage;

    % Minimum usable pack voltage
    minPackVoltage = ...
        Ns_opt * cellMinVoltage;

    %% 14.4 SOC Vector

    SOC_percent = [100 90 80 70 60 50 40 30 20 10 0];

    %% 14.5 Approximate Cell Voltage vs SOC

    % Simplified OCV/SOC approximation
    %
    % 100% -> 4.20 V
    % 90%  -> 4.10 V
    % 80%  -> 4.05 V
    % 70%  -> 3.95 V
    % 60%  -> 3.85 V
    % 50%  -> 3.75 V
    % 40%  -> 3.65 V
    % 30%  -> 3.55 V
    % 20%  -> 3.45 V
    % 10%  -> 3.30 V
    % 0%   -> 3.00 V

    cellVoltage_SOC = [ ...
        4.20 ...
        4.10 ...
        4.05 ...
        3.95 ...
        3.85 ...
        3.75 ...
        3.65 ...
        3.55 ...
        3.45 ...
        3.30 ...
        3.00];

    %% 14.6 Calculate Pack Voltage

    packVoltage_SOC = ...
        Ns_opt .* cellVoltage_SOC;

    %% 14.7 Calculate Battery Capacity

    optimizedBatteryCapacity_Ah = ...
        Np_opt * cellCapacity;

    %% 14.8 Calculate Energy at Each SOC

    % Approximate energy remaining
    %
    % This is an approximate SOC-energy relationship.
    % Later this can be replaced by actual battery discharge data.

    SOC_fraction = SOC_percent / 100;

    remainingEnergy_kWh = ...
        optimalEnergy_kWh .* SOC_fraction;

    %% 14.9 Display Battery Configuration

    fprintf('\n');
    fprintf('------------------------------------------------------------\n');
    fprintf('             OPTIMIZED BATTERY CONFIGURATION\n');
    fprintf('------------------------------------------------------------\n');

    fprintf('Series cells             : %d S\n', Ns_opt);
    fprintf('Parallel cells           : %d P\n', Np_opt);
    fprintf('Total cells              : %d\n', totalCells_opt);

    fprintf('Cell capacity            : %.2f Ah\n', ...
        cellCapacity);

    fprintf('Battery capacity         : %.2f Ah\n', ...
        optimizedBatteryCapacity_Ah);

    fprintf('------------------------------------------------------------\n');

    fprintf('Cell maximum voltage     : %.2f V\n', ...
        cellMaxVoltage);

    fprintf('Cell nominal voltage     : %.2f V\n', ...
        cellNominalVoltage);

    fprintf('Cell minimum voltage     : %.2f V\n', ...
        cellMinVoltage);

    fprintf('------------------------------------------------------------\n');

    fprintf('Pack maximum voltage     : %.2f V\n', ...
        maxPackVoltage);

    fprintf('Pack nominal voltage     : %.2f V\n', ...
        nominalPackVoltage);

    fprintf('Pack minimum voltage     : %.2f V\n', ...
        minPackVoltage);

    fprintf('============================================================\n');

    %% 14.10 Display SOC vs Voltage Table

    fprintf('\n');
    fprintf('============================================================\n');
    fprintf('              SOC - BATTERY VOLTAGE ANALYSIS\n');
    fprintf('============================================================\n');

    fprintf('%-12s %-15s %-18s\n', ...
        'SOC (%)', ...
        'Cell Voltage (V)', ...
        'Pack Voltage (V)');

    fprintf('------------------------------------------------------------\n');

    for i = 1:length(SOC_percent)

        fprintf('%-12.0f %-15.2f %-18.2f\n', ...
            SOC_percent(i), ...
            cellVoltage_SOC(i), ...
            packVoltage_SOC(i));

    end

    fprintf('============================================================\n');

    %% 14.11 Display SOC vs Energy

    fprintf('\n');
    fprintf('============================================================\n');
    fprintf('               SOC - ENERGY ANALYSIS\n');
    fprintf('============================================================\n');

    fprintf('%-12s %-20s\n', ...
        'SOC (%)', ...
        'Approx. Energy (kWh)');

    fprintf('------------------------------------------------------------\n');

    for i = 1:length(SOC_percent)

        fprintf('%-12.0f %-20.3f\n', ...
            SOC_percent(i), ...
            remainingEnergy_kWh(i));

    end

    fprintf('============================================================\n');

    %% 14.12 Define Practical Operating Window

    % Recommended usable SOC window
    maximumOperatingSOC = 100;    % %
    minimumOperatingSOC = 10;     % %

    % Find corresponding voltages

    maxOperatingVoltage = ...
        packVoltage_SOC(1);

    minOperatingVoltage = ...
        packVoltage_SOC(end-1);

    %% 14.13 Usable Energy

    usableSOC_fraction = ...
        (maximumOperatingSOC - minimumOperatingSOC) / 100;

    usableBatteryEnergy_kWh = ...
        optimalEnergy_kWh * usableSOC_fraction;

    %% 14.14 Display Operating Window

    fprintf('\n');
    fprintf('============================================================\n');
    fprintf('             PRACTICAL BATTERY OPERATING WINDOW\n');
    fprintf('============================================================\n');

    fprintf('Maximum operating SOC   : %.0f %%\n', ...
        maximumOperatingSOC);

    fprintf('Minimum operating SOC   : %.0f %%\n', ...
        minimumOperatingSOC);

    fprintf('Maximum operating voltage : %.2f V\n', ...
        maxOperatingVoltage);

    fprintf('Minimum operating voltage : %.2f V\n', ...
        minOperatingVoltage);

    fprintf('SOC window              : %.0f - %.0f %%\n', ...
        minimumOperatingSOC, ...
        maximumOperatingSOC);

    fprintf('Usable SOC fraction     : %.0f %%\n', ...
        usableSOC_fraction * 100);

    fprintf('Approx. usable energy   : %.3f kWh\n', ...
        usableBatteryEnergy_kWh);

    fprintf('============================================================\n');

    %% 14.15 Plot Battery Voltage vs SOC

    figure;

    plot(SOC_percent, packVoltage_SOC, ...
        'o-', ...
        'LineWidth', 2);

    xlabel('State of Charge (SOC) [%]');
    ylabel('Battery Pack Voltage [V]');

    title(sprintf( ...
        'STEP 14 - Battery Voltage vs SOC (%dS%dP)', ...
        Ns_opt, Np_opt));

    grid on;

    %% Reverse X-axis so 100% SOC appears on the left

    set(gca, 'XDir', 'reverse');

    %% 14.16 Plot Cell Voltage vs SOC

    figure;

    plot(SOC_percent, cellVoltage_SOC, ...
        'o-', ...
        'LineWidth', 2);

    xlabel('State of Charge (SOC) [%]');
    ylabel('Cell Voltage [V]');

    title('STEP 14 - Cell Voltage vs SOC');

    grid on;

    set(gca, 'XDir', 'reverse');

    %% 14.17 Final Summary

    fprintf('\n');
    fprintf('============================================================\n');
    fprintf('             STEP 14 FINAL DESIGN SUMMARY\n');
    fprintf('============================================================\n');

    fprintf('Battery configuration : %dS%dP\n', ...
        Ns_opt, Np_opt);

    fprintf('Total cells           : %d\n', ...
        totalCells_opt);

    fprintf('Nominal voltage       : %.2f V\n', ...
        nominalPackVoltage);

    fprintf('Maximum voltage       : %.2f V\n', ...
        maxPackVoltage);

    fprintf('Minimum usable voltage: %.2f V\n', ...
        minPackVoltage);

    fprintf('Battery capacity      : %.2f Ah\n', ...
        optimizedBatteryCapacity_Ah);

    fprintf('Battery energy        : %.3f kWh\n', ...
        optimalEnergy_kWh);

    fprintf('Usable energy         : %.3f kWh\n', ...
        usableBatteryEnergy_kWh);

    fprintf('Operating SOC         : %.0f - %.0f %%\n', ...
        minimumOperatingSOC, ...
        maximumOperatingSOC);

    fprintf('------------------------------------------------------------\n');

    fprintf('STEP 14 STATUS        : COMPLETE\n');

    fprintf('============================================================\n');

end
%% =========================================================
% STEP 15 - BATTERY INTERNAL RESISTANCE + VOLTAGE SAG
% =========================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf('      STEP 15 - BATTERY INTERNAL RESISTANCE + VOLTAGE SAG\n');
fprintf('============================================================\n');

%% ---------------------------------------------------------
% 15A. Cell Internal Resistance
% ---------------------------------------------------------

% Temporary engineering assumption.
% Replace this later with the actual cell datasheet value.

cellInternalResistance = 20e-3;     % Ohm per cell

fprintf('Cell internal resistance       : %.2f mOhm\n', ...
    cellInternalResistance * 1000);


%% ---------------------------------------------------------
% 15B. Optimized Battery Configuration
% ---------------------------------------------------------

Ns = optimalSeriesCells;
Np = optimalParallelCells;

fprintf('Battery configuration           : %dS%dP\n', ...
    Ns, Np);

fprintf('Number of series cells          : %d\n', ...
    Ns);

fprintf('Number of parallel cells        : %d\n', ...
    Np);


%% ---------------------------------------------------------
% 15C. Optimized Battery Voltage
% ---------------------------------------------------------

% Use nominal voltage of the optimized battery

nominalCellVoltage_15 = cellVoltage;

optimizedBatteryVoltage = ...
    Ns * nominalCellVoltage_15;

fprintf('Optimized nominal voltage       : %.2f V\n', ...
    optimizedBatteryVoltage);


%% ---------------------------------------------------------
% 15D. Battery Internal Resistance
% ---------------------------------------------------------

% Resistance of one series string

seriesStringResistance = ...
    Ns * cellInternalResistance;

% Parallel strings reduce total resistance

batteryInternalResistance = ...
    seriesStringResistance / Np;

fprintf('Battery internal resistance     : %.2f mOhm\n', ...
    batteryInternalResistance * 1000);


%% ---------------------------------------------------------
% 15E. Recalculate Battery Current
%      Using Optimized Battery Voltage
% ---------------------------------------------------------

% IMPORTANT:
% STEP 10 currents were calculated using the old 20S15P / 72 V
% configuration.
%
% Here we recalculate the currents using the optimized
% 23S13P battery voltage.

current_40_opt = ...
    batteryInput_40 / optimizedBatteryVoltage;

current_60_opt = ...
    batteryInput_60 / optimizedBatteryVoltage;

current_90_opt = ...
    batteryInput_90 / optimizedBatteryVoltage;

current_accel_opt = ...
    batteryInput_accel / optimizedBatteryVoltage;

current_hill_opt = ...
    batteryInput_hill / optimizedBatteryVoltage;

current_maxHill_opt = ...
    batteryInput_maxHill / optimizedBatteryVoltage;


%% ---------------------------------------------------------
% 15F. Store Operating Currents
% ---------------------------------------------------------

operatingCurrents = [ ...
    current_40_opt, ...
    current_60_opt, ...
    current_90_opt, ...
    current_accel_opt, ...
    current_hill_opt, ...
    current_maxHill_opt];


operatingNames = { ...
    'Flat @ 40 km/h', ...
    'Flat @ 60 km/h', ...
    'Flat @ 90 km/h', ...
    '0-40 km/h acceleration', ...
    '10 deg hill @ 30 km/h', ...
    '15 deg hill @ 20 km/h'};


%% ---------------------------------------------------------
% 15G. Voltage Sag
% ---------------------------------------------------------

% Voltage sag:
%
% V_sag = I * R

voltageSag = ...
    operatingCurrents .* batteryInternalResistance;


% Terminal battery voltage under load

terminalVoltage = ...
    optimizedBatteryVoltage - voltageSag;


%% ---------------------------------------------------------
% 15H. Battery Internal Power Loss
% ---------------------------------------------------------

% Battery loss:
%
% P_loss = I^2 * R

batteryPowerLoss = ...
    operatingCurrents.^2 .* ...
    batteryInternalResistance;


%% ---------------------------------------------------------
% 15I. Display Voltage Sag Results
% ---------------------------------------------------------

fprintf('\n');
fprintf('------------------------------------------------------------\n');

fprintf('%-27s %10s %10s %13s %12s\n', ...
    'Operating Condition', ...
    'Current(A)', ...
    'Sag(V)', ...
    'Terminal(V)', ...
    'Loss(W)');

fprintf('------------------------------------------------------------\n');

for i = 1:length(operatingCurrents)

    fprintf('%-27s %10.2f %10.2f %13.2f %12.2f\n', ...
        operatingNames{i}, ...
        operatingCurrents(i), ...
        voltageSag(i), ...
        terminalVoltage(i), ...
        batteryPowerLoss(i));

end

fprintf('------------------------------------------------------------\n');


%% ---------------------------------------------------------
% 15J. Find Worst-Case Condition
% ---------------------------------------------------------

[maxVoltageSag, sagIndex] = ...
    max(voltageSag);

worstCurrent = ...
    operatingCurrents(sagIndex);

worstTerminalVoltage = ...
    terminalVoltage(sagIndex);

worstPowerLoss = ...
    batteryPowerLoss(sagIndex);


fprintf('\n');
fprintf('============================================================\n');
fprintf('             WORST-CASE BATTERY CONDITION\n');
fprintf('============================================================\n');

fprintf('Condition                      : %s\n', ...
    operatingNames{sagIndex});

fprintf('Battery current                : %.2f A\n', ...
    worstCurrent);

fprintf('Voltage sag                    : %.2f V\n', ...
    maxVoltageSag);

fprintf('Terminal voltage               : %.2f V\n', ...
    worstTerminalVoltage);

fprintf('Battery internal power loss    : %.2f W\n', ...
    worstPowerLoss);

fprintf('============================================================\n');


%% ---------------------------------------------------------
% 15K. Minimum Battery Voltage Check
% ---------------------------------------------------------

% STEP 14 minimum usable voltage

minimumAllowedVoltage = ...
    minPackVoltage;


fprintf('\n');
fprintf('------------------------------------------------------------\n');

fprintf('Minimum usable battery voltage : %.2f V\n', ...
    minimumAllowedVoltage);

fprintf('Worst loaded battery voltage   : %.2f V\n', ...
    worstTerminalVoltage);


if worstTerminalVoltage >= minimumAllowedVoltage

    fprintf('VOLTAGE SAG CHECK              : PASS\n');

else

    fprintf('VOLTAGE SAG CHECK              : FAIL\n');

end

fprintf('------------------------------------------------------------\n');


%% ---------------------------------------------------------
% 15L. Battery Heat Generation
% ---------------------------------------------------------

batteryHeatGeneration = ...
    worstPowerLoss;

fprintf('Battery heat generation        : %.2f W\n', ...
    batteryHeatGeneration);


%% ---------------------------------------------------------
% 15M. Voltage Sag Percentage
% ---------------------------------------------------------

worstVoltageSagPercent = ...
    (maxVoltageSag / optimizedBatteryVoltage) * 100;

fprintf('Worst voltage sag              : %.2f %%\n', ...
    worstVoltageSagPercent);


%% ---------------------------------------------------------
% 15N. Voltage Sag Plot
% ---------------------------------------------------------

figure;

plot(operatingCurrents, terminalVoltage, ...
    'o-', ...
    'LineWidth', 2);

grid on;

xlabel('Battery Current (A)');
ylabel('Terminal Voltage (V)');

title(sprintf( ...
    'STEP 15 - Battery Terminal Voltage Under Load (%dS%dP)', ...
    Ns, Np));


%% ---------------------------------------------------------
% 15O. Battery Internal Power Loss Plot
% ---------------------------------------------------------

figure;

plot(operatingCurrents, batteryPowerLoss, ...
    'o-', ...
    'LineWidth', 2);

grid on;

xlabel('Battery Current (A)');
ylabel('Battery Internal Power Loss (W)');

title(sprintf( ...
    'STEP 15 - Battery Internal Power Loss (%dS%dP)', ...
    Ns, Np));


%% ---------------------------------------------------------
% 15P. Final STEP 15 Summary
% ---------------------------------------------------------

fprintf('\n');
fprintf('============================================================\n');
fprintf('             STEP 15 FINAL DESIGN SUMMARY\n');
fprintf('============================================================\n');

fprintf('Battery configuration          : %dS%dP\n', ...
    Ns, Np);

fprintf('Nominal battery voltage        : %.2f V\n', ...
    optimizedBatteryVoltage);

fprintf('Battery internal resistance     : %.2f mOhm\n', ...
    batteryInternalResistance * 1000);

fprintf('Worst-case current             : %.2f A\n', ...
    worstCurrent);

fprintf('Worst-case voltage sag         : %.2f V\n', ...
    maxVoltageSag);

fprintf('Worst-case voltage sag         : %.2f %%\n', ...
    worstVoltageSagPercent);

fprintf('Worst-case terminal voltage    : %.2f V\n', ...
    worstTerminalVoltage);

fprintf('Worst-case battery power loss  : %.2f W\n', ...
    worstPowerLoss);

fprintf('------------------------------------------------------------\n');

if worstTerminalVoltage >= minimumAllowedVoltage

    fprintf('BATTERY VOLTAGE SAG            : PASS\n');

else

    fprintf('BATTERY VOLTAGE SAG            : FAIL\n');

end

fprintf('============================================================\n');
%% =========================================================
% STEP 16 — PEAK POWER + ACCELERATION STRESS ANALYSIS
% =========================================================
% Purpose:
%   Check whether the optimized 23S13P battery can supply
%   the power/current required for:
%       1. 0–40 km/h acceleration
%       2. 15 degree hill climbing
%
% Battery -> Inverter -> Motor -> Wheel
% =========================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf('        STEP 16 PEAK POWER + ACCELERATION STRESS\n');
fprintf('============================================================\n');

%% 16A. Optimized battery parameters

Ns_16 = optimalSeriesCells;
Np_16 = optimalParallelCells;

batteryVoltage_16 = Ns_16 * cellVoltage;
batteryCapacity_16 = Np_16 * cellCapacity;

batteryEnergy_16 = batteryVoltage_16 * batteryCapacity_16;

fprintf('Battery configuration       : %dS%dP\n', Ns_16, Np_16);
fprintf('Nominal battery voltage     : %.2f V\n', batteryVoltage_16);
fprintf('Battery capacity            : %.2f Ah\n', batteryCapacity_16);
fprintf('Battery energy              : %.3f kWh\n', ...
    batteryEnergy_16/1000);

%% 16B. Peak motor power during 0-40 km/h acceleration

% STEP 4C already calculated the required motor power
% for the specified acceleration time.

peakMotorPower_accel_W = motorPower_accel;

%% 16C. Peak battery input power

% Motor efficiency:
% Battery -> inverter/motor system

peakBatteryPower_accel_W = peakMotorPower_accel_W / motorEfficiency;

% Include battery efficiency to determine battery-side input

peakBatteryInput_accel_W = peakBatteryPower_accel_W / batteryEfficiency;

%% 16D. Battery current during peak acceleration

peakBatteryCurrent_accel_A = ...
    peakBatteryInput_accel_W / batteryVoltage_16;

%% 16E. Current carried by each parallel cell

peakCellCurrent_accel_A = ...
    peakBatteryCurrent_accel_A / Np_16;

%% 16F. Cell C-rate

peakCellCRate_accel = ...
    peakCellCurrent_accel_A / cellCapacity;

%% 16G. Apply safety margin

currentSafetyMargin_16 = 1.20;

peakCellCurrentWithMargin_A = ...
    peakCellCurrent_accel_A * currentSafetyMargin_16;

peakCellCRateWithMargin = ...
    peakCellCRate_accel * currentSafetyMargin_16;

%% 16H. Compare against assumed cell capability

cellContinuousCRate_16 = 3.0;

maxContinuousCellCurrent_16 = ...
    cellCapacity * cellContinuousCRate_16;

accelerationCurrentPASS = ...
    peakCellCurrentWithMargin_A <= maxContinuousCellCurrent_16;

accelerationCRatePASS = ...
    peakCellCRateWithMargin <= cellContinuousCRate_16;

%% 16I. 15 degree hill power

hillMotorPower_15deg_W = motorPower_maxHill;

hillBatteryPower_15deg_W = ...
    hillMotorPower_15deg_W / motorEfficiency;

hillBatteryInput_15deg_W = ...
    hillBatteryPower_15deg_W / batteryEfficiency;

hillBatteryCurrent_15deg_A = ...
    hillBatteryInput_15deg_W / batteryVoltage_16;

hillCellCurrent_15deg_A = ...
    hillBatteryCurrent_15deg_A / Np_16;

hillCellCRate_15deg = ...
    hillCellCurrent_15deg_A / cellCapacity;

%% 16J. Motor power recommendation

% Add 20% engineering margin to the highest calculated
% motor mechanical power requirement.

peakRequiredMotorPower_W = ...
    max([peakMotorPower_accel_W, hillMotorPower_15deg_W]);

recommendedMotorPower_W = ...
    peakRequiredMotorPower_W * 1.20;

recommendedMotorPower_kW = ...
    recommendedMotorPower_W / 1000;

%% 16K. Print acceleration results

fprintf('\n');
fprintf('------------------------------------------------------------\n');
fprintf('0-40 km/h ACCELERATION STRESS\n');
fprintf('------------------------------------------------------------\n');

fprintf('Required motor power       : %.2f kW\n', ...
    peakMotorPower_accel_W/1000);

fprintf('Peak battery power         : %.2f kW\n', ...
    peakBatteryInput_accel_W/1000);

fprintf('Peak battery current       : %.2f A\n', ...
    peakBatteryCurrent_accel_A);

fprintf('Peak current per cell      : %.2f A\n', ...
    peakCellCurrent_accel_A);

fprintf('Peak cell C-rate           : %.2f C\n', ...
    peakCellCRate_accel);

fprintf('Current + 20%% margin       : %.2f A/cell\n', ...
    peakCellCurrentWithMargin_A);

fprintf('C-rate + 20%% margin        : %.2f C\n', ...
    peakCellCRateWithMargin);

if accelerationCurrentPASS
    fprintf('Acceleration current       : PASS\n');
else
    fprintf('Acceleration current       : FAIL\n');
end

if accelerationCRatePASS
    fprintf('Acceleration C-rate        : PASS\n');
else
    fprintf('Acceleration C-rate        : FAIL\n');
end

%% 16L. Print hill results

fprintf('\n');
fprintf('------------------------------------------------------------\n');
fprintf('15 DEGREE HILL STRESS\n');
fprintf('------------------------------------------------------------\n');

fprintf('Required motor power       : %.2f kW\n', ...
    hillMotorPower_15deg_W/1000);

fprintf('Battery input power        : %.2f kW\n', ...
    hillBatteryInput_15deg_W/1000);

fprintf('Battery current            : %.2f A\n', ...
    hillBatteryCurrent_15deg_A);

fprintf('Current per cell           : %.2f A\n', ...
    hillCellCurrent_15deg_A);

fprintf('Cell C-rate                : %.2f C\n', ...
    hillCellCRate_15deg);

%% 16M. Motor recommendation

fprintf('\n');
fprintf('------------------------------------------------------------\n');
fprintf('POWERTRAIN MOTOR RECOMMENDATION\n');
fprintf('------------------------------------------------------------\n');

fprintf('Maximum calculated motor power : %.2f kW\n', ...
    peakRequiredMotorPower_W/1000);

fprintf('Recommended motor rating       : %.2f kW\n', ...
    recommendedMotorPower_kW);

fprintf('Recommended rating includes    : 20%% engineering margin\n');

%% 16N. Overall assessment

fprintf('\n');
fprintf('============================================================\n');
fprintf('STEP 16 FINAL POWERTRAIN ASSESSMENT\n');
fprintf('============================================================\n');

if accelerationCurrentPASS && accelerationCRatePASS
    fprintf('0-40 acceleration battery     : PASS\n');
else
    fprintf('0-40 acceleration battery     : CHECK REQUIRED\n');
end

if hillCellCRate_15deg <= cellContinuousCRate_16
    fprintf('15 degree hill battery        : PASS\n');
else
    fprintf('15 degree hill battery        : CHECK REQUIRED\n');
end

fprintf('Recommended motor rating      : %.2f kW\n', ...
    recommendedMotorPower_kW);

fprintf('============================================================\n');
%% =========================================================
% STEP 17 — MOTOR TORQUE-SPEED & OPERATING POINT ANALYSIS
% =========================================================
% Purpose:
%   Determine motor RPM, torque and power requirements at
%   different vehicle operating speeds.
%
%   Vehicle -> Wheel -> Gearbox -> Motor
% =========================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf('       STEP 17 MOTOR TORQUE-SPEED ANALYSIS\n');
fprintf('============================================================\n');

%% 17A. Motor and drivetrain parameters

gearRatio_17 = gearRatio;
wheelRadius_17 = wheelRadius;
drivetrainEfficiency_17 = drivetrainEfficiency;

fprintf('Gear ratio                  : %.2f : 1\n', gearRatio_17);
fprintf('Wheel radius                : %.3f m\n', wheelRadius_17);
fprintf('Drivetrain efficiency       : %.1f %%\n', ...
    drivetrainEfficiency_17*100);

%% 17B. Vehicle operating speeds

vehicleSpeeds_kmh = [20 30 40 60 90];

vehicleSpeeds_ms = vehicleSpeeds_kmh / 3.6;

%% 17C. Wheel rotational speed

wheelRPM_17 = ...
    (vehicleSpeeds_ms ./ (2*pi*wheelRadius_17)) * 60;

%% 17D. Motor rotational speed

motorRPM_17 = wheelRPM_17 * gearRatio_17;

%% 17E. Road-load force at each speed

% Total vehicle mass including rider and payload
totalMass_17 = vehicleMass + riderMass + payloadMass;

rollingForce_17 = totalMass_17 * g * Crr;

aeroForce_17 = ...
    0.5 * airDensity * Cd * frontalArea .* vehicleSpeeds_ms.^2;
%% 17F. Wheel torque required

% Total road-load force
totalRoadLoadForce_17 = ...
    rollingForce_17 + aeroForce_17;

% Torque required at the wheel
wheelTorque_17 = ...
    totalRoadLoadForce_17 * wheelRadius_17;
%% 17G. Motor torque required

motorTorque_17 = ...
    wheelTorque_17 ./ ...
    (gearRatio_17 * drivetrainEfficiency_17);

%% 17H. Motor mechanical power

motorPower_17 = ...
    motorTorque_17 .* ...
    (2*pi*motorRPM_17/60);

motorPower_17_kW = motorPower_17 / 1000;

%% 17I. Display operating points

fprintf('\n');
fprintf('------------------------------------------------------------\n');
fprintf('MOTOR OPERATING POINTS\n');
fprintf('------------------------------------------------------------\n');

fprintf('%10s %12s %12s %14s %14s\n', ...
    'Speed', 'Wheel RPM', 'Motor RPM', ...
    'Motor Torque', 'Motor Power');

fprintf('%10s %12s %12s %14s %14s\n', ...
    '(km/h)', '(RPM)', '(RPM)', '(Nm)', '(kW)');

fprintf('------------------------------------------------------------\n');

for i = 1:length(vehicleSpeeds_kmh)

    fprintf('%10.0f %12.1f %12.1f %14.2f %14.2f\n', ...
        vehicleSpeeds_kmh(i), ...
        wheelRPM_17(i), ...
        motorRPM_17(i), ...
        motorTorque_17(i), ...
        motorPower_17_kW(i));

end

%% 17J. Maximum-speed operating point

maxSpeedMotorRPM_17 = motorRPM_17(end);
maxSpeedMotorTorque_17 = motorTorque_17(end);
maxSpeedMotorPower_17 = motorPower_17(end);

%% 17K. Maximum RPM check

% This is a preliminary engineering limit.
% Actual motor maximum RPM must come from the selected
% motor datasheet.

assumedMotorMaxRPM_17 = 6000;

rpmMargin_17 = ...
    assumedMotorMaxRPM_17 - maxSpeedMotorRPM_17;

rpmPASS_17 = rpmMargin_17 >= 0;

%% 17L. Motor power requirement

maximumRoadLoadMotorPower_17 = ...
    max(motorPower_17);

recommendedMotorPower_17 = ...
    recommendedMotorPower_W;

powerMargin_17 = ...
    recommendedMotorPower_17 - maximumRoadLoadMotorPower_17;

%% 17M. Print maximum-speed results

fprintf('\n');
fprintf('------------------------------------------------------------\n');
fprintf('MAXIMUM SPEED CHECK\n');
fprintf('------------------------------------------------------------\n');

fprintf('Vehicle maximum speed      : %.1f km/h\n', ...
    maxSpeed);

fprintf('Motor speed at max speed   : %.1f RPM\n', ...
    maxSpeedMotorRPM_17);

fprintf('Motor torque at max speed  : %.2f Nm\n', ...
    maxSpeedMotorTorque_17);

fprintf('Motor power at max speed   : %.2f kW\n', ...
    maxSpeedMotorPower_17/1000);

fprintf('Assumed motor max RPM      : %.0f RPM\n', ...
    assumedMotorMaxRPM_17);

fprintf('RPM margin                 : %.1f RPM\n', ...
    rpmMargin_17);

if rpmPASS_17
    fprintf('Motor RPM capability       : PASS\n');
else
    fprintf('Motor RPM capability       : FAIL\n');
end

%% 17N. Plot torque-speed characteristic

figure('Name','STEP 17 - Motor Torque-Speed');

plot(motorRPM_17, motorTorque_17, ...
    'o-', 'LineWidth', 1.5);

grid on;

xlabel('Motor Speed (RPM)');
ylabel('Motor Torque (Nm)');
title('Motor Torque vs Motor Speed');

%% 17O. Plot motor power-speed characteristic

figure('Name','STEP 17 - Motor Power-Speed');

plot(motorRPM_17, motorPower_17_kW, ...
    'o-', 'LineWidth', 1.5);

grid on;

xlabel('Motor Speed (RPM)');
ylabel('Motor Power (kW)');
title('Motor Power vs Motor Speed');

%% 17P. Final assessment

fprintf('\n');
fprintf('============================================================\n');
fprintf('       STEP 17 FINAL MOTOR ASSESSMENT\n');
fprintf('============================================================\n');

fprintf('Maximum motor speed required : %.1f RPM\n', ...
    maxSpeedMotorRPM_17);

fprintf('Maximum road-load power      : %.2f kW\n', ...
    maximumRoadLoadMotorPower_17/1000);

fprintf('Recommended motor rating     : %.2f kW\n', ...
    recommendedMotorPower_17/1000);

fprintf('Power margin                 : %.2f kW\n', ...
    powerMargin_17/1000);

if rpmPASS_17
    fprintf('Motor speed requirement      : PASS\n');
else
    fprintf('Motor speed requirement      : CHECK\n');
end

if powerMargin_17 >= 0
    fprintf('Motor power requirement      : PASS\n');
else
    fprintf('Motor power requirement      : CHECK\n');
end

fprintf('============================================================\n');
%% =========================================================
% STEP 18 — MOTOR TORQUE-SPEED CAPABILITY
% =========================================================
% Candidate motor used for preliminary EV powertrain sizing.
%
% NOTE:
% These are engineering assumptions for simulation.
% They should later be replaced with an actual motor
% datasheet when the final motor is selected.
% =========================================================

fprintf('\n');
fprintf('============================================================\n');
fprintf('       STEP 18 MOTOR TORQUE-SPEED CAPABILITY\n');
fprintf('============================================================\n');

%% 18A. Candidate motor specifications

motorRatedPower_18_kW = 10.3;
motorPeakPower_18_kW = 15.0;

motorRatedPower_18_W = motorRatedPower_18_kW * 1000;
motorPeakPower_18_W = motorPeakPower_18_kW * 1000;

motorMaxRPM_18 = 6000;

motorPeakTorque_18 = 55;       % Nm
motorContinuousTorque_18 = 35; % Nm

fprintf('Candidate motor rated power : %.2f kW\n', ...
    motorRatedPower_18_kW);

fprintf('Candidate peak power       : %.2f kW\n', ...
    motorPeakPower_18_kW);

fprintf('Peak motor torque          : %.2f Nm\n', ...
    motorPeakTorque_18);

fprintf('Continuous motor torque    : %.2f Nm\n', ...
    motorContinuousTorque_18);

fprintf('Maximum motor speed        : %.0f RPM\n', ...
    motorMaxRPM_18);

%% 18B. Base speed calculation

% Constant-power transition:
%
% P = T*w
%
% Therefore:
% base speed = peak torque / peak power

motorBaseRPM_18 = ...
    (motorPeakPower_18_W / motorPeakTorque_18) ...
    * (60/(2*pi));

% Do not allow base speed to exceed maximum RPM

motorBaseRPM_18 = min(motorBaseRPM_18, motorMaxRPM_18);

fprintf('\n');
fprintf('Motor base speed           : %.1f RPM\n', ...
    motorBaseRPM_18);

%% 18C. Motor torque-speed curve

rpmCurve_18 = linspace(1,motorMaxRPM_18,500);

torqueCurve_18 = zeros(size(rpmCurve_18));

for i = 1:length(rpmCurve_18)

    if rpmCurve_18(i) <= motorBaseRPM_18

        % Constant peak torque region
        torqueCurve_18(i) = motorPeakTorque_18;

    else

        % Constant power region
        torqueCurve_18(i) = ...
            motorPeakPower_18_W / ...
            (2*pi*rpmCurve_18(i)/60);

    end

end

%% 18D. Motor power curve

powerCurve_18_W = ...
    torqueCurve_18 .* ...
    (2*pi*rpmCurve_18/60);

powerCurve_18_kW = powerCurve_18_W / 1000;

%% 18E. Required torque at STEP 17 operating points

requiredTorque_18 = motorTorque_17;

requiredPower_18_kW = motorPower_17_kW;

%% 18F. Available torque at each required motor RPM

availableTorque_18 = zeros(size(motorRPM_17));

for i = 1:length(motorRPM_17)

    rpmNow = motorRPM_17(i);

    if rpmNow <= motorBaseRPM_18

        availableTorque_18(i) = motorPeakTorque_18;

    else

        availableTorque_18(i) = ...
            motorPeakPower_18_W / ...
            (2*pi*rpmNow/60);

    end

end

%% 18G. Torque margin

torqueMargin_18 = ...
    availableTorque_18 - requiredTorque_18;

torqueMarginPercent_18 = ...
    (torqueMargin_18 ./ requiredTorque_18) * 100;

%% 18H. Power margin

powerMargin_18_kW = ...
    motorPeakPower_18_kW - requiredPower_18_kW;

%% 18I. Overall torque capability

torqueCapabilityPASS_18 = ...
    all(torqueMargin_18 >= 0);

powerCapabilityPASS_18 = ...
    all(powerMargin_18_kW >= 0);

%% 18J. Print operating-point comparison

fprintf('\n');
fprintf('------------------------------------------------------------\n');
fprintf('REQUIRED vs AVAILABLE MOTOR TORQUE\n');
fprintf('------------------------------------------------------------\n');

fprintf('%10s %14s %14s %14s\n', ...
    'Speed', ...
    'Required', ...
    'Available', ...
    'Margin');

fprintf('%10s %14s %14s %14s\n', ...
    '(km/h)', ...
    'Torque Nm', ...
    'Torque Nm', ...
    'Nm');

fprintf('------------------------------------------------------------\n');

for i = 1:length(vehicleSpeeds_kmh)

    fprintf('%10.0f %14.2f %14.2f %14.2f\n', ...
        vehicleSpeeds_kmh(i), ...
        requiredTorque_18(i), ...
        availableTorque_18(i), ...
        torqueMargin_18(i));

end

%% 18K. Plot torque-speed curve

figure('Name','STEP 18 - Motor Torque Speed');

plot(rpmCurve_18, torqueCurve_18, ...
    'LineWidth',1.5);

hold on;

plot(motorRPM_17, requiredTorque_18, ...
    'o', 'LineWidth',1.5);

grid on;

xlabel('Motor Speed (RPM)');
ylabel('Torque (Nm)');

title('Motor Torque-Speed Capability');

legend('Available Motor Torque', ...
       'Required Vehicle Torque', ...
       'Location','best');

%% 18L. Plot power capability

figure('Name','STEP 18 - Motor Power Capability');

plot(rpmCurve_18, powerCurve_18_kW, ...
    'LineWidth',1.5);

hold on;

plot(motorRPM_17, requiredPower_18_kW, ...
    'o', 'LineWidth',1.5);

grid on;

xlabel('Motor Speed (RPM)');
ylabel('Power (kW)');

title('Motor Power Capability');

legend('Available Motor Power', ...
       'Required Vehicle Power', ...
       'Location','best');

%% 18M. Final assessment

fprintf('\n');
fprintf('============================================================\n');
fprintf('       STEP 18 FINAL MOTOR ASSESSMENT\n');
fprintf('============================================================\n');

fprintf('Candidate motor rating     : %.2f kW\n', ...
    motorRatedPower_18_kW);

fprintf('Candidate peak power       : %.2f kW\n', ...
    motorPeakPower_18_kW);

fprintf('Peak torque                : %.2f Nm\n', ...
    motorPeakTorque_18);

fprintf('Base speed                 : %.1f RPM\n', ...
    motorBaseRPM_18);

fprintf('Maximum speed              : %.0f RPM\n', ...
    motorMaxRPM_18);

if torqueCapabilityPASS_18
    fprintf('Motor torque capability    : PASS\n');
else
    fprintf('Motor torque capability    : FAIL\n');
end

if powerCapabilityPASS_18
    fprintf('Motor power capability     : PASS\n');
else
    fprintf('Motor power capability     : FAIL\n');
end

fprintf('============================================================\n');
%% Display Results

fprintf('\n');
fprintf('============================================================\n');
fprintf('          CELL SAFETY MARGIN ANALYSIS\n');
fprintf('============================================================\n');

fprintf('Cell capacity                 : %.1f Ah\n', ...
    cellCapacity);

fprintf('Cell continuous discharge     : %.2f C\n', ...
    cellContinuousCRate);

fprintf('Maximum cell current          : %.2f A\n', ...
    maxCellCurrent);

fprintf('Required current/cell         : %.2f A\n', ...
    cellCurrentRequired);

fprintf('Safety margin                 : %.0f %%\n', ...
    (safetyMargin - 1) * 100);

fprintf('Required current + margin     : %.2f A\n', ...
    requiredCellCurrentWithMargin);

fprintf('--------------------------------------------\n');

if cellCapabilityOK
    fprintf('CELL CAPABILITY               : PASS\n');
else
    fprintf('CELL CAPABILITY               : FAIL\n');
end

fprintf('--------------------------------------------\n');

fprintf('Current configuration         : %dS%dP\n', ...
    seriesCells, parallelCells);

fprintf('Required parallel cells      : %d P\n', ...
    requiredParallelCells);

if parallelCells >= requiredParallelCells
    fprintf('BATTERY CONFIGURATION         : PASS\n');
else
    fprintf('BATTERY CONFIGURATION         : INCREASE P\n');
end

fprintf('============================================================\n');

%% Display Results

fprintf('\n');
fprintf('============================================================\n');
fprintf('          CELL DISCHARGE CAPABILITY ANALYSIS\n');
fprintf('============================================================\n');

fprintf('Battery configuration : %dS%dP\n', ...
    seriesCells, parallelCells);

fprintf('Battery capacity      : %.1f Ah\n', ...
    actualBatteryAh);

fprintf('Peak battery current  : %.2f A\n', ...
    peakBatteryCurrent);

fprintf('--------------------------------------------\n');

fprintf('Parallel cells        : %d\n', ...
    parallelCells);

fprintf('Current per cell      : %.2f A\n', ...
    cellCurrentRequired);

fprintf('Cell capacity         : %.1f Ah\n', ...
    cellCapacity);

fprintf('Required cell C-rate  : %.2f C\n', ...
    cellCRateRequired);

fprintf('============================================================\n');

%% Display Results

fprintf('\n');
fprintf('============================================================\n');
fprintf('          BATTERY CURRENT & C-RATE ANALYSIS\n');
fprintf('============================================================\n');

fprintf('%-30s %12s %12s\n', ...
    'Operating Condition', ...
    'Current (A)', ...
    'C-Rate');

fprintf('------------------------------------------------------------\n');

fprintf('%-30s %12.2f %12.2f C\n', ...
    'Flat @ 40 km/h', ...
    batteryCurrent_40, ...
    cRate_40);

fprintf('%-30s %12.2f %12.2f C\n', ...
    'Flat @ 60 km/h', ...
    batteryCurrent_60, ...
    cRate_60);

fprintf('%-30s %12.2f %12.2f C\n', ...
    'Flat @ 90 km/h', ...
    batteryCurrent_90, ...
    cRate_90);

fprintf('%-30s %12.2f %12.2f C\n', ...
    '0-40 km/h acceleration', ...
    batteryCurrent_accel, ...
    cRate_accel);

fprintf('%-30s %12.2f %12.2f C\n', ...
    '10 deg hill @ 30 km/h', ...
    batteryCurrent_hill, ...
    cRate_hill);

fprintf('%-30s %12.2f %12.2f C\n', ...
    '15 deg hill @ 20 km/h', ...
    batteryCurrent_maxHill, ...
    cRate_maxHill);

fprintf('============================================================\n');

%% Display Results

fprintf('\n');
fprintf('====================================================\n');
fprintf('          REGENERATIVE BRAKING RESULTS\n');
fprintf('====================================================\n');

fprintf('Regenerative efficiency : %.1f %%\n', ...
        regenEfficiency * 100);

fprintf('Energy consumed before regen : %.2f Wh\n', ...
        energyConsumed_Wh);

fprintf('Energy recovered by regen    : %.2f Wh\n', ...
        regenEnergy_Wh);

fprintf('Net battery energy           : %.2f Wh\n', ...
        netEnergy_Wh);

fprintf('Distance travelled            : %.3f km\n', ...
        distance_km);

fprintf('Net energy consumption       : %.2f Wh/km\n', ...
        netEnergyPerKm);

fprintf('====================================================\n');
%% Display

fprintf('\n');
fprintf('====================================================\n');
fprintf('             BATTERY CELL CONFIGURATION\n');
fprintf('====================================================\n');

fprintf('Target voltage       : %.1f V\n', ...
        targetBatteryVoltage);

fprintf('Series cells         : %d S\n', ...
        seriesCells);

fprintf('Parallel cells       : %d P\n', ...
        parallelCells);

fprintf('Total cells          : %d\n', ...
        totalCells);

fprintf('Actual voltage       : %.1f V\n', ...
        actualBatteryVoltage);

fprintf('Battery capacity     : %.1f Ah\n', ...
        actualBatteryAh);

fprintf('Battery energy       : %.2f kWh\n', ...
        actualBatteryEnergy_kWh);

fprintf('====================================================\n');

%% Display Results

fprintf('\n');
fprintf('====================================================\n');
fprintf('             BATTERY ENERGY REQUIREMENT\n');
fprintf('====================================================\n');

fprintf('Energy consumption : %.2f Wh/km\n', ...
        energyPerKm);

fprintf('Required range     : %.1f km\n', ...
        range_km);

fprintf('Usable energy      : %.2f kWh\n', ...
        requiredEnergy_kWh);

fprintf('Battery reserve    : %.1f %%\n', ...
        batteryReserve * 100);

fprintf('-----------------------------------------------\n');

fprintf('Required battery   : %.2f kWh\n', ...
        batteryEnergy_kWh);

fprintf('====================================================\n');
%% Display Results

fprintf('\n');
fprintf('============================================================\n');
fprintf('                 BATTERY POWER REQUIREMENT\n');
fprintf('============================================================\n');

fprintf('%-30s %15s\n', ...
        'Operating Condition', ...
        'Battery Power');

fprintf('------------------------------------------------------------\n');

fprintf('%-30s %12.2f kW\n', ...
        'Flat @ 40 km/h', ...
        batteryInput_40 / 1000);

fprintf('%-30s %12.2f kW\n', ...
        'Flat @ 60 km/h', ...
        batteryInput_60 / 1000);

fprintf('%-30s %12.2f kW\n', ...
        'Flat @ 90 km/h', ...
        batteryInput_90 / 1000);

fprintf('%-30s %12.2f kW\n', ...
        '0-40 km/h acceleration', ...
        batteryInput_accel / 1000);

fprintf('%-30s %12.2f kW\n', ...
        '10 deg hill @ 30 km/h', ...
        batteryInput_hill / 1000);

fprintf('%-30s %12.2f kW\n', ...
        '15 deg hill @ 20 km/h', ...
        batteryInput_maxHill / 1000);

fprintf('============================================================\n');

%% Display Comparison

fprintf('\n');
fprintf('============================================================\n');
fprintf('             MOTOR REQUIREMENT COMPARISON\n');
fprintf('============================================================\n');

fprintf('%-30s %12s %15s\n', ...
        'Operating Condition', ...
        'Motor Torque', ...
        'Motor Power');

fprintf('------------------------------------------------------------\n');

fprintf('%-30s %12.2f %15.3f\n', ...
        'Flat @ 40 km/h', ...
        flatMotorTorque(1), ...
        flatMotorPower(1));

fprintf('%-30s %12.2f %15.3f\n', ...
        'Flat @ 60 km/h', ...
        flatMotorTorque(2), ...
        flatMotorPower(2));

fprintf('%-30s %12.2f %15.3f\n', ...
        'Flat @ 90 km/h', ...
        flatMotorTorque(3), ...
        flatMotorPower(3));

fprintf('%-30s %12.2f %15.3f\n', ...
        '0-40 km/h acceleration', ...
        motorTorque_accel, ...
        motorPower_accel_kW);

fprintf('%-30s %12.2f %15.3f\n', ...
        '10 deg hill @ 30 km/h', ...
        motorTorque_hill, ...
        motorPower_hill_kW);

fprintf('%-30s %12.2f %15.3f\n', ...
        '15 deg hill @ 20 km/h', ...
        motorTorque_maxHill, ...
        motorPower_maxHill_kW);

fprintf('============================================================\n');
%% Display Results

fprintf('\n============================================\n');
fprintf('       15 DEGREE MAXIMUM HILL\n');
fprintf('============================================\n');

fprintf('Hill speed         : %.1f km/h\n', maxHillSpeed_kmh);
fprintf('Hill angle         : %.1f degrees\n', maxHillAngle);

fprintf('\nForces:\n');
fprintf('Rolling force      : %.2f N\n', rollingForce_maxHill);
fprintf('Air resistance     : %.2f N\n', aeroForce_maxHill);
fprintf('Grade force        : %.2f N\n', gradeForce_maxHill);

fprintf('--------------------------------------------\n');
fprintf('Total force        : %.2f N\n', totalForce_maxHill);

fprintf('\nTorque:\n');
fprintf('Wheel torque       : %.2f N-m\n', wheelTorque_maxHill);
fprintf('Motor torque       : %.2f N-m\n', motorTorque_maxHill);

fprintf('\nPower:\n');
fprintf('Wheel power        : %.2f kW\n', ...
        wheelPower_maxHill / 1000);

fprintf('Motor power        : %.2f kW\n', ...
        motorPower_maxHill_kW);

fprintf('============================================\n');

%% Display Results

fprintf('\n============================================\n');
fprintf('        10 DEGREE HILL CLIMBING\n');
fprintf('============================================\n');

fprintf('Hill speed         : %.1f km/h\n', hillSpeed_kmh);
fprintf('Hill angle         : %.1f degrees\n', hillAngle);

fprintf('\nForces:\n');
fprintf('Rolling force      : %.2f N\n', rollingForce_hill);
fprintf('Air resistance     : %.2f N\n', aeroForce_hill);
fprintf('Grade force        : %.2f N\n', gradeForce_hill);

fprintf('--------------------------------------------\n');
fprintf('Total force        : %.2f N\n', totalForce_hill);

fprintf('\nTorque:\n');
fprintf('Wheel torque       : %.2f N-m\n', wheelTorque_hill);
fprintf('Motor torque       : %.2f N-m\n', motorTorque_hill);

fprintf('\nPower:\n');
fprintf('Wheel power        : %.2f kW\n', wheelPower_hill / 1000);
fprintf('Motor power        : %.2f kW\n', motorPower_hill_kW);

fprintf('============================================\n');

%% Display Results

fprintf('\n============================================\n');
fprintf('       0-40 km/h ACCELERATION\n');
fprintf('============================================\n');

fprintf('Target speed       : %.1f km/h\n', accelSpeed_kmh);
fprintf('Acceleration       : %.2f m/s^2\n', acceleration);

fprintf('Acceleration force : %.2f N\n', accelForce);
fprintf('Rolling force      : %.2f N\n', rollingForce_accel);
fprintf('Air resistance     : %.2f N\n', aeroForce_accel);

fprintf('--------------------------------------------\n');
fprintf('Total force        : %.2f N\n', totalForce_accel);

fprintf('Wheel torque       : %.2f N-m\n', wheelTorque_accel);
fprintf('Motor torque       : %.2f N-m\n', motorTorque_accel);

fprintf('Wheel power        : %.2f kW\n', wheelPower_accel / 1000);
fprintf('Motor power        : %.2f kW\n', motorPower_accel_kW);

fprintf('============================================\n');

%% Display Results

fprintf('\n============================================\n');
fprintf('       FLAT ROAD SPEED COMPARISON\n');
fprintf('============================================\n');

fprintf('Speed     Force (N)     Motor Power (kW)\n');
fprintf('--------------------------------------------\n');

for i = 1:length(testSpeeds)
    fprintf('%3.0f       %8.2f          %6.3f\n', ...
           testSpeeds(i), ...
        totalForce_speed(i), ...
         motorPower_speed_kW(i));

end

fprintf('============================================\n');

%% Display Results

fprintf('\n=====================================\n');
fprintf('       FLAT ROAD - 40 km/h\n');
fprintf('=====================================\n');

fprintf('Speed              : %.2f km/h\n', 40);
fprintf('Rolling force      : %.2f N\n', rollingForce_40);
fprintf('Aerodynamic force  : %.2f N\n', aeroForce_40);
fprintf('Total force        : %.2f N\n', totalForce_40);
fprintf('Wheel power        : %.3f kW\n', wheelPower_40 / 1000);
fprintf('Motor power        : %.3f kW\n', motorPower_40_kW);

fprintf('=====================================\n');

%% Display Result

fprintf('\n=====================================\n');
fprintf('          MOTOR TORQUE\n');
fprintf('=====================================\n');

fprintf('Wheel torque         : %.2f N-m\n', wheelTorque);
fprintf('Gear ratio           : %.2f : 1\n', gearRatio);
fprintf('Drivetrain efficiency: %.2f\n', drivetrainEfficiency);
fprintf('Required motor torque: %.2f N-m\n', motorTorque);

fprintf('=====================================\n');

%% Display Result

fprintf('\n=====================================\n');
fprintf('          WHEEL TORQUE\n');
fprintf('=====================================\n');

fprintf('Total required force : %.2f N\n', totalForce);
fprintf('Wheel radius         : %.2f m\n', wheelRadius);
fprintf('Required wheel torque: %.2f N-m\n', wheelTorque);

fprintf('=====================================\n');

%% =====================================================================
%  ACTUAL MODEL DATA  -  values taken from actual_motor.slx
%  (added section: compares the script with the Simulink model and gives
%   the analytic version of every Display in the model)
%% =====================================================================

fprintf('\n============================================================\n');
fprintf('        ACTUAL MODEL DATA (actual_motor.slx)\n');
fprintf('============================================================\n');

% ---- Battery pack: mypack/moduleassembly/modulebattery (ModuleType1) ----
S_act        = 23;       % series cells in the Simulink pack
P_act        = 13;       % parallel cells in the Simulink pack
cellAh_act   = 4.493;    % Ah   (AH in ModuleType1.ssc)
cellVnom_act = 3.6;      % V    nominal, used only for the energy figure
cellR_act    = 0.0128;   % ohm  ASSUMPTION: mid-SOC value of the R0 table - confirm in ModuleType1.ssc
packOCV_act  = 94.0;     % V    ASSUMPTION: pack voltage at ~0 A - confirm with Display1 at zero current

Rpack_act    = cellR_act * S_act / P_act;
packAh_act   = P_act * cellAh_act;
packWh_act   = S_act * cellVnom_act * packAh_act;

fprintf('Pack configuration        : %dS%dP (%d cells)\n', S_act, P_act, S_act*P_act);
fprintf('Cell capacity (model)     : %.3f Ah   (old script value was 5.0 Ah)\n', cellAh_act);
fprintf('Pack capacity             : %.1f Ah\n', packAh_act);
fprintf('Pack energy (3.6 V nom.)  : %.2f kWh\n', packWh_act/1000);
fprintf('Pack resistance (assumed) : %.1f mOhm\n', 1000*Rpack_act);
if exist('energyPerKm','var') && exist('batteryReserve','var')
    usableRange_act = packWh_act*(1-batteryReserve)/energyPerKm;
    fprintf('Range with this pack      : %.0f km (target %.0f km)\n', usableRange_act, requiredRange);
    if usableRange_act < requiredRange
        fprintf('RANGE CHECK               : FAIL for the 150 km target\n');
    else
        fprintf('RANGE CHECK               : PASS\n');
    end
end

% ---- BLDC motor (block BLDC in actual_motor.slx) ----
Rs_act    = 0.03;        % ohm   stator resistance
Ld_act    = 0.00022;     % H     d-axis = q-axis inductance
Phi_act   = 0.03;        % Wb    peak flux linkage (trapezoidal)
Np_act    = 4;           % pole pairs
J_act     = 0.01;        % kg m^2 rotor inertia (Gain25 in the model)
thetaF_act = 30*pi/180;                       % rotor angle of constant back-emf
thetaW_act = pi/(2*Np_act) - thetaF_act/2;
h_act     = 2*Phi_act/(thetaF_act + thetaW_act); % Wb/rad, peak dPsi/dTheta
Kt_act    = 2*h_act;     % N m per ampere of conducting phase current (six-step)
KeLL_act  = 2*h_act;     % V per rad/s, flat-top line-to-line back-emf
Rpath_act = 2*(Rs_act + 0.01);  % two windings + two MOSFETs (0.01 ohm Ron: verify in the MOSFET block)

fprintf('\nMotor Rs / Ld / Phi / pole pairs : %.3f ohm / %.2f mH / %.3f Wb / %d\n', Rs_act, 1000*Ld_act, Phi_act, Np_act);
fprintf('Torque constant Kt               : %.4f N m/A\n', Kt_act);
fprintf('Line-to-line back-emf constant   : %.4f V/(rad/s)\n', KeLL_act);
fprintf('Max no-load speed at %.1f V      : %.0f rad/s = %.0f km/h\n', packOCV_act, ...
    packOCV_act/KeLL_act, packOCV_act/KeLL_act*(wheelRadius/gearRatio)*3.6);

% ---- Analytic version of every Display in the model (steady state) ----
fprintf('\n====================================================================================================\n');
fprintf(' ANALYTIC STEADY-STATE VALUES (ideal flat-top current, no switching/commutation losses)\n');
fprintf('====================================================================================================\n');
fprintf('%4s %5s | %8s %6s %7s %7s %8s %8s %8s | %7s %8s | %6s %7s %8s | %s\n', ...
    'km/h','grade','w rad/s','rpm','v m/s','aero N','Ftot N','Twheel','Tload', ...
    'Tmot Nm','Pmot W','Vbat','Ibat A','Pbat W','comment');

rollingAct = Crr * totalMass * g;
speeds_act = [40 60 90];
grades_act = [0 10 15 30];
simTime_act = 1.0;                      % s, StopTime of the model (for the energy column)
results_act = zeros(numel(speeds_act)*numel(grades_act), 14);
row_act = 0;
for ks = 1:numel(speeds_act)
    for kg = 1:numel(grades_act)
        row_act = row_act + 1;
        v_act   = speeds_act(ks)/3.6;                       % m/s
        w_act   = v_act/(wheelRadius/gearRatio);            % motor rad/s
        aero_act  = 0.5*airDensity*Cd*frontalArea*v_act^2;  % N
        grade_act = totalMass*g*sind(grades_act(kg));       % N
        F_act     = rollingAct + aero_act + grade_act;      % N
        Tw_act    = F_act*wheelRadius;                      % N m at the wheel
        Tl_act    = Tw_act/(gearRatio*drivetrainEfficiency);% N m at the motor shaft (= motor torque)
        Pm_act    = Tl_act*w_act;                           % W
        Iph_act   = Tl_act/Kt_act;                          % A conducting phase current
        Pb_act    = Pm_act + Rpath_act*Iph_act^2;           % W battery power (ideal)
        Ib_act    = (packOCV_act - sqrt(packOCV_act^2 - 4*Rpack_act*Pb_act))/(2*Rpack_act);
        Vb_act    = packOCV_act - Rpack_act*Ib_act;
        cm = '';
        if ~isreal(Ib_act) || Pb_act > packOCV_act^2/(4*Rpack_act)
            cm = 'battery cannot supply this power';
        elseif Tl_act > 55
            cm = 'torque > 55 Nm peak';
        elseif Pm_act > 15e3
            cm = 'power > 15 kW peak';
        elseif KeLL_act*w_act + Rpath_act*Iph_act > Vb_act
            cm = 'bus voltage too low for this speed';
        else
            cm = 'feasible (ideal)';
        end
        fprintf('%4d %5d | %8.1f %6.0f %7.2f %7.1f %8.0f %8.1f %8.2f | %7.2f %8.0f | %6.1f %7.1f %8.0f | %s\n', ...
            speeds_act(ks), grades_act(kg), w_act, w_act*30/pi, v_act, aero_act, F_act, Tw_act, Tl_act, ...
            Tl_act, Pm_act, Vb_act, real(Ib_act), real(Pb_act), cm);
        results_act(row_act,:) = [speeds_act(ks) grades_act(kg) w_act w_act*30/pi v_act aero_act F_act Tw_act Tl_act Tl_act Pm_act Vb_act real(Ib_act) real(Pb_act)];
    end
end
fprintf('Energy column of the model (totalenergy(wh)) = Pbat * StopTime / 3600; with StopTime = %.1f s multiply Pbat by %.6f\n', simTime_act, simTime_act/3600);
fprintf('Real values for the Display blocks: run run_display_cases.m on the Simulink model.\n');
