function create_lab_personnel_chart

where_is_matlab_utilities
addpath(genpath('../../MATLAB_Utilities'))
data_file_string = '../data/lab_personnel_timeline.xlsx';
output_file_string = '../output/lab_timeline.png';

% Code
d = readtable(data_file_string)

% Get date range
today = datetime('now')
begin_date = dateshift(min(d.Start), 'start', 'year')
end_date = dateshift(today, 'start', 'year', 'next')
month_span = calmonths(between(begin_date, end_date))

% Sort table
[~,si] = sort(d.Start);
d = d(si,:);

% Get unique names
for i = 1 : size(d,1)
    d.FullName{i} = sprintf('%s %s', d.GivenName{i}, d.FamilyName{i});
end
unique_names = unique(d.FullName, 'stable');
n_un = numel(unique_names)

% Get unique categories
unique_roles = unique(d.Role);

s_d = size(d,1)

% Create an image
im = ones(numel(unique_names), month_span, 3);

% Create colors
color_map = return_matplotlib_default_colors()

for i = 1 : numel(unique_names)

    vi_name = find(strcmp(d.FullName, unique_names{i}));

    for j = 1 : numel(vi_name)

        start_months = calmonths(between(begin_date, d.Start(vi_name(j)))) + 1;
    
        if (~isnat(d.Stop(vi_name(j))))
            stop_months = calmonths(between(begin_date, d.Stop(vi_name(j))));
        else
            stop_months = calmonths(between(begin_date, today)) + 1;
        end
    
        % Deduce row_pos
        row_pos = numel(unique_names) - i + 1;

        % Deduce color
        vi2 = find(strcmp(d.Role{vi_name(j)}, unique_roles));
        
        % Assign
        for k = start_months : stop_months
            im(row_pos, k, :) = color_map(vi2, :);
        end

        if (j==1)
            lhs(row_pos) = start_months - 2;
            y_tick_labels{row_pos} = unique_names{i};
        end
    end
end

% Make the figure
sp = layout_subplots( ...
        figure_width = 14, ...
        panels_high = 2, ...
        x_to_y_ratio = 1.75, ...
        relative_row_heights = [1 0.05], ...
        padding_left = 1, ...
        padding_right = 2.5, ...
        padding_bottom = [0 0.5], ...
        panel_label = false);

subplot(sp(1));
image(im);

x_ticks = 1 : 12 : size(im, 2) + 1;
% x_ticks(2:end) = x_ticks(2:end) - 6; % First month is July so it counts 1 year from July-July which makes the display not pretty

current_roster = sum(isnat(d.Stop))

y_ticks = 1 : size(im,1);

x_tick_labels = cellstr(datestr(begin_date + calmonths(x_ticks-1), ...
        'YYYY'))

improve_axes( ...
    'x_axis_offset', 0, ...
    'x_axis_off', 1, ...
    'x_tick_length', 0.015, ...
    'x_ticks', x_ticks, ...
    'x_tick_labels', x_tick_labels, ...
    'x_tick_label_positions', x_ticks, ...
    'x_tick_label_rotation', 45, ...
    'x_tick_label_vertical_offset', -0.02, ...
    'x_axis_label', '', ...
    'y_axis_off', 1, ...
    'y_axis_offset', 0, ...
    'y_tick_length', 0.01, ...
    'y_ticks', y_ticks, ...
    'y_tick_labels', y_tick_labels, ...
    'y_tick_label_positions', y_ticks, ...
    'y_tick_label_horizontal_offset', -0.02, ...
    'y_axis_label', '', ...
    'tick_font_size', 6)

% Add labels
for r = 1 : size(im, 1)
    lhs = find(im(r, :, 2) < 1, 1, 'first');
    if (isempty(lhs))
        lhs = 100
    end
    text(lhs-3, r, y_tick_labels{r}, ...
        'HorizontalAlignment', 'right', ...
        'FontSize', 6);
end

for i = 1 : numel(unique_roles)
    h(i) = scatter(NaN, NaN, 'o', 'filled', ...
        'MarkerFaceColor', color_map(i,:));
end

legend_uktcvr(h, unique_roles, ...
    legend_position = [1.02 1], ...
    FontSize = 10)

subplot(sp(2));
n = sum(im(:,:,1)<1, 1);
b = bar(n, 1);
b.FaceColor = 0.5*[1 1 1];

current_roster = current_roster + (5-mod(current_roster,5));
y_ticks = [0 current_roster];

improve_axes( ...
    'x_axis_offset', 0, ...
    'x_tick_length', 0.015, ...
    'x_ticks', x_ticks, ...
    'x_tick_labels', x_tick_labels, ...
    'x_tick_label_positions', x_ticks, ...
    'x_tick_label_rotation', 45, ...
    'x_tick_label_vertical_offset', -0.02, ...
    'y_ticks',y_ticks,...
    'x_axis_label', '', ...
    'y_axis_offset', 0, ...
    'y_label_offset', -0.05, ...
    'y_tick_length', 0.006, ...
    'y_tick_decimal_places', 0, ...
    'y_tick_label_horizontal_offset', -0.01, ...
    'y_axis_label', {'Lab','size'}, ...
    'tick_font_size', 12)

exportgraphics(gcf, output_file_string);
