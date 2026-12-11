# openscad-ean

3D printable **EAN-13** and **EAN-8** barcodes for [OpenSCAD](https://openscad.org).

![A 3D barcode tag](images/preview.png)

```openscad
use <ean.scad>

ean_tag("4006381333931");               // plate with raised bars and digits
ean_bars("96385074", x = 1);            // 2D bars for your own model
```

A code may include its check digit (it is verified) or leave it out (it is added).

| Parameter | Default | Meaning |
|---|---|---|
| `x` | 0.8 | width of the narrowest bar, mm |
| `height` | 25 | height of the bars, mm |
| `plate`, `relief` | 1.2, 0.6 | thickness of the plate and of the raised bars (`ean_tag`) |
| `digits` | true | print the number under the bars |
| `grow` | 0 | widen or narrow every bar to compensate for your printer, mm |

Print the plate light and change to a dark filament at height `plate`.

The output was checked by rendering 16 codes and reading each back with the ZXing decoder.

Documentation, how the encoding works and printing tips:
[3D printable EAN barcodes in OpenSCAD](https://kokybiskasvetaine.lt/dev/openscad-barcode/)

Made by Justas at [kokybiskasvetaine.lt](https://kokybiskasvetaine.lt/). MIT license.
