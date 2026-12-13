function [costs] = sim_economics(mg, oper_stats)
% SIM_ECONOMICS  Simulate economic performance  given operational statistics
% inputs: mg, oper_stats (from aggregate_oper)
% output: costs structure with fields:
% - lcoe ($/kWh)
% - npc: Net Present Cost (present $)
% - crf: Capital Recovery Factor, to annualize NPCs (year^-1)
% - sys: cost factors for the entire system
% - gen, bat, pv: cost factors for each component

%% Discount and Capital Recovery factors

mg_lifetime = mg.project.lifetime; % (y)
discount_rate = mg.project.discount_rate; % in [0,1]

% Discount factor for each year of the project:
discount_factors = zeros(mg_lifetime,1);
for i = 1:mg_lifetime
    discount_factors(i) = 1/(1 + discount_rate)^i;
end

% Sum of discount is like an effective project lifetime:
sum_discounts = sum(discount_factors); % (y)
% Capital Recovery Factor
CRF = 1/sum_discounts; % (y^-1)


%% Costs of the Dispatchable generator (e.g. Diesel)

rating = mg.gen.power_rated;
% effective lifetime of the generator:
lifetime = mg.gen.lifetime_hours / oper_stats.gen.hours; % h / (h/y) → y
% nominal costs:
investment = mg.gen.investment_price * rating;
replacement = investment * mg.gen.replacement_price_ratio;
salvage = investment * mg.gen.salvage_price_ratio;
om_annual = mg.gen.om_price_hours * oper_stats.gen.hours * rating;
fuel_annual = mg.gen.fuel_price * oper_stats.gen.fuel;
% conversion to net present cost factors
gen_costs = component_costs(mg.project, lifetime,...
                            investment, replacement, salvage,...
                            om_annual, fuel_annual);

%% Costs of the Battery

rating = mg.bat.energy_rated;
% effective lifetime of the battery (calendar and cycling):
lifetime = min([mg.bat.lifetime_calendar, ...
                mg.bat.lifetime_cycles/oper_stats.bat.cycles]);
% nominal costs:
investment = mg.bat.investment_price * rating;
replacement = investment * mg.bat.replacement_price_ratio;
salvage = investment * mg.bat.salvage_price_ratio;
om_annual = mg.bat.om_price * rating;
fuel_annual = 0;
% conversion to net present cost factors
bat_costs = component_costs(mg.project, lifetime,...
                            investment, replacement, salvage,...
                            om_annual, fuel_annual);

%% Costs of the Solar PV plant

rating = mg.pv.power_rated;
% lifetime of PV plant
lifetime = mg.pv.lifetime;
% nominal costs:
investment = mg.pv.investment_price * rating;
replacement = investment * mg.pv.replacement_price_ratio;
salvage = investment * mg.pv.salvage_price_ratio;
om_annual = mg.pv.om_price * rating;
fuel_annual = 0;
% conversion to net present cost factors
pv_costs = component_costs(mg.project, lifetime,...
                           investment, replacement, salvage,...
                           om_annual, fuel_annual);

%% Costs for the entire system = sum of all components
sys_costs = cell2struct(num2cell([struct2cell(gen_costs){:}] + ...
                                 [struct2cell(bat_costs){:}] + ...
                                 [struct2cell(pv_costs){:}] )', ...
                        fieldnames(gen_costs));

% Net Present Cost of the system:
NPC = sys_costs.total;

% Cost of energy (LCOE)
annualized_cost = NPC * CRF;
LCOE = annualized_cost / oper_stats.load.Eserv;

%% Microgrid hierarchical costs output structure:

% Top-level figures: NPC and LCOE (+ CRF for easy conversion to annualized costs)
costs.lcoe = LCOE;
costs.npc = NPC;
costs.crf = CRF;

% Cost factors details for total system + for each component:
costs.sys = sys_costs;
costs.gen = gen_costs;
costs.bat = bat_costs;
costs.pv = pv_costs;

end % function
