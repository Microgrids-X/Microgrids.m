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

% Discount factor for each year of the project:
discount_factors = zeros(mg_lifetime,1);
for i = 1:mg_lifetime
    discount_factors(i) = 1/(1 + discount_rate)^i;
end
% Sum of discount is like an effective project lifetime:
sum_discounts = sum(discount_factors); % (y)

% Initial investment:
cost_factors.investment = investment;

% Operation & maintenance cost and fuel cost
cost_factors.om = om_annual * sum_discounts;
cost_factors.fuel = fuel_annual * sum_discounts;

%% Replacement and salvage:

replacements_number = ceil(mg_lifetime/lifetime) - 1;
% discount factors for the replacement years:
replacement_factors = zeros(replacements_number,1);
for i = 1:replacements_number
    % year of replacement (can be non integer)
    y = i*lifetime;
    replacement_factors(i) = 1/(1 + discount_rate)^y;
end

if replacements_number == 0
    cost_factors.replacement = 0;
else
    cost_factors.replacement = replacement * sum(replacement_factors);
end

% Effective salvage value (considering the remaining lifetime of the component
% at the end of the project)
if lifetime < Inf
  % component remaining life at the project end
  remaining_life = lifetime*(1+replacements_number) - mg_lifetime;
  % effective nominal salvage value based on remaining life:
  salvage_effective = salvage * remaining_life / lifetime;
else % infinite lifetime (e.g. for generator of size 0)
  remaining_life = Inf;
  salvage_effective = salvage;
end

% salvage cost with discount:
cost_factors.salvage = -salvage_effective*discount_factors(mg_lifetime);

% Total cost, i.e. net present cost:
cost_factors.total = sum([struct2cell(cost_factors){:}]); % sum all fields

end
