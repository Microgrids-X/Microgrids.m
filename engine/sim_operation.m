function [oper_traj] = sim_operation(mg)
% SIM_OPERATION  Simulate the Microgrid operation (e.g. energy dispatch) over 1 year
%
% Implement: LF dispatch, with Pgen_min assumed 0, without operating reserve,
% with constant efficiency battery model, with SOC_min

%% 1. Import mg parameters as local variables

load = mg.load; % desired load

nsteps = length(load); % likely 8760
dt = mg.project.timestep; % operation timestep (h)


%% 2. Initialization of time series vectors:
genPprod = zeros(1,nsteps); % Generator production (kW)
% some more ...
Pshed = zeros(1,nsteps); % Load shedding: power not served to the load
Pspill = zeros(1,nsteps); % Spillage of non-dispatchable (e.g. renewables) power when battery is full


%% 3. Simulate operation with LF energy dispatch:
for i = 1:nsteps % for each operation instant
    
end % for each operation instant

%% Save operation time series outputs:
oper_traj.gen.Pprod = genPprod;
%oper_traj.bat.xxx = xxx;
oper_traj.Pspill = Pspill;
oper_traj.load.Pshed = Pshed;

end % function