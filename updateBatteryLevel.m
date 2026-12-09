function nextLevel = updateBatteryLevel(currentLevel, drone, secondsPerStep)
% Flight measurements from the latest flight tick:
%   drone.HorizontalSpeed         grid units/s
%   drone.HorizontalAcceleration  grid units/s^2
%   drone.Altitude                m above ground
%   drone.VerticalSpeed           m/s, positive during a climb
%   drone.VerticalAcceleration    m/s^2

% Drain rates, in percentage points per second.
idleRate  = 0.1;   % landed: rotors off, electronics still on
hoverRate = 0.8;   % in the air: power needed just to stay up
speedRate = 0.02;  % extra per grid unit/s of horizontal speed (max 28 -> +0.56)
climbRate = 0.3;   % extra per m/s of climb (max 3 -> +0.9)

if drone.Altitude <= 0
    drainRate = idleRate;
else
    climbSpeed = max(0, drone.VerticalSpeed);  % descending costs no extra
    drainRate = hoverRate ...
        + speedRate * drone.HorizontalSpeed ...
        + climbRate * climbSpeed;
end

% Later: add more factors here, such as wind or temperature.

drainRate = max(0, drainRate);  % flying never charges the battery
nextLevel = min(100, max(0, currentLevel - drainRate * secondsPerStep));
end
