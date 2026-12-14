function [cost_factors] = component_costs(mg_project, lifetime, ...
    investment, replacement, salvage, om_annual, fuel_annual)
% LIFETIME_COSTS  Compute cost factors of a component over the microgrid lifetime
%
% These cost factor are net present $ for each factor presented below.
% Parameters:
% - mg_project: microgrid project description (e.g. with discount rate and lifetime)
% - lifetime: effective lifetime *of the component*
% - investment: initial investment
% - replacement: nominal cost for each replacement
% - salvage: nominal salvage value if component is sold at zero aging
% - om_annual: nominal O&M cost per year
% - fuel_annual: nominal total cost of fuel per year
%
% Output: cost_factors structure with 6 fields:
% total:       total cost (initial + replacement + O&M + fuel + salvage), i.e. NPC for component
% investment:  initial investment cost
% replacement: replacement(s) cost
% om:          operation & maintenance (O&M) cost
% fuel:        fuel cost
% salvage:     salvage cost (negative)

% Init null cost_factors structure (to fix field order):
cost_factors = struct('total', 0, 'investment', 0, 'replacement', 0, 'om', 0, 'fuel', 0, 'salvage', 0);

% Microgrid project parameters:
mg_lifetime = mg_project.lifetime; % (y)
discount_rate = mg_project.discount_rate; % in [0,1]

% Sum of discount is like an effective project lifetime:
sum_discounts = 5; % =1/CRF (y) TO BE CHANGED

% Initial investment:
cost_factors.investment = investment;

% Operation & maintenance cost and fuel cost
cost_factors.om = om_annual * sum_discounts;
cost_factors.fuel = fuel_annual * sum_discounts;

%% Replacement and salvage:


cost_factors.replacement = replacement * 2; % TO BE CHANGED

% salvage cost with discount:
cost_factors.salvage = 0; % TO BE CHANGED

% Total cost, i.e. net present cost:
cost_factors.total = sum(struct2array(cost_factors)); % sum all fields

end