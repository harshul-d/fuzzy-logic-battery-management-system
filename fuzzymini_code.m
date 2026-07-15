% Definition of parameters and their ranges

% Voltage (V)
voltage.parameter = 'Voltage';
voltage.range = [2.5, 4.2]; % in volts
voltage.fuzzySets = {'Low', 'Medium', 'High'};

% Temperature (T)
temperature.parameter = 'Temperature';
temperature.range = [-20, 60]; % in degrees Celsius
temperature.fuzzySets = {'Low', 'Normal', 'High'};

% State of Charge (SOC)
soc.parameter = 'State of Charge';
soc.range = [0, 100]; % in percentage
soc.fuzzySets = {'Low', 'Medium', 'High'};

% State of Health (SOH)
soh.parameter = 'State of Health';
soh.range = [0, 100]; % in percentage
soh.fuzzySets = {'Poor', 'Moderate', 'Good'};

% Display the parameters and ranges
disp(voltage);
disp(temperature);
disp(soc);
disp(soh);

% Definition of membership functions
% Membership functions for Voltage
voltage.Low = @(x) max(min((3.2-x)/(3.2-2.5), 1), 0);
voltage.Medium = @(x) max(min(min((x-2.5)/(3.0-2.5), (4.0-x)/(4.0-3.0)), 1), 0);
voltage.High = @(x) max(min((x-3.8)/(4.2-3.8), 1), 0);

% Membership functions for Temperature
temperature.Low = @(x) max(min((10-x)/(10+20), 1), 0);
temperature.Normal = @(x) max(min(min((x+20)/(0+20), (40-x)/(40-0)), 1), 0);
temperature.High = @(x) max(min((x-30)/(60-30), 1), 0);

% Membership functions for State of Charge (SOC)
soc.Low = @(x) max(min((40-x)/(40-0), 1), 0);
soc.Medium = @(x) max(min(min((x-0)/(50-0), (80-x)/(80-50)), 1), 0);
soc.High = @(x) max(min((x-60)/(100-60), 1), 0);

% Membership functions for State of Health (SOH)
soh.Poor = @(x) max(min((60-x)/(60-0), 1), 0);
soh.Moderate = @(x) max(min(min((x-0)/(60-0), (80-x)/(80-60)), 1), 0);
soh.Good = @(x) max(min((x-70)/(100-70), 1), 0);



% Range for each parameter to plot the membership functions
voltage_x = linspace(voltage.range(1), voltage.range(2), 100);
temperature_x = linspace(temperature.range(1), temperature.range(2), 100);
soc_x = linspace(soc.range(1), soc.range(2), 100);
soh_x = linspace(soh.range(1), soh.range(2), 100);


% Rule base for the fuzzy logic controller
ruleBase = [
    % Voltage Low (LV) 
    struct('Voltage', 'Low', 'Temperature', 'Low', 'SOC', 'Low', 'SOH', 'Poor');
    struct('Voltage', 'Low', 'Temperature', 'Normal', 'SOC', 'Low', 'SOH', 'Moderate');
    struct('Voltage', 'Low', 'Temperature', 'High', 'SOC', 'Low', 'SOH', 'Poor');

    % Voltage Normal (NV)
    struct('Voltage', 'Medium', 'Temperature', 'Low', 'SOC', 'Medium', 'SOH', 'Moderate');
    struct('Voltage', 'Medium', 'Temperature', 'Normal', 'SOC', 'Medium', 'SOH', 'Good');
    struct('Voltage', 'Medium', 'Temperature', 'High', 'SOC', 'High', 'SOH', 'Moderate');

    % Voltage High (HV)
    struct('Voltage', 'High', 'Temperature', 'Low', 'SOC', 'High', 'SOH', 'Moderate');
    struct('Voltage', 'High', 'Temperature', 'Normal', 'SOC', 'High', 'SOH', 'Good');
    struct('Voltage', 'High', 'Temperature', 'High', 'SOC', 'High', 'SOH', 'Poor')
];


% INPUTS
inputVoltage = 3;  % Voltage in volts
inputTemperature = 30;  % Temperature in degrees Celsius

% Fuzzification of the inputs
fuzzifiedVoltage = struct();
fuzzifiedVoltage.Low = voltage.Low(inputVoltage);
fuzzifiedVoltage.Medium = voltage.Medium(inputVoltage);
fuzzifiedVoltage.High = voltage.High(inputVoltage);

fuzzifiedTemperature = struct();
fuzzifiedTemperature.Low = temperature.Low(inputTemperature);
fuzzifiedTemperature.Normal = temperature.Normal(inputTemperature);
fuzzifiedTemperature.High = temperature.High(inputTemperature);



% Initializing aggregated outputs
aggregatedSOCOutput = zeros(size(soc_x));
aggregatedSOHOutput = zeros(size(soh_x));

% Iterating through the rule base
for i = 1:length(ruleBase)
    % Extracting the relevant membership degrees
    voltageMembership = fuzzifiedVoltage.(ruleBase(i).Voltage);
    temperatureMembership = fuzzifiedTemperature.(ruleBase(i).Temperature);

    % Applying the AND operator (min)
    ruleStrength = min(voltageMembership, temperatureMembership);

    % Scaling the output membership functions by the rule strength
    socOutput = ruleStrength * soc.(ruleBase(i).SOC)(soc_x);
    sohOutput = ruleStrength * soh.(ruleBase(i).SOH)(soh_x);

    % Aggregating the outputs
    aggregatedSOCOutput = max(aggregatedSOCOutput, socOutput);
    aggregatedSOHOutput = max(aggregatedSOHOutput, sohOutput);
end


% Defuzzification using the centroid method - center of gravity
crispSOC = defuzzifyCentroid(aggregatedSOCOutput, soc_x);
crispSOH = defuzzifyCentroid(aggregatedSOHOutput, soh_x);

% Final crisp outputs
disp(['Crisp SOC: ', num2str(crispSOC)]);
disp(['Crisp SOH: ', num2str(crispSOH)]);


function crispValue = defuzzifyCentroid(aggregatedOutput, xRange)
    % Calculating the centroid of the aggregated fuzzy set
    numerator = sum(aggregatedOutput .* xRange);
    denominator = sum(aggregatedOutput);
    
    % Avoid division by zero
    if denominator == 0
        crispValue = 0;
    else
        crispValue = numerator / denominator;
    end
end

