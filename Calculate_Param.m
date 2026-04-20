% ========= 1. GİRİŞ: SADECE ŞUNLARI GİR ============
% Workspace'te tanımlı olması gerekenler:
% x     : 4x1 vektör
% y     : 4x1 vektör
% alpha : 4x1 vektör (radyan cinsinden)


% ========= 2. f ve F değerlerini hesapla (Her bir ölçüm için) ============
f0 = ones(4,1);                          % f0 = 1 (Her bir satır için 1)
f1 = cos(alpha);                         % f1 = cos(alpha)
f2 = sin(alpha);                         % f2 = sin(alpha)
f3 = (x.^2 + y.^2) / 2;                  % f3 = (x^2 + y^2)/2 (Element-wise kare ve toplama)
f4 = -x;                                 % f4 = -x
f5 = -y;                                 % f5 = -y
F  = x .* cos(alpha) + y .* sin(alpha);  % F = x * cos(alpha) + y * sin(alpha) (Element-wise çarpım)

% ========= 3. Matrisleri oluştur ve Katsayıları Çöz ============
A = [f0, f1, f2, f3];       % 4x4 matris (satır bazında f değerleri)
C = F;                      % 4x1 vektör (F değerleri)
E_vec = -f4;                % 4x1 vektör (-f4 değerleri)
G_vec = -f5;                % 4x1 vektör (-f5 değerleri)

% Katsayı vektörlerini çöz
L_params = A \ C;          % [l0; l1; l2; l3]
M_params = A \ E_vec;      % [m0; m1; m2; m3]
N_params = A \ G_vec;      % [n0; n1; n2; n3]

% ========= 4. Lambda1 & Lambda2 Çözümü ============
% Denklemleriniz:
% lambda1 = (l1 + m1*lambda1 + n1*lambda2)*(l3 + m3*lambda1 + n3*lambda2);
% lambda2 = (l2 + m2*lambda1 + n2*lambda2)*(l3 + m3*lambda1 + n3*lambda2);

syms lambda1_sym lambda2_sym real % Sembolik değişkenler
eq1 = lambda1_sym == (L_params(2) + M_params(2)*lambda1_sym + N_params(2)*lambda2_sym) * ...
                      (L_params(4) + M_params(4)*lambda1_sym + N_params(4)*lambda2_sym);
eq2 = lambda2_sym == (L_params(3) + M_params(3)*lambda1_sym + N_params(3)*lambda2_sym) * ...
                      (L_params(4) + M_params(4)*lambda1_sym + N_params(4)*lambda2_sym);

S = solve([eq1, eq2], [lambda1_sym, lambda2_sym], 'Real', true);

% ========= 5. Her Gerçek Çözüm İçin Diğer Parametreleri Hesapla ============
fprintf('\n===== Calculated Parameters for four precision points =====\n');

if isempty(S.lambda1_sym)
    fprintf('There is no real solution.\n');
else
    num_solutions = length(S.lambda1_sym);

    for i = 1:num_solutions
        current_lambda1 = double(S.lambda1_sym(i));
        current_lambda2 = double(S.lambda2_sym(i));

        % Sadece gerçek çözümlerle devam et
        if isreal(current_lambda1) && isreal(current_lambda2)
            fprintf('--- Solution %d ---\n', i);

            % Yeni tanımlamalarınıza göre P0, P1, P2, P3 hesaplamaları
            p0 = L_params(1) + M_params(1)*current_lambda1 + N_params(1)*current_lambda2;
            p1 = L_params(2) + M_params(2)*current_lambda1 + N_params(2)*current_lambda2;
            p2 = L_params(3) + M_params(3)*current_lambda1 + N_params(3)*current_lambda2;
            p3 = L_params(4) + M_params(4)*current_lambda1 + N_params(4)*current_lambda2;

            % Şimdi diğer parametreleri hesaplayalım
            % p4 ve p5 tanımlamaları
            p4 = p1 * p3; % p4 = (s1 * cos(phi)) / b;  ve p1 = s1 * cos(phi), p3 = 1/b olduğu için
            p5 = p2 * p3; % p5 = (s1 * sin(phi)) / b; ve p2 = s1 * sin(phi), p3 = 1/b olduğu için

            % s1 ve phi hesaplaması
            s1 = sqrt(p1.^2 + p2.^2);
            phi = atan2(p2, p1);

            % b hesaplaması
            if abs(p3) < eps * 1e3 % p3 sıfıra yakınsa b tanımsız olur
                fprintf('Uyarı: p3 değeri sıfıra çok yakın (%.6f). b tanımsız oldu.\n', p3);
                b = NaN;
            else
                b = 1 / p3;
            end

            % a hesaplaması (karekök içi negatif kontrolü ile)
            % a^2 = s1^2 + b^2 - 2 * b * p0 formülünden türetilmiştir
            val_for_a_sqrt = s1^2 + b^2 - 2 * b * p0;
            if val_for_a_sqrt < 0
                fprintf('Uyarı: Çözüm %d için a hesaplanırken karekök içi negatif (%.6f). a karmaşık olacak.\n', i, val_for_a_sqrt);
                a = sqrt(complex(val_for_a_sqrt)); % Karmaşık sayı olarak hesapla
            else
                a = sqrt(val_for_a_sqrt);
            end

            % ========= 6. Sonuçları göster ============
            fprintf('lambda1 = %.6f\n', current_lambda1);
            fprintf('lambda2 = %.6f\n', current_lambda2);
            fprintf('s1      = %.6f\n', s1);
            fprintf('phi     = %.6f rad (%.2f deg)\n', phi, rad2deg(phi));
            fprintf('b       = %.6f\n', b);
            fprintf('a       = %.6f\n', a);
        end
    end
end

clearvars -except x y alpha poly_fit;
