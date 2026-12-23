# Digital halftoning in MATLAB

Turns a grayscale image into pure black and white in two ways, so that it still looks gray from a distance. Group project of three for EE409 Digital Image Processing, Ankara Yıldırım Beyazıt University, December 2025.

![Original, circular dots and Bayer dithering, cropped](comparison.png)

*Left to right: original, circular dots, Bayer dithering. Crop from the sample image.*

## Methods

- **Circular dots**: the image is split into blocks and each block gets one black dot. Darker blocks get larger dots, as in offset printing. The dot size also depends on local contrast.
- **Ordered dithering**: every pixel is compared with a repeating 8×8 Bayer threshold matrix.

Both start with adaptive histogram equalisation to raise local contrast.

Bayer dithering works on single pixels, so it keeps edges and fine detail. The circular method keeps only one dot per block, and because the dots never fill a block completely, its output is lighter than the original.

## Run it

Needs MATLAB with Image Processing Toolbox. Tested in R2024b.

```matlab
halftone
```

It reads `sample.png` and writes `halftone_circular.png` and `halftone_bayer.png`. Change the file name in the first line of code to try another image.
