% ---- HALFTONE PROJECT: Circular Dots + Ordered Dithering ----
% EE409 Digital Image Processing, group project

I = imread('sample.png');                 
if size(I,3)==3, I = rgb2gray(I); end  
I = im2double(I);

% ---------- Ortak ön işlem ----------
Ieq = adapthisteq(I,'NumTiles',[8 8],'ClipLimit',0.01);  % kontrast artırma
[H, W] = size(Ieq);

% ===============================================================
% =============== 1) Circular Halftone Method ===================
% ===============================================================

blk = round(min(H, W)/110);     % boyuta göre blok
blk = max(6, min(blk, 20));     
fprintf('Circular halftone -> blk = %d\n', blk);

Hc = floor(H/blk)*blk; Wc = floor(W/blk)*blk;
Ieq = Ieq(1:Hc, 1:Wc);
Out = uint8(255*ones(Hc, Wc));

[X, Y] = meshgrid(1:blk, 1:blk);
cx = (blk+1)/2; cy = (blk+1)/2;

for y = 1:blk:Hc
    for x = 1:blk:Wc
        roi = Ieq(y:y+blk-1, x:x+blk-1);
        m = mean(roi(:));
        s = std(roi(:));

        % adaptif gamma
        tone_gamma = 1 + 1.2*(0.5 - m);
        tone_gamma = max(0.7, min(1.4, tone_gamma));
        m_eff = m.^tone_gamma;

        % nokta yarıçapı
        r = (1 - m_eff) * (blk/2 - 1) * 0.95 * (1 + 0.9*s/0.25);
        r = max(0, min(r, (blk/2 - 1)));

        mask = (X - cx).^2 + (Y - cy).^2 <= r.^2;
        block = uint8(255*ones(blk, blk));
        block(mask) = 0;
        Out(y:y+blk-1, x:x+blk-1) = block;
    end
end

figure, imshow(Out);
title('Circular Halftone (Adaptive Gamma)');
imwrite(Out,'halftone_circular.png');

% ===============================================================
% =============== 2) Ordered Dithering (Bayer 8x8) ==============
% ===============================================================

B = (1/64)*[ ...
  0 48 12 60  3 51 15 63;
 32 16 44 28 35 19 47 31;
  8 56  4 52 11 59  7 55;
 40 24 36 20 43 27 39 23;
  2 50 14 62  1 49 13 61;
 34 18 46 30 33 17 45 29;
 10 58  6 54  9 57  5 53;
 42 26 38 22 41 25 37 21];

Ipad = padarray(Ieq, mod(-size(Ieq),[8 8]), 'post');
Btile = repmat(B, ceil(size(Ipad,1)/8), ceil(size(Ipad,2)/8));
Btile = Btile(1:size(Ipad,1), 1:size(Ipad,2));

OutB = uint8(255*(Ipad > Btile));
OutB = OutB(1:size(Ieq,1),1:size(Ieq,2));

figure, imshow(OutB);
title('Ordered Dithering (Bayer 8x8)');
imwrite(OutB,'halftone_bayer.png');
