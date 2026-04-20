% x değerleri için bir aralık belirleyelim.
x_min = 132;
x_max = 245;

% Polinom katsayıları
%poly_fit = [8.770991139147710e-05, -0.039726401458790, 5.724895709684010, -2.652839033742234e+02];

alpha = [160, 200, 250, 310];    % Normal açıları (derece cinsinden)
x = [1.396778211957828e+02,1.680204708391364e+02,1.939251437360202e+02,2.280068740927785e+02];        % Seçilen x değerleri

% poly_fit ve x değerlerini kullanarak y değerlerini hesaplayalım
y = polyval(poly_fit, x);

% Belirtilen x değerlerinin sayısını alalım
num_points = length(x);

% Sonuçları görüntülemek için başlık
fprintf('Çalışma Alanındaki Noktalar ve Normal Açıları:\n');
fprintf('-----------------------------------------------------------------------------------\n');
for i = 1:num_points
    % alpha'nın radyan olduğu varsayıldı ancak burada derece olarak kullanıyoruz.
    % Çıktıda derecenin gösterilmesi istendiği için alpha(i) doğrudan kullanılıyor.
    fprintf('Nokta %d: (x = %.4f, y = %.4f) | Normal Açısı = %.2f Derece\n', ...
            i, x(i), y(i), alpha(i));
end

% Fonksiyonu, seçilen noktaları ve normalleri çizerek görselleştirelim
figure;
hold on;

% Fonksiyonun kendisini çizelim
plot_x = linspace(x_min, x_max, 100); % Daha pürüzsüz bir çizim için daha fazla nokta
plot_y = polyval(poly_fit, plot_x);
plot(plot_x, plot_y, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Polynomial: y = f(x)');

% Seçilen noktaları işaretleyelim
scatter(x, y, 80, 'r', 'filled', 'DisplayName', 'Precision points');

% Çizilecek normal çizgilerin toplam uzunluğu
line_total_length = 16; % Çizgi uzunluğunu 16 birim olarak belirledik

% Her noktada normalleri çizelim (alpha değerlerini kullanarak)
% 'alpha' değişkeninin çalışma alanından alındığı ve gerekli ayarlamaların yapıldığı varsayılır.
for i = 1:num_points
    x_val = x(i);
    y_val = y(i);
    alpha_rad = deg2rad(alpha(i)); % Ayarlanmış alpha değerini radyan olarak kullanıyoruz
    
    % Normal çizgisinin bitiş noktasını hesaplayalım (noktadan başlayıp tek yönde)
    normal_end_x = x_val + line_total_length * cos(alpha_rad);
    normal_end_y = y_val + line_total_length * sin(alpha_rad);
    
    % Normal çizgisini çizelim
    if i == 1 % Sadece ilk çizgi için DisplayName'i ayarla
        plot([x_val, normal_end_x], [y_val, normal_end_y], 'k-.', 'LineWidth', 1, 'DisplayName', 'Hand Angle');
    else % Diğer çizgiler için HandleVisibility'yi kapat
        plot([x_val, normal_end_x], [y_val, normal_end_y], 'k-.', 'LineWidth', 1, 'HandleVisibility', 'off');
    end
end

xlabel('x');
ylabel('y');
title('Precision points');
legend('show');
grid on;
axis equal;
hold off;

% x, y, ve alpha değişkenlerini transpoze et
x = x';
y = y';
alpha = alpha';
alpha = deg2rad(alpha);
% poly_fit dışındaki tüm değişkenleri çalışma alanından temizle
clearvars -except x y alpha poly_fit;

run Calculate_Param.m;
