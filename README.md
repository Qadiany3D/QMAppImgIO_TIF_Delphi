<p align="center"><img src="docs/poster.png" alt="QMAppImgIO_TIF" width="100%"></p>

# QMAppImgIO_TIF

A self-contained **TIFF / BigTIFF reader and writer** for Delphi.

* **No dependencies** besides the Delphi RTL and `QM_BaseType`. Deflate (zlib), LZW and PackBits are
  implemented in the unit: no DLL, no C runtime, no external zlib.
* **Any integer depth from 1 to 64 bits per channel**, signed and unsigned.
* **Floating point**: half (16), float (32) and double (64).
* Load and save **from memory or from files** (ANSI and wide file names).
* Classic TIFF and **BigTIFF**, both byte orders, strips and tiles, chunky and planar.
* Exact: nothing is gamma-corrected, colour-managed or premultiplied. Float data is never clamped.

---

## Contents

- [Pixel formats](#pixel-formats)
- [What Load returns](#what-load-returns)
- [What Save writes](#what-save-writes)
- [Quick start](#quick-start)
- [API overview](#api-overview)
- [Error codes](#error-codes)
- [Supported / unsupported TIFF features](#supported--unsupported-tiff-features)
- [Installation](#installation)
- [License](#license)

---

## Pixel formats

The in-memory formats are the simple ones, whose samples have a whole number of bytes:
8 / 16 / 32 / 64-bit **unsigned (U)** or **signed (I)** integers, and 32 / 64-bit **floats (F)**.
Every sample type exists as `GRAY`, `GRAYA` (gray + alpha), `RGB` and `RGBA`.
The pixel records are the ones of `QM_BaseType` (`QM_RGBA_U8`, `QM_RGBA_I64`, `QM_GRAY_F32`, ...).

| Sample type | GRAY | GRAYA | RGB | RGBA |
|---|---:|---:|---:|---:|
| U8   |  5 |  6 |  1 |  2 |
| U16  |  7 |  8 |  3 |  4 |
| F32  | 11 | 12 |  9 | 10 |
| I8   | 15 | 16 | 13 | 14 |
| I16  | 19 | 20 | 17 | 18 |
| U32  | 23 | 24 | 21 | 22 |
| I32  | 27 | 28 | 25 | 26 |
| U64  | 31 | 32 | 29 | 30 |
| I64  | 35 | 36 | 33 | 34 |
| F64  | 39 | 40 | 37 | 38 |

The constants are named `QMAPPIMGIO_TIF_FORMAT_<KIND>_<TYPE>`, for example
`QMAPPIMGIO_TIF_FORMAT_RGBA_I64`.

---

## What Load returns

The file may have any depth; **Load picks the in-memory format from the file** and always
delivers *full-range* samples:

| Samples in the file | In-memory sample |
|---|---|
| unsigned integer 1..8 bit   | U8  |
| unsigned integer 9..16 bit  | U16 |
| unsigned integer 17..32 bit | U32 |
| unsigned integer 33..64 bit | U64 |
| signed integer 1..8 bit     | I8  |
| signed integer 9..16 bit    | I16 |
| signed integer 17..32 bit   | I32 |
| signed integer 33..64 bit   | I64 |
| IEEE float 16 (half) / 32 bit | F32 |
| IEEE float 64 bit           | F64 |
| palette (ColorMap)          | RGB U8, or RGB U16 if the map needs 16 bits |
| CMYK (Separated)            | RGB U8 / U16 (`R = (1-C)(1-K)`, ...) |

* **Unsigned** samples with fewer bits than the in-memory sample are rescaled to the full range
  with rounding: 12-bit `0..4095` arrives as `0..65535`, 1-bit as `0 / 255`.
  Depths of exactly 8 / 16 / 32 / 64 bits are copied bit for bit.
* **Signed** samples are scaled so that **zero stays zero** and the most negative / most positive
  values map to the most negative / most positive values of the in-memory type
  (a 12-bit signed `-2048..2047` arrives as 16-bit `-32768..32767`). They are stored as two's
  complement (`SampleFormat = 2`) and are **not** biased.
* **Half** floats are converted to float; **float / double** are passed through bit for bit.
* MinIsWhite gray is inverted so that 0 is black.
* Alpha is an extra sample declared by `ExtraSamples`. It is never converted;
  `INFO.AlphaIsPremultiplied` only reports what the file says.
* Orientation, ICC profile, resolution, software and description are **reported**, not applied.

`QMAppImgIO_TIF_Info_Get_*` returns the same information (and the chosen output format)
**without decoding the pixels**, which is handy for file dialogs and previews.

---

## What Save writes

Any of the 40 formats can be written as one page (strips). Options (`QMAPPIMGIO_TIF_SAVE_OPTIONS`,
defaults from `QMAppImgIO_TIF_SaveOptions_Init`):

| Option | Meaning |
|---|---|
| `Compression` | none (default), PackBits, LZW, deflate |
| `Predictor` | auto / none / horizontal (8, 16, 32, 64-bit integers) / floating point (16, 32, 64-bit floats). LZW and deflate only |
| `CompressionLevel` | deflate: 0 = default (6), 1 (fast) .. 9 (smallest) |
| `RowsPerStrip` | 0 = automatic (about 64 KB per strip) |
| `BitsPerSample` | 0 = the format's own. Integers: `1 .. bits of the format` (e.g. 12 for 12-bit data from a U16 image, 1..64 for U64). Floats: 16, 32 or 64. Samples are rounded to that depth (the reverse of Load) and bit-packed |
| `ByteOrder` | little endian (default) or big endian |
| `BigTIFF` | auto (only if the file would not fit in 4 GB), off, on |
| `AlphaPremultiplied` | only labels the alpha as "associated" |
| `Orientation` | 0 = no tag, else 1..8 |
| `WriteResolution`, `XResolution`, `YResolution`, `ResolutionUnit` | resolution tags |
| `p_ICCProfile`, `ICCProfileSize` | embedded ICC profile |
| `p_Software`, `p_ImageDescription` | ASCII text tags |

Signed integers are written as two's complement with `SampleFormat = 2`, floats with `SampleFormat = 3`.

---

## Quick start

```pascal
uses
    QM_BaseType, QMAppImgIO_TIF;

var
    Img     : PQMAPPIMGIO_TIF_IMAGE;
    Info    : QMAPPIMGIO_TIF_INFO;
    Desc    : QMAPPIMGIO_TIF_DESC;
    Opt     : QMAPPIMGIO_TIF_SAVE_OPTIONS;
    Pixels  : array of Byte;
    R       : QM_RESULT;
begin
    Img := QM_NULL;

    { load page 0: the pixel format is chosen from the file }
    R := QMAppImgIO_TIF_Image_Create_LoadFromFile_W(
             @Img, PQM_WCHAR(PWideChar(FileName)), 0, @Info);

    if (R <> QM_OK) then
        Exit;

    QMAppImgIO_TIF_Image_Desc_Get(Img, @Desc);

    { copy all pixels out: Width * Height * pixel size bytes }
    SetLength(Pixels, Int64(Desc.Width) * Desc.Height *
                      QMAppImgIO_TIF_PixFmt_GetPixelSize(Desc.Format));
    QMAppImgIO_TIF_Image_PixelsData_Get(Img, 0, 0, @Pixels[0]);

    { save it again: deflate + automatic predictor }
    QMAppImgIO_TIF_SaveOptions_Init(@Opt);
    Opt.Compression := QMAPPIMGIO_TIF_COMPRESSION_DEFLATE;
    R := QMAppImgIO_TIF_Image_SaveToFile_W(Img, @Opt, PQM_WCHAR(PWideChar(OutName)));

    QMAppImgIO_TIF_Image_Release(Img);
end;
```

Creating an image yourself:

```pascal
Desc.Width  := 640;
Desc.Height := 480;
Desc.Format := QMAPPIMGIO_TIF_FORMAT_RGBA_I16;

QMAppImgIO_TIF_Image_Create(@Img, @Desc);                        { zero-initialised }
QMAppImgIO_TIF_Image_PixelsData_Set(Img, 0, 0, @MyPixels[0]);    { start pixel 0, 0 = all }
{ ... save ... }
QMAppImgIO_TIF_Image_Release(Img);
```

Saving a 12-bit image from a 16-bit buffer:

```pascal
QMAppImgIO_TIF_SaveOptions_Init(@Opt);
Opt.BitsPerSample := 12;
Opt.Compression   := QMAPPIMGIO_TIF_COMPRESSION_LZW;
QMAppImgIO_TIF_Image_SaveToFile_W(Img, @Opt, PQM_WCHAR(PWideChar(OutName)));
```

All routines use the `stdcall` calling convention.

---

## API overview

All functions return `QM_RESULT` (`QM_OK` = 0, errors are negative) unless noted.
`_A` = ANSI file name, `_W` = wide file name, `FromMemory` = memory buffer.

| Group | Functions |
|---|---|
| Format check | `CheckFileFormatFromMemory`, `CheckFileFormat_A`, `CheckFileFormat_W` |
| Image object | `Image_Create`, `Image_Release` (`void`), `Image_Desc_Get`, `Image_PixelsData_Get`, `Image_PixelsData_Set`, `PixFmt_GetPixelSize` |
| Load | `Image_Create_LoadFromMemory`, `Image_Create_LoadFromFile_A`, `Image_Create_LoadFromFile_W` |
| Save | `SaveOptions_Init`, `Image_SaveToMemory_GetSize`, `Image_SaveToMemory`, `Image_SaveToFile_A`, `Image_SaveToFile_W` |
| Information (no pixel decoding) | `PageCount_Get_FromMemory / _FromFile_A / _FromFile_W`, `Info_Get_FromMemory / _FromFile_A / _FromFile_W`, `ICCProfile_Get_FromMemory / _FromFile_A / _FromFile_W` |

(every name is prefixed `QMAppImgIO_TIF_`)

Notes:

* **Pages.** Load / Info take a `PageIndex` (0 = first page). `PageCount_Get_*` and `INFO.PageCount`
  tell how many pages the file has.
* **`p_Out_Info` is optional** (may be `nil`). `QMAPPIMGIO_TIF_INFO` also reports tiles, compression,
  predictor, planar configuration, resolution, ICC size, software, description and warnings.
* **Rows.** `Image_PixelsData_Get / _Set` copy `PixelsCount` pixels starting at `StartPixel`
  (`PixelsCount = 0` means "up to the end"). Rows are top-down.
* **Save in two steps.** `SaveToMemory_GetSize` gives the exact size, then `SaveToMemory` fills your buffer.
* **ICC profiles.** `ICCProfile_Get_*` copies the embedded profile; call it with a `nil` buffer to learn the size
  (it then returns `ERROR_BUFFER_TOO_SMALL` and fills the size).
* On failure `pp_Out_Image^` is left untouched; a failed Save never leaves a partial file behind.

---

## Error codes

| Constant | Value | Meaning |
|---|---:|---|
| `QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT` | -1 | bad argument or option |
| `QMAPPIMGIO_TIF_ERROR_INVALID_FILE` | -2 | corrupt, truncated, or not a TIFF |
| `QMAPPIMGIO_TIF_ERROR_UNSUPPORTED` | -3 | valid TIFF outside the supported scope |
| `QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY` | -4 | |
| `QMAPPIMGIO_TIF_ERROR_BUFFER_TOO_SMALL` | -5 | |
| `QMAPPIMGIO_TIF_ERROR_IO` | -6 | file could not be opened / read / written |
| `QMAPPIMGIO_TIF_ERROR_OVERFLOW` | -7 | size does not fit (e.g. classic TIFF over 4 GB with `BigTIFF = off`) |
| `QMAPPIMGIO_TIF_ERROR_INTERNAL` | -8 | |
| `QMAPPIMGIO_TIF_ERROR_NOT_FOUND` | -9 | e.g. no ICC profile in the page |
| `QMAPPIMGIO_TIF_ERROR_PAGE_OUT_OF_RANGE` | -10 | `PageIndex` >= number of pages |
| `QMAPPIMGIO_TIF_ERROR_NULL_POINTER` | -100 | |
| `QMAPPIMGIO_TIF_ERROR_PIXEL_INDEX_OUT_OF_RANGE` | -101 | |

---

## Supported / unsupported TIFF features

**Supported**

* Classic TIFF and BigTIFF, little and big endian
* Strips and tiles; chunky and planar (`PlanarConfiguration` 1 and 2)
* Compression: none, PackBits, LZW, Deflate (both codes, 8 and 32946)
* Predictors: horizontal differencing (8 / 16 / 32 / 64-bit integers) and floating point (16 / 32 / 64-bit)
* FillOrder 1 and 2
* Photometric: MinIsWhite, MinIsBlack, RGB, palette, CMYK (Separated)
* Integer samples 1..64 bit (signed and unsigned), IEEE float 16 / 32 / 64 bit
* One alpha sample (associated or unassociated), additional extra samples are ignored
* Multi-page files (Load / Info of any page)

**Not supported** (reported as `ERROR_UNSUPPORTED`)

* CCITT, JPEG, LZMA, WebP, ... compressed data
* YCbCr, CIELab and other photometric interpretations
* Samples of different sizes in one pixel
* Old-style (LSB) LZW
* Writing multi-page files, tiles, planar layout (Save writes one chunky page in strips)

The loader checks all chunk tables against the file size **before** allocating, and a corrupt file
returns an error instead of crashing.

---

## Installation

Add these units to your project:

| File | |
|---|---|
| `QMAppImgIO_TIF.pas` | this library |
| `QM_BaseType.pas` | Base types and pixel format definitions from [QM3D_Delphi](https://github.com/Qadiany3D/QM3D_Delphi). |

The units use unit scope names (`System.SysUtils`, `System.Classes`), so Delphi XE2 or newer is required.
Nothing else is needed. The largest accepted image is `QMAPPIMGIO_TIF_MAX_PIXELS` pixels
(`Width * Height`, default `$80000000`), a constant at the top of the implementation section.

---

## License

This project is licensed under the Apache License, Version 2.0.
See the [LICENSE](LICENSE) file for details.

Author: Mohammad Qadiany
