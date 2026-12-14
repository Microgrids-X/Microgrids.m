% Application script: evaluate the performance of microgrid project
% (using `sim_mg`)
% Pierre Haessig, 2026

% add the microgrid simulator to path:
mg_path = [ '..' filesep 'engine'];
addpath(mg_path)


% Sizing under test:
x = [1000 1000 1000]; % "Base" case

% Base Microgrid description:
mg = define_mg; % Ouessant 2016 data
% Simplifications:
%mg.project.discount_rate = 0.0; % no discount

% Set sizing in mg description:
mg.gen.power_rated = x(1);
mg.bat.energy_rated = x(2);
mg.pv.power_rated  = x(3);

%% Run Microgrid simulation:

[costs, oper_stats, oper_traj] = sim_mg(mg);

%% Display simulation results

fprintf("LCOE: %.3f $/MWh\n", costs.lcoe*1000)
fprintf("Shed rate: %.4f%%\n", oper_stats.load.shedRate*100)
fprintf("Renew. rate: %.2f%%\n", oper_stats.renewRate*100)
fprintf("Fuel: %.3f kl/y\n", oper_stats.gen.fuel/1e3)

% Display detailed cost table:
disp("Cost table (M$):")
if exist("table", "file")
    cost_table = cost_struct2table(costs, "table")/1e6;
else
    cost_table = cost_struct2table(costs, "array")/1e6;
end
disp(cost_table)

save_cost_mat = false;

if save_cost_mat
  fname = "results.xlsx";
  fprintf("Saving cost table and sizing to %s\n", fname);
  writetable(cost_table, fname, Sheet="costs", WriteRowNames=true)
  x_cell = [{'Generator', 'Battery', 'Solar PV'};
            num2cell(x)];
  writecell(x_cell, fname, Sheet="sizing")
  % TODO: also save the CRF and all oper_stats in other sheets
end

%% Show trajectories:

% which period to zoom on:
t0 = 100; % days
t1 = t0 + 5;
%t0 = 0;
%t1 = t0+365;

%plot_traj(mg, oper_traj, t0, t1)
