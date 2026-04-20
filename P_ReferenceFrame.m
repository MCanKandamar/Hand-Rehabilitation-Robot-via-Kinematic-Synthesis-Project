% Load Data
coordinates = readtable("Coordinates_GRF.xlsx");
%coordinates = frameData;
meas_CD = 37; %length of CD in mm

% C(x1,y1), D(x2,y2), P(x3,x3)
scale_factor = meas_CD / find_CD(coordinates);
coord_in_mm = scale_table(coordinates, scale_factor);
table_size = height(coordinates);
Coordinates_LRF = table(zeros(table_size, 1), zeros(table_size, 1), 'VariableNames', {'X', 'Y'}); % Preallocating

for i = 1:height(coord_in_mm)

    x1 = coord_in_mm.X1(i);
    y1 = coord_in_mm.Y1(i);

    x2 = coord_in_mm.X2(i);
    y2 = coord_in_mm.Y2(i);

    x3 = coord_in_mm.X3(i);
    y3 = coord_in_mm.Y3(i);
    
    K2 = x2 - x1;
    K1 = sqrt((x2-x1)^2 + (y2-y1)^2); % Find length of the CD

    if abs(K2/K1) <= 1
        theta = acos(K2/K1); % in terms of radian
    else
        theta = NaN;
        disp("invalid data for theta.");
    end
    theta = 2 * pi - theta;

    % Transformation Matrix
    R = [cos(theta), -sin(theta), 0;
         sin(theta), cos(theta)   0;
         0,          0,           1];

    % rho_P - rho_C
    B = [(x3-x1);
         (y3-y1);
              0];

    %inv_R = inv(R);

    A = R \ B;

    Coordinates_LRF.X(i) = A(1);
    Coordinates_LRF.Y(i) = A(2);
cd()
end
x = Coordinates_LRF.X;
y = Coordinates_LRF.Y;

[x_sorted, idx] = sort(x);  % sort by x
y_sorted = y(idx);  % sorting y values according to x

[poly_fit, S] = polyfit(x_sorted, y_sorted, 3);

y_fit = polyval(poly_fit, x_sorted);
residuals = y_sorted - y_fit; %Residual error



% Error calculation: R-Squared, RMSE
SS_res = sum(residuals.^2); % Residuals sum of squares
SS_tot = sum((y_sorted - mean(y_sorted)).^2); % Total sum of squares
R_squared = S.rsquared; % R-squared
RMSE = sqrt(SS_res / length(y_sorted)); % RMSE

disp(['R-squared: ', num2str(R_squared)]);
disp(['RMSE: ', num2str(RMSE)])

%Plots
c = linspace(1,50,table_size);
figure;
scatter(x, residuals, 10, c, 'filled');
xlabel('x');
ylabel('Residuals');
title('Residual Plot');
grid on;

figure;
scatter(x, y, 10, c, 'filled');
hold on;
plot(x_sorted, y_fit, 'r-', LineWidth=2);
grid on;
title('Point P in Local Referance Freame');
xlabel('X(mm)');
ylabel('Y(mm)');
legend('Data Points', 'Fitted Curve');

figure;
scatter(x, y, 10, c, 'filled');
title('Point P in Local Referance Freame');
grid on;
xlabel('X(mm)');
ylabel('Y(mm)');
legend('Data Points');

figure;
scatter(coord_in_mm.X3, coord_in_mm.Y3, 10,c, 'filled');
grid on;
title('Point P in Global Referance Freame');
xlabel('X(mm)');
ylabel('Y(mm)');
legend('Data Points');


%Scale the hole table with scale_factor
function result = scale_table(table, scale_factor)
    for varName = table.Properties.VariableNames(2:end)
        if isnumeric(table.(varName{1}))
            table.(varName{1}) = table.(varName{1}) * scale_factor;
        end
    end
    result = table;
end


%Finds the average length of CD
function result = find_CD(data)

    diff_x = data.X2 - data.X1;
    avg_diff_x = mean(diff_x);

    diff_y = data.Y2 - data.Y1;
    avg_diff_y = mean(diff_y);
    
    result = sqrt(avg_diff_x^2 + avg_diff_y^2);

end


writetable(Coordinates_LRF, 'Coordinates_LRF.xlsx');

clear x1 x2 x3 y1 y2 y3 theta i new_row K1 K2 A B R x y y_fit y_sorted idx c;
clearvars -except poly_fit frameData coordinates;

