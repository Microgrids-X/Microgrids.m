function [tab, rows, cols] = cost_struct2table(mg_costs, varargin)
%COST_TABLE Create a table from the hierarchical microgrid cost structure
% Inputs:
% mg_costs
% mode = 'array' or 'table' (optional). 'array' by default

ncomp = 3; % number of components (ISSUE: HARD CODED)
rows = {'Generator', 'Battery', 'Solar PV', 'System'};
cols = {'Initial', 'Replacement', 'OM', 'Fuel', 'Salvage', 'Total'};

if nargin >= 2
    mode = varargin{1};
else
    mode = "array";
end

% Create cost array: one row per component, with system's total as last row
tab = zeros(ncomp + 1,6);
tab(1,:) = [struct2cell(mg_costs.gen){:}];
tab(2,:) = [struct2cell(mg_costs.bat){:}];
tab(3,:) = [struct2cell(mg_costs.pv){:}];
tab(ncomp+1,:) = [struct2cell(mg_costs.sys){:}];

% move total cost column as last column:
tab = tab(:, [2,3,4,5,6,1]);

if mode == "array"
    % fine, do nothing
elseif mode == "table"

    tab = table(tab(:,1), tab(:,2), tab(:,3), tab(:,4), tab(:,5), tab(:,6), ...
                VariableNames=cols, RowNames=rows);
else
    error('Unknown mode %s', mode)
end % mode cases

end
