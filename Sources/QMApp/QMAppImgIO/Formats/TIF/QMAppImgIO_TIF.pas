(*************************************************************)
(*                                                           *)
(*           *** BesmeAllaheArrahmaneArraheam ***            *)
(*                                                           *)
(*  QMAppImgIO_TIF          ( Delphi Unit    )               *)
(*  Part Of QMApp           ( QMApplications )               *)
(*                                                           *)
(*  File    : QMAppImgIO_TIF.pas                             *)
(*  Email   : qadianymohammad@gmail.com                      *)
(*  GitHub  : https://github.com/Qadiany3D                   *)
(*  Author  : Mohammad_Qadiany (1405)                        *)
(*                                                           *)
(*  Development Note:                                        *)
(*  Architecture, design, and technical specifications by    *)
(*  Mohammad Qadiany. Implementation developed primarily     *)
(*  with AI assistance, under the author's direction and     *)
(*  technical supervision.                                   *)
(*                                                           *)
(*  Version :                                                *)
(*                                                           *)
(*      1405_09_19__14_08 ( First Version                  ) *)
(*                                                           *)
(*************************************************************)

unit QMAppImgIO_TIF;

interface

uses
    QM_BaseType;

(*===========================================================*)
(*                                                           *)
(* Pixel formats of in-memory images                         *)
(*                                                           *)
(*   The in-memory formats have samples of 8 / 16 / 32 / 64  *)
(*   bit, signed (I) or unsigned (U) integers, or 32 / 64    *)
(*   bit floats (F).  The FILE may have ANY integer depth    *)
(*   1..64 and 16 (half) / 32 / 64 bit floats.               *)
(*                                                           *)
(*   Load picks the format from the FILE, always with FULL   *)
(*   RANGE samples:                                          *)
(*                                                           *)
(*      unsigned integer   1..8   bit      xx_U8             *)
(*      unsigned integer   9..16  bit      xx_U16            *)
(*      unsigned integer  17..32  bit      xx_U32            *)
(*      unsigned integer  33..64  bit      xx_U64            *)
(*      signed integer     1..8   bit      xx_I8             *)
(*      signed integer     9..16  bit      xx_I16            *)
(*      signed integer    17..32  bit      xx_I32            *)
(*      signed integer    33..64  bit      xx_I64            *)
(*      IEEE float        16 (half) / 32   xx_F32            *)
(*      IEEE float        64 bit           xx_F64            *)
(*                                                           *)
(*      xx = GRAY (GRAYA with alpha), RGB (RGBA with alpha)  *)
(*      palette -> RGB_U8 / RGB_U16, CMYK -> RGB_U8 / U16    *)
(*                                                           *)
(*   Unsigned samples with fewer bits are rescaled to the    *)
(*   full range with rounding (12-bit 0..4095 -> 16-bit      *)
(*   0..65535); depths 8 / 16 / 32 / 64 are copied exactly.  *)
(*   Signed samples are scaled so that ZERO STAYS ZERO and   *)
(*   the most negative / positive values map to the most     *)
(*   negative / positive ones.  Half floats are converted to *)
(*   float; float / double are passed through bit for bit.   *)
(*                                                           *)
(*===========================================================*)

type

    QMAPPIMGIO_TIF_PIXEL_FORMAT =
        (
            QMAPPIMGIO_TIF_FORMAT_RGB_U8        = 1,   (* QM_RGB_U8      *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_U8       = 2,   (* QM_RGBA_U8     *)
            QMAPPIMGIO_TIF_FORMAT_RGB_U16       = 3,   (* QM_RGB_U16     *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_U16      = 4,   (* QM_RGBA_U16    *)

            QMAPPIMGIO_TIF_FORMAT_GRAY_U8       = 5,   (* QM_GRAY_U8     *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_U8      = 6,   (* QM_GRAYA_U8    *)
            QMAPPIMGIO_TIF_FORMAT_GRAY_U16      = 7,   (* QM_GRAY_U16    *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_U16     = 8,   (* QM_GRAYA_U16   *)

            QMAPPIMGIO_TIF_FORMAT_RGB_F32       = 9,   (* QM_RGB_F32     *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_F32      = 10,  (* QM_RGBA_F32    *)
            QMAPPIMGIO_TIF_FORMAT_GRAY_F32      = 11,  (* QM_GRAY_F32   : one QM_FLT32 *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_F32     = 12,  (* QM_GRAYA_F32  : gray, alpha  *)

            QMAPPIMGIO_TIF_FORMAT_RGB_I8        = 13,  (* QM_RGB_I8      *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_I8       = 14,  (* QM_RGBA_I8     *)
            QMAPPIMGIO_TIF_FORMAT_GRAY_I8       = 15,  (* QM_GRAY_I8     *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_I8      = 16,  (* QM_GRAYA_I8    *)

            QMAPPIMGIO_TIF_FORMAT_RGB_I16       = 17,  (* QM_RGB_I16     *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_I16      = 18,  (* QM_RGBA_I16    *)
            QMAPPIMGIO_TIF_FORMAT_GRAY_I16      = 19,  (* QM_GRAY_I16    *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_I16     = 20,  (* QM_GRAYA_I16   *)

            QMAPPIMGIO_TIF_FORMAT_RGB_U32       = 21,  (* QM_RGB_U32     *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_U32      = 22,  (* QM_RGBA_U32    *)
            QMAPPIMGIO_TIF_FORMAT_GRAY_U32      = 23,  (* QM_GRAY_U32    *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_U32     = 24,  (* QM_GRAYA_U32   *)

            QMAPPIMGIO_TIF_FORMAT_RGB_I32       = 25,  (* QM_RGB_I32     *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_I32      = 26,  (* QM_RGBA_I32    *)
            QMAPPIMGIO_TIF_FORMAT_GRAY_I32      = 27,  (* QM_GRAY_I32    *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_I32     = 28,  (* QM_GRAYA_I32   *)

            QMAPPIMGIO_TIF_FORMAT_RGB_U64       = 29,  (* QM_RGB_U64     *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_U64      = 30,  (* QM_RGBA_U64    *)
            QMAPPIMGIO_TIF_FORMAT_GRAY_U64      = 31,  (* QM_GRAY_U64    *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_U64     = 32,  (* QM_GRAYA_U64   *)

            QMAPPIMGIO_TIF_FORMAT_RGB_I64       = 33,  (* QM_RGB_I64     *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_I64      = 34,  (* QM_RGBA_I64    *)
            QMAPPIMGIO_TIF_FORMAT_GRAY_I64      = 35,  (* QM_GRAY_I64    *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_I64     = 36,  (* QM_GRAYA_I64   *)

            QMAPPIMGIO_TIF_FORMAT_RGB_F64       = 37,  (* QM_RGB_F64     *)
            QMAPPIMGIO_TIF_FORMAT_RGBA_F64      = 38,  (* QM_RGBA_F64    *)
            QMAPPIMGIO_TIF_FORMAT_GRAY_F64      = 39,  (* QM_GRAY_F64   : one QM_FLT64 *)
            QMAPPIMGIO_TIF_FORMAT_GRAYA_F64     = 40,  (* QM_GRAYA_F64  : gray, alpha  *)

            QMAPPIMGIO_TIF_FORMAT____FORCE32BIT = $7fffffff  (* Force 32-Bit *)
        );

    QMAPPIMGIO_TIF_DESC = packed record
        Width               : QM_ULONG;
        Height              : QM_ULONG;
        Format              : QMAPPIMGIO_TIF_PIXEL_FORMAT;
    end;

(*===========================================================*)

    QMAPPIMGIO_TIF_IMAGE = record
        Reserved            : QM_ULONG;
    end;

(*===========================================================*)
(*                                                           *)
(* Information about a page of a TIFF file                   *)
(*   (filled by Load and Info_Get; exactly what the file says) *)
(*                                                           *)
(*===========================================================*)

    QMAPPIMGIO_TIF_INFO = packed record
        (* File *)
        IsBigEndian             : QM_LBOOL;         (* "MM" (otherwise "II"). *)
        IsBigTIFF               : QM_LBOOL;
        PageIndex               : QM_ULONG;         (* The page this info belongs to. *)
        PageCount               : QM_ULONG;         (* Number of pages (IFDs) in the file. *)

        (* Image file directory *)
        Width                   : QM_ULONG;
        Height                  : QM_ULONG;
        NewSubfileType          : QM_ULONG;         (* Bit 0: reduced-resolution version, bit 1: one page of many, bit 2: mask. *)
        BitsPerSample           : QM_ULONG;         (* As stored (all samples must have the same value). *)
        SamplesPerPixel         : QM_ULONG;
        SampleFormat            : QM_ULONG;         (* 1 unsigned, 2 signed, 3 IEEE float, 4 undefined (read as unsigned). *)
        Photometric             : QM_ULONG;         (* 0 MinIsWhite, 1 MinIsBlack, 2 RGB, 3 palette, 5 separated (CMYK). *)
        Compression             : QM_ULONG;         (* TIFF code: 1 none, 5 LZW, 8 / 32946 deflate, 32773 PackBits. *)
        Predictor               : QM_ULONG;         (* 1 none, 2 horizontal, 3 floating point. *)
        PlanarConfig            : QM_ULONG;         (* 1 chunky, 2 planar (separate planes). *)
        FillOrder               : QM_ULONG;
        IsTiled                 : QM_LBOOL;
        TileWidth               : QM_ULONG;
        TileHeight              : QM_ULONG;
        RowsPerStrip            : QM_ULONG;         (* Strips only. *)
        ChunkCount              : QM_ULONG;         (* Strips or tiles of the page (all planes). *)
        Orientation             : QM_ULONG;         (* 1..8; reported only, the pixels are NOT rotated. *)

        (* What Load returns *)
        OutputFormat            : QM_ULONG;         (* QMAPPIMGIO_TIF_PIXEL_FORMAT value. *)
        IsGray                  : QM_LBOOL;
        HasAlpha                : QM_LBOOL;
        ExtraSampleCount        : QM_ULONG;
        AlphaIsPremultiplied    : QM_LBOOL;         (* ExtraSamples says "associated alpha"; the data is not converted. *)
        PaletteSize             : QM_ULONG;         (* ColorMap entries (palette images), else 0. *)

        (* Other tags *)
        HasResolution           : QM_LBOOL;
        XResolution             : QM_FLT64;
        YResolution             : QM_FLT64;
        ResolutionUnit          : QM_ULONG;         (* 1 none, 2 inch, 3 centimetre. *)
        HasICCProfile           : QM_LBOOL;
        ICCProfileSize          : QM_ULONG;
        Software                : array [0..127] of QM_ACHAR;
        ImageDescription        : array [0..255] of QM_ACHAR;

        (* Diagnostics of Load (0 / empty for Info_Get) *)
        WarningCount            : QM_ULONG;                     (* Harmless oddities that did not fail the load. *)
        Message_                : array [0..95]  of QM_ACHAR;   (* First warning. *)
    end;

(*===========================================================*)
(*                                                           *)
(* Save options                                              *)
(*                                                           *)
(*===========================================================*)

    QMAPPIMGIO_TIF_COMPRESSION =
        (
            QMAPPIMGIO_TIF_COMPRESSION_NONE         = 0,   (* Default: fastest, readable by everything. *)
            QMAPPIMGIO_TIF_COMPRESSION_PACKBITS     = 1,
            QMAPPIMGIO_TIF_COMPRESSION_LZW          = 2,
            QMAPPIMGIO_TIF_COMPRESSION_DEFLATE      = 3,   (* "Adobe deflate" (code 8): the best ratio. *)

            QMAPPIMGIO_TIF_COMPRESSION____FORCE32BIT = $7fffffff  (* Force 32-Bit *)
        );

    QMAPPIMGIO_TIF_PREDICTOR =
        (
            QMAPPIMGIO_TIF_PREDICTOR_AUTO           = 0,   (* LZW / deflate: horizontal for 8 / 16 / 32 / 64-bit integers,
                                                              floating point for float; otherwise none. *)
            QMAPPIMGIO_TIF_PREDICTOR_NONE           = 1,
            QMAPPIMGIO_TIF_PREDICTOR_HORIZONTAL     = 2,   (* 8 / 16 / 32 / 64-bit integer samples (in the FILE); LZW or deflate only. *)
            QMAPPIMGIO_TIF_PREDICTOR_FLOAT          = 3,   (* 16 / 32 / 64-bit float samples (in the FILE); LZW or deflate only. *)

            QMAPPIMGIO_TIF_PREDICTOR____FORCE32BIT  = $7fffffff  (* Force 32-Bit *)
        );

    QMAPPIMGIO_TIF_BYTEORDER =
        (
            QMAPPIMGIO_TIF_BYTEORDER_LITTLE         = 0,   (* "II" (default) *)
            QMAPPIMGIO_TIF_BYTEORDER_BIG            = 1,   (* "MM" *)

            QMAPPIMGIO_TIF_BYTEORDER____FORCE32BIT  = $7fffffff  (* Force 32-Bit *)
        );

    QMAPPIMGIO_TIF_BIGTIFF =
        (
            QMAPPIMGIO_TIF_BIGTIFF_AUTO             = 0,   (* BigTIFF only when the file would not fit in 4 GB. *)
            QMAPPIMGIO_TIF_BIGTIFF_OFF              = 1,   (* Classic TIFF; fails with ERROR_OVERFLOW when it does not fit. *)
            QMAPPIMGIO_TIF_BIGTIFF_ON               = 2,

            QMAPPIMGIO_TIF_BIGTIFF____FORCE32BIT    = $7fffffff  (* Force 32-Bit *)
        );

    QMAPPIMGIO_TIF_SAVE_OPTIONS = packed record
        Compression             : QMAPPIMGIO_TIF_COMPRESSION;
        Predictor               : QMAPPIMGIO_TIF_PREDICTOR;
        CompressionLevel        : QM_ULONG;         (* Deflate only: 0 = default (6), 1 (fast) .. 9 (smallest). *)
        RowsPerStrip            : QM_ULONG;         (* 0 = automatic (strips of about 64 KB). *)
        BitsPerSample           : QM_ULONG;         (* 0 = the format's own (8 / 16 / 32 / 64).
                                                       Integer formats (U / I): 1 .. the bits of the format, e.g. 1..8
                                                       for *_U8 / *_I8, 1..64 for *_U64 / *_I64.  The samples are
                                                       rounded to that many bits (the reverse of Load: unsigned are
                                                       rescaled, signed keep zero) and bit-packed.
                                                       Float formats (F32 / F64): 16 (half), 32 or 64; the values are
                                                       converted (nothing is scaled or clamped).
                                                       Signed integers are stored as two's complement with
                                                       SampleFormat = 2, floats with SampleFormat = 3. *)
        ByteOrder               : QMAPPIMGIO_TIF_BYTEORDER;
        BigTIFF                 : QMAPPIMGIO_TIF_BIGTIFF;
        AlphaPremultiplied      : QM_LBOOL;         (* Only labels the alpha as "associated"; the data is not changed. *)
        Orientation             : QM_ULONG;         (* 0 = do not write the tag, else 1..8. *)
        WriteResolution         : QM_LBOOL;
        XResolution             : QM_FLT64;         (* Pixels per ResolutionUnit. *)
        YResolution             : QM_FLT64;
        ResolutionUnit          : QM_ULONG;         (* 1 none, 2 inch, 3 centimetre. *)
        p_ICCProfile            : Pointer;          (* Optional embedded ICC profile. *)
        ICCProfileSize          : QM_ULONG;
        p_Software              : PQM_ACHAR;        (* Optional, ASCII. *)
        p_ImageDescription      : PQM_ACHAR;        (* Optional, ASCII. *)
        Reserved                : array [0..3] of QM_ULONG;   (* Must be zero. *)
    end;

(*===========================================================*)
(*                                                           *)
(* Pointer types                                             *)
(*                                                           *)
(*===========================================================*)

    PQMAPPIMGIO_TIF_DESC =
    ^QMAPPIMGIO_TIF_DESC;

    PQMAPPIMGIO_TIF_IMAGE =
    ^QMAPPIMGIO_TIF_IMAGE;

    PPQMAPPIMGIO_TIF_IMAGE =
    ^PQMAPPIMGIO_TIF_IMAGE;

    PQMAPPIMGIO_TIF_INFO =
    ^QMAPPIMGIO_TIF_INFO;

    PQMAPPIMGIO_TIF_SAVE_OPTIONS =
    ^QMAPPIMGIO_TIF_SAVE_OPTIONS;

(*===========================================================*)
(*                                                           *)
(* Error codes (all negative; QM_OK == 0)                    *)
(*                                                           *)
(*===========================================================*)

const
    QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT           : QM_RESULT = -1;
    QMAPPIMGIO_TIF_ERROR_INVALID_FILE               : QM_RESULT = -2; (* corrupt / truncated / not a TIFF *)
    QMAPPIMGIO_TIF_ERROR_UNSUPPORTED                : QM_RESULT = -3; (* valid TIFF outside the supported scope *)
    QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY              : QM_RESULT = -4;
    QMAPPIMGIO_TIF_ERROR_BUFFER_TOO_SMALL           : QM_RESULT = -5;
    QMAPPIMGIO_TIF_ERROR_IO                         : QM_RESULT = -6;
    QMAPPIMGIO_TIF_ERROR_OVERFLOW                   : QM_RESULT = -7;
    QMAPPIMGIO_TIF_ERROR_INTERNAL                   : QM_RESULT = -8;
    QMAPPIMGIO_TIF_ERROR_NOT_FOUND                  : QM_RESULT = -9;  (* e.g. no ICC profile in the page *)
    QMAPPIMGIO_TIF_ERROR_PAGE_OUT_OF_RANGE          : QM_RESULT = -10; (* PageIndex >= number of pages *)

    QMAPPIMGIO_TIF_ERROR_NULL_POINTER               : QM_RESULT = -100;
    QMAPPIMGIO_TIF_ERROR_PIXEL_INDEX_OUT_OF_RANGE   : QM_RESULT = -101;

(*===========================================================*)
(*                                                           *)
(* Check file format                                         *)
(*                                                           *)
(*===========================================================*)

function QMAppImgIO_TIF_CheckFileFormatFromMemory
    (
        const p_FileMemory          : Pointer;
        const MemorySize            : QM_SIZET
    )                               : QM_RESULT; stdcall;

function QMAppImgIO_TIF_CheckFileFormat_A
    (
        const p_FileName            : PQM_ACHAR
    )                               : QM_RESULT; stdcall;

function QMAppImgIO_TIF_CheckFileFormat_W
    (
        const p_FileName            : PQM_WCHAR
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

function QMAppImgIO_TIF_PixFmt_GetPixelSize
    (
        const Format                : QMAPPIMGIO_TIF_PIXEL_FORMAT
    )                               : QM_SIZET; stdcall;

(*===========================================================*)

function QMAppImgIO_TIF_Image_Desc_Get
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
              p_Out_Desc            : PQMAPPIMGIO_TIF_DESC
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

function QMAppImgIO_TIF_Image_PixelsData_Get
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const StartPixel            : QM_ULONG;     (* 0 .. (WxH - 1) *)
        const PixelsCount           : QM_ULONG;     (* 0 : up to the end;  StartPixel + PixelsCount <= WxH *)
              p_Out_PixelsData      : Pointer
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

function QMAppImgIO_TIF_Image_PixelsData_Set
    (
              p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const StartPixel            : QM_ULONG;     (* 0 .. (WxH - 1) *)
        const PixelsCount           : QM_ULONG;     (* 0 : up to the end;  StartPixel + PixelsCount <= WxH *)
        const p_Src_PixelsData      : Pointer
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

(* Defaults: no compression (predictor AUTO), deflate level 6, automatic strips,
   the format's own sample size, little-endian classic TIFF (BigTIFF only if
   needed), straight alpha, no orientation / resolution / ICC / text tags. *)
function QMAppImgIO_TIF_SaveOptions_Init
    (
              p_Out_Options         : PQMAPPIMGIO_TIF_SAVE_OPTIONS
    )                               : QM_RESULT; stdcall;

(*===========================================================*)
(*                                                           *)
(* Image object                                              *)
(*                                                           *)
(*===========================================================*)

(* CreateImage allocates a zero-initialised image (Width and Height at least 1
   and Width*Height at most QMAPPIMGIO_TIF_MAX_PIXELS, overridable at build
   time).  The pointer *pp_Out_Image must be released with Image_Release. *)
function QMAppImgIO_TIF_Image_Create
    (
              pp_Out_Image          : PPQMAPPIMGIO_TIF_IMAGE;
        const p_Desc                : PQMAPPIMGIO_TIF_DESC
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

procedure QMAppImgIO_TIF_Image_Release
    (
              p_Image               : PQMAPPIMGIO_TIF_IMAGE
    ); stdcall;

(*===========================================================*)
(*                                                           *)
(* Load                                                      *)
(*                                                           *)
(*===========================================================*)

(* Loads page PageIndex (0 = the first page) of a TIFF / BigTIFF file.
   Supported: strips and tiles, chunky and planar, both byte orders,
   compression none / PackBits / LZW / deflate (with the horizontal and the
   floating-point predictor), FillOrder 1 and 2, bilevel / gray / RGB /
   palette / CMYK photometrics, 1..32-bit integers, 16 / 32 / 64-bit floats,
   one alpha sample.  See QMAPPIMGIO_TIF_PIXEL_FORMAT for the mapping.
   ERROR_UNSUPPORTED: other compressions (CCITT, JPEG, LZMA, ...), YCbCr,
   CIELab and other photometrics, samples of different sizes, 64-bit integers.
   ERROR_PAGE_OUT_OF_RANGE: PageIndex >= the number of pages.
   Truncated / corrupt data is ERROR_INVALID_FILE.
   p_Out_Info may be QM_NULL.  On failure *pp_Out_Image is not modified. *)
function QMAppImgIO_TIF_Image_Create_LoadFromMemory
    (
              pp_Out_Image          : PPQMAPPIMGIO_TIF_IMAGE;
        const p_Memory              : Pointer;
        const MemorySize            : QM_SIZET;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

function QMAppImgIO_TIF_Image_Create_LoadFromFile_A
    (
              pp_Out_Image          : PPQMAPPIMGIO_TIF_IMAGE;
        const p_FileName            : PQM_ACHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

(* Wide-character path. Windows: _wfopen. Other systems: converted to UTF-8
   and opened with fopen. *)
function QMAppImgIO_TIF_Image_Create_LoadFromFile_W
    (
              pp_Out_Image          : PPQMAPPIMGIO_TIF_IMAGE;
        const p_FileName            : PQM_WCHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;

(*===========================================================*)
(*                                                           *)
(* Save (p_Options = QM_NULL means defaults)                     *)
(*                                                           *)
(*===========================================================*)

(* Writes the image as ONE page, planar configuration chunky, strips.  All
   12 formats are stored exactly (U8 / U16 / 32-bit float), unless
   Options.BitsPerSample asks for fewer bits. *)
function QMAppImgIO_TIF_Image_SaveToMemory_GetSize
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const p_Options             : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
              p_Out_RequiredSize    : PQM_SIZET
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

function QMAppImgIO_TIF_Image_SaveToMemory
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const p_Options             : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
              p_Out_Memory          : Pointer;
        const MemorySize            : QM_SIZET;
              p_Out_WrittenSize     : PQM_SIZET
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

function QMAppImgIO_TIF_Image_SaveToFile_A
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const p_Options             : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
        const p_FileName            : PQM_ACHAR
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

function QMAppImgIO_TIF_Image_SaveToFile_W
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const p_Options             : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
        const p_FileName            : PQM_WCHAR
    )                               : QM_RESULT; stdcall;

(*===========================================================*)
(*                                                           *)
(* Information without decoding the pixels                   *)
(*                                                           *)
(*===========================================================*)

(* Number of pages (IFDs) of the file. *)
function QMAppImgIO_TIF_PageCount_Get_FromMemory
    (
        const p_Memory              : Pointer;
        const MemorySize            : QM_SIZET;
              p_Out_PageCount       : PQM_ULONG
    )                               : QM_RESULT; stdcall;

function QMAppImgIO_TIF_PageCount_Get_FromFile_A
    (
        const p_FileName            : PQM_ACHAR;
              p_Out_PageCount       : PQM_ULONG
    )                               : QM_RESULT; stdcall;

function QMAppImgIO_TIF_PageCount_Get_FromFile_W
    (
        const p_FileName            : PQM_WCHAR;
              p_Out_PageCount       : PQM_ULONG
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

(* Fills QMAPPIMGIO_TIF_INFO for one page from its directory only (fast: no
   pixel decoding), e.g. for file dialogs and previews. *)
function QMAppImgIO_TIF_Info_Get_FromMemory
    (
        const p_Memory              : Pointer;
        const MemorySize            : QM_SIZET;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;

function QMAppImgIO_TIF_Info_Get_FromFile_A
    (
        const p_FileName            : PQM_ACHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;

function QMAppImgIO_TIF_Info_Get_FromFile_W
    (
        const p_FileName            : PQM_WCHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

(* Copies the embedded ICC profile of a page.  p_Out_Profile may be QM_NULL;
   *p_Out_ProfileSize always receives the size.  ERROR_NOT_FOUND when the page
   has no profile, ERROR_BUFFER_TOO_SMALL when p_Out_Profile is QM_NULL or too
   small (use that to learn the size). *)
function QMAppImgIO_TIF_ICCProfile_Get_FromMemory
    (
        const p_Memory              : Pointer;
        const MemorySize            : QM_SIZET;
        const PageIndex             : QM_ULONG;
              p_Out_Profile         : Pointer;
        const ProfileBufferSize     : QM_SIZET;
              p_Out_ProfileSize     : PQM_SIZET
    )                               : QM_RESULT; stdcall;

function QMAppImgIO_TIF_ICCProfile_Get_FromFile_A
    (
        const p_FileName            : PQM_ACHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Profile         : Pointer;
        const ProfileBufferSize     : QM_SIZET;
              p_Out_ProfileSize     : PQM_SIZET
    )                               : QM_RESULT; stdcall;

function QMAppImgIO_TIF_ICCProfile_Get_FromFile_W
    (
        const p_FileName            : PQM_WCHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Profile         : Pointer;
        const ProfileBufferSize     : QM_SIZET;
              p_Out_ProfileSize     : PQM_SIZET
    )                               : QM_RESULT; stdcall;

(*===========================================================*)

implementation

{$POINTERMATH ON}
{$OVERFLOWCHECKS OFF}
{$RANGECHECKS OFF}

uses
    System.SysUtils,
    System.Classes;

(*===========================================================*)
(*                                                           *)
(*  QMAppImgIO_TIF.pas                                       *)
(*                                                           *)
(*  TIFF implementation for QMAppImgIO.                      *)
(*                                                           *)
(*  Dependency:                                              *)
(*      none.  Deflate (zlib) data is read and written by an *)
(*      inflate / deflate implementation in this unit.       *)
(*                                                           *)
(*  Design:                                                  *)
(*      One page of a TIFF.  The library is an exact bridge  *)
(*      between the file and a pixel buffer: the samples are *)
(*      only brought to the full range of the in-memory      *)
(*      format (8 / 16-bit integer or 32-bit float); nothing *)
(*      is gamma-corrected or colour-managed.                *)
(*                                                           *)
(*      Load   - the directory (IFD) is parsed, the strips / *)
(*               tiles are decompressed (none, PackBits,     *)
(*               LZW, deflate, with the horizontal and       *)
(*               floating-point predictors), unpacked from   *)
(*               any bit depth and written to the image.     *)
(*               Palette and CMYK images are expanded to RGB.*)
(*      Save   - one page, strips, any of the 12 formats;    *)
(*               optional PackBits / LZW / deflate with      *)
(*               predictor, odd bit depths, big-endian,      *)
(*               BigTIFF, ICC, resolution, orientation.      *)
(*      Info   - everything about a page comes from the      *)
(*               directory alone.                            *)
(*                                                           *)
(*  Notes:                                                   *)
(*      - Size limits: QMAPPIMGIO_TIF_MAX_PIXELS             *)
(*        (default 2^31 pixels).                             *)
(*      - CCITT, JPEG, LZMA, WebP, ... compressed TIFFs,     *)
(*        YCbCr, CIELab and old-style (LSB) LZW are          *)
(*        ERROR_UNSUPPORTED.                                 *)
(*                                                           *)
(*===========================================================*)

const
    QMAPPIMGIO_TIF_MAX_PIXELS   = $80000000;

type
    QM_TIF_SIZE         = NativeUInt;   (* unsigned size_t *)

    QMAPPIMGIO_TIF_IMAGE_RES = record
        Desc            : QMAPPIMGIO_TIF_DESC;

        pp_Scanline     : PPointer;     (* pp_Scanline[0] is always the TOP row. *)
        p_Pixels        : Pointer;      (* One contiguous allocation containing all rows. *)
    end;

    PQMAPPIMGIO_TIF_IMAGE_RES =
    ^QMAPPIMGIO_TIF_IMAGE_RES;

(*===========================================================*)
(* Small helpers                                             *)
(*===========================================================*)

function QM_TIF_MulSize
    (
        a               : QM_TIF_SIZE;
        b               : QM_TIF_SIZE;
        var p_Result    : QM_TIF_SIZE
    ) : Boolean;
begin
    if (a <> 0) and (b > (High(QM_TIF_SIZE) div a)) then
        Result := False
    else
    begin
        p_Result := a * b;
        Result := True;
    end;
end;

function QM_TIF_AddSize
    (
        a               : QM_TIF_SIZE;
        b               : QM_TIF_SIZE;
        var p_Result    : QM_TIF_SIZE
    ) : Boolean;
begin
    if (b > (High(QM_TIF_SIZE) - a)) then
        Result := False
    else
    begin
        p_Result := a + b;
        Result := True;
    end;
end;

function QM_TIF_ValidDimensions
    (
        Width           : QM_ULONG;
        Height          : QM_ULONG
    ) : Boolean;
begin
    if (Width = 0) or (Height = 0) then
        Result := False
    else
    if (Width > $7FFFFFFF) or (Height > $7FFFFFFF) then
        Result := False
    else
    if (QM_UINT64(Width) * QM_UINT64(Height)) > QM_UINT64(QMAPPIMGIO_TIF_MAX_PIXELS) then
        Result := False
    else
        Result := True;
end;

function QM_TIF_StrLen
    (
        p_src           : PAnsiChar
    ) : QM_TIF_SIZE;
begin
    Result := 0;

    if (p_src <> QM_NULL) then
        while (p_src[Result] <> #0) do
            Inc(Result);
end;

procedure QM_TIF_CopyText
    (
        p_dst           : PQM_ACHAR;
        dst_size        : QM_TIF_SIZE;
        p_src           : PAnsiChar
    );
var
    n               : QM_TIF_SIZE;
begin
    if (p_dst = QM_NULL) or (dst_size = 0) then
        Exit;

    n := QM_TIF_StrLen(p_src);

    if (n >= dst_size) then
        n := dst_size - 1;

    if (n <> 0) then
        Move(p_src^, p_dst^, n);

    p_dst[n] := QM_ACHAR(0);
end;

const
    QM_TIF_MASK32       = QM_UINT64($FFFFFFFF);

function QM_TIF_Rescale128
    (
        v               : QM_UINT64;
        maxs            : QM_UINT64;
        maxd            : QM_UINT64
    ) : QM_UINT64;
var
    a_lo, a_hi      : QM_UINT64;
    b_lo, b_hi      : QM_UINT64;
    p0, p1, p2, p3  : QM_UINT64;
    mid             : QM_UINT64;
    lo, hi          : QM_UINT64;
    q, r            : QM_UINT64;
    half            : QM_UINT64;
    bit, carry      : QM_UINT64;
    i               : Integer;
begin
    (* (v * maxd + maxs / 2) / maxs with a 128-bit intermediate (slow path:
       only when a 64-bit operand is involved). *)
    a_lo := v and QM_TIF_MASK32;
    a_hi := v shr 32;
    b_lo := maxd and QM_TIF_MASK32;
    b_hi := maxd shr 32;

    p0 := a_lo * b_lo;
    p1 := a_lo * b_hi;
    p2 := a_hi * b_lo;
    p3 := a_hi * b_hi;

    mid := (p0 shr 32) + (p1 and QM_TIF_MASK32) + (p2 and QM_TIF_MASK32);
    lo  := (p0 and QM_TIF_MASK32) or (mid shl 32);
    hi  := p3 + (p1 shr 32) + (p2 shr 32) + (mid shr 32);

    q    := 0;
    r    := 0;
    half := maxs div 2;

    lo := lo + half;

    if (lo < half) then
        hi := hi + 1;

    for i := 127 downto 0 do
    begin
        if (i >= 64) then
            bit := (hi shr (i - 64)) and 1
        else
            bit := (lo shr i) and 1;

        carry := r shr 63;
        r := (r shl 1) or bit;

        if (carry <> 0) or (r >= maxs) then
        begin
            r := r - maxs;

            if (i < 64) then
                q := q or (QM_UINT64(1) shl i);
        end;
    end;

    Result := q;
end;

(* Maps v in 0..maxs to 0..maxd with rounding. *)
function QM_TIF_Rescale
    (
        v               : QM_UINT64;
        maxs            : QM_UINT64;
        maxd            : QM_UINT64
    ) : QM_UINT64;
begin
    if (maxs = maxd) then
        Result := v
    else
    if (maxs <= QM_TIF_MASK32) and (maxd <= QM_TIF_MASK32) then
        Result := (v * maxd + maxs div 2) div maxs
    else
    if ((maxd mod maxs) = 0) then                       (* e.g. 8 -> 16 / 32 / 64 bit: exact *)
        Result := v * (maxd div maxs)
    else
    if (v <= ((High(QM_UINT64) - maxs div 2) div maxd)) then
        Result := (v * maxd + maxs div 2) div maxs
    else
        Result := QM_TIF_Rescale128(v, maxs, maxd);
end;

(* The low n bits (n = 1..64) set. *)
function QM_TIF_BitMask
    (
        n               : QM_ULONG
    ) : QM_UINT64;
begin
    if (n >= 64) then
        Result := High(QM_UINT64)
    else
        Result := (QM_UINT64(1) shl n) - 1;
end;

(* The n-bit two's complement pattern v as a signed number. *)
function QM_TIF_SignExtend
    (
        v               : QM_UINT64;
        n               : QM_ULONG
    ) : QM_SINT64;
begin
    if (n < 64) and (((v shr (n - 1)) and 1) <> 0) then
        v := v or (not QM_TIF_BitMask(n));

    Result := QM_SINT64(v);
end;

(* Signed n-bit sample (two's complement pattern v) -> signed m-bit pattern.
   Zero stays zero and the most negative / most positive values map to the
   most negative / most positive ones (the same rounding as Rescale). *)
function QM_TIF_SignedRescale
    (
        v               : QM_UINT64;
        n               : QM_ULONG;
        m               : QM_ULONG
    ) : QM_UINT64;
var
    sv              : QM_SINT64;
    a, d            : QM_UINT64;
begin
    if (n = m) then
    begin
        Result := v;
        Exit;
    end;

    sv := QM_TIF_SignExtend(v, n);

    if (sv >= 0) then
    begin
        if (sv = 0) then
            d := 0
        else
            d := QM_TIF_Rescale(QM_UINT64(sv), QM_TIF_BitMask(n - 1), QM_TIF_BitMask(m - 1));
    end
    else
    begin
        a := QM_UINT64(0) - QM_UINT64(sv);          (* |sv|, exact for the most negative value too *)
        d := QM_UINT64(0) - QM_TIF_Rescale(a, QM_UINT64(1) shl (n - 1), QM_UINT64(1) shl (m - 1));
    end;

    Result := d and QM_TIF_BitMask(m);
end;

function QM_TIF_IsLittleEndian : Boolean;
var
    one             : QM_UINT16;
begin
    one := 1;

    Result := (PQM_UINT8(@one)^ = 1);
end;

(*===========================================================*)
(* Pixel formats                                             *)
(*===========================================================*)

type
    QM_TIF_FMTINFO = record
        ch                  : QM_UINT8;     (* samples per pixel: 1 gray, 2 gray + alpha, 3 RGB, 4 RGBA *)
        bytes               : QM_UINT8;     (* bytes of one sample: 1, 2, 4 or 8 *)
        cls                 : QM_UINT8;     (* 0 unsigned integer, 1 signed integer, 2 float *)
    end;

const
    (* index = format *)
    QM_TIF_FMT_TABLE : array [1..40] of QM_TIF_FMTINFO =
        (
            (ch: 3; bytes: 1; cls: 0), (ch: 4; bytes: 1; cls: 0), (ch: 3; bytes: 2; cls: 0), (ch: 4; bytes: 2; cls: 0),     (*  1.. 4 RGB_U8  RGBA_U8  RGB_U16 RGBA_U16 *)
            (ch: 1; bytes: 1; cls: 0), (ch: 2; bytes: 1; cls: 0), (ch: 1; bytes: 2; cls: 0), (ch: 2; bytes: 2; cls: 0),     (*  5.. 8 GRAY_U8 GRAYA_U8 GRAY_U16 GRAYA_U16 *)
            (ch: 3; bytes: 4; cls: 2), (ch: 4; bytes: 4; cls: 2), (ch: 1; bytes: 4; cls: 2), (ch: 2; bytes: 4; cls: 2),     (*  9..12 *_F32 *)
            (ch: 3; bytes: 1; cls: 1), (ch: 4; bytes: 1; cls: 1), (ch: 1; bytes: 1; cls: 1), (ch: 2; bytes: 1; cls: 1),     (* 13..16 *_I8  *)
            (ch: 3; bytes: 2; cls: 1), (ch: 4; bytes: 2; cls: 1), (ch: 1; bytes: 2; cls: 1), (ch: 2; bytes: 2; cls: 1),     (* 17..20 *_I16 *)
            (ch: 3; bytes: 4; cls: 0), (ch: 4; bytes: 4; cls: 0), (ch: 1; bytes: 4; cls: 0), (ch: 2; bytes: 4; cls: 0),     (* 21..24 *_U32 *)
            (ch: 3; bytes: 4; cls: 1), (ch: 4; bytes: 4; cls: 1), (ch: 1; bytes: 4; cls: 1), (ch: 2; bytes: 4; cls: 1),     (* 25..28 *_I32 *)
            (ch: 3; bytes: 8; cls: 0), (ch: 4; bytes: 8; cls: 0), (ch: 1; bytes: 8; cls: 0), (ch: 2; bytes: 8; cls: 0),     (* 29..32 *_U64 *)
            (ch: 3; bytes: 8; cls: 1), (ch: 4; bytes: 8; cls: 1), (ch: 1; bytes: 8; cls: 1), (ch: 2; bytes: 8; cls: 1),     (* 33..36 *_I64 *)
            (ch: 3; bytes: 8; cls: 2), (ch: 4; bytes: 8; cls: 2), (ch: 1; bytes: 8; cls: 2), (ch: 2; bytes: 8; cls: 2)      (* 37..40 *_F64 *)
        );

(* False for an invalid format. *)
function QM_TIF_FormatInfo
    (
        Format          : QMAPPIMGIO_TIF_PIXEL_FORMAT;
        var fi          : QM_TIF_FMTINFO
    ) : Boolean;
var
    f               : QM_ULONG;
begin
    f := QM_ULONG(Format);

    if (f < 1) or (f > 40) then
        Result := False
    else
    begin
        fi := QM_TIF_FMT_TABLE[f];
        Result := True;
    end;
end;

(* Samples per pixel of a format (0 for an invalid one). *)
function QM_TIF_FormatChannels
    (
        Format          : QMAPPIMGIO_TIF_PIXEL_FORMAT
    ) : QM_ULONG;
var
    fi              : QM_TIF_FMTINFO;
begin
    if (QM_TIF_FormatInfo(Format, fi)) then
        Result := fi.ch
    else
        Result := 0;
end;

(* Bytes of one sample of a format: 1, 2, 4 or 8 (0 for an invalid one). *)
function QM_TIF_FormatSampleSize
    (
        Format          : QMAPPIMGIO_TIF_PIXEL_FORMAT
    ) : QM_ULONG;
var
    fi              : QM_TIF_FMTINFO;
begin
    if (QM_TIF_FormatInfo(Format, fi)) then
        Result := fi.bytes
    else
        Result := 0;
end;

function QMAppImgIO_TIF_PixFmt_GetPixelSize
    (
        const Format                : QMAPPIMGIO_TIF_PIXEL_FORMAT
    )                               : QM_SIZET; stdcall;
begin
    Result := QM_SIZET(QM_TIF_FormatChannels(Format)) *
              QM_SIZET(QM_TIF_FormatSampleSize(Format));
end;

(* Output format from the sample class / size, gray / alpha. *)
function QM_TIF_MakeFormat
    (
        cls             : Integer;      (* 0 unsigned, 1 signed, 2 float *)
        bytes           : Integer;      (* 1, 2, 4 or 8 *)
        gray            : Boolean;
        alpha           : Boolean
    ) : QMAPPIMGIO_TIF_PIXEL_FORMAT;
var
    ch              : Integer;
    k               : Integer;
begin
    if (gray) then
    begin
        if (alpha) then
            ch := 2
        else
            ch := 1;
    end
    else
    begin
        if (alpha) then
            ch := 4
        else
            ch := 3;
    end;

    Result := QMAPPIMGIO_TIF_FORMAT_RGB_U8;     (* never: every combination exists *)

    for k := 1 to 40 do
    begin
        if (QM_TIF_FMT_TABLE[k].cls = cls) and (QM_TIF_FMT_TABLE[k].bytes = bytes) and
           (QM_TIF_FMT_TABLE[k].ch = ch) then
        begin
            Result := QMAPPIMGIO_TIF_PIXEL_FORMAT(k);
            Exit;
        end;
    end;
end;

(*===========================================================*)
(* Image object                                              *)
(*===========================================================*)

function QMAppImgIO_TIF_Image_Create
    (
              pp_Out_Image          : PPQMAPPIMGIO_TIF_IMAGE;
        const p_Desc                : PQMAPPIMGIO_TIF_DESC
    )                               : QM_RESULT; stdcall;
var
    pixel_count     : QM_TIF_SIZE;
    pixel_size      : QM_TIF_SIZE;
    pixel_bytes     : QM_TIF_SIZE;
    row_bytes       : QM_TIF_SIZE;
    scanline_bytes  : QM_TIF_SIZE;
    p_pixels        : Pointer;
    pp_scanlines    : PPointer;
    p_img_res       : PQMAPPIMGIO_TIF_IMAGE_RES;
    y               : QM_ULONG;
    Width           : QM_ULONG;
    Height          : QM_ULONG;
    Format          : QMAPPIMGIO_TIF_PIXEL_FORMAT;
begin
    if (pp_Out_Image = QM_NULL) or (p_Desc = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Width   := p_Desc^.Width;
    Height  := p_Desc^.Height;
    Format  := p_Desc^.Format;

    p_pixels        := QM_NULL;
 (* pp_scanlines    := QM_NULL; // never used *)

    pixel_size := QM_TIF_SIZE(QMAppImgIO_TIF_PixFmt_GetPixelSize(Format));

    if (pixel_size = 0) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
        Exit;
    end;

    if (not QM_TIF_ValidDimensions(Width, Height)) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    if (
            (not QM_TIF_MulSize(QM_TIF_SIZE(Width), QM_TIF_SIZE(Height), pixel_count)) or
            (not QM_TIF_MulSize(pixel_count, pixel_size, pixel_bytes)) or
            (not QM_TIF_MulSize(QM_TIF_SIZE(Width), pixel_size, row_bytes)) or
            (not QM_TIF_MulSize(QM_TIF_SIZE(Height), SizeOf(Pointer), scanline_bytes))
        ) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_OVERFLOW;
        Exit;
    end;

    p_img_res := QM_NULL;

    try
        p_img_res := AllocMem(SizeOf(QMAPPIMGIO_TIF_IMAGE_RES));
        p_pixels := AllocMem(pixel_bytes);
        pp_scanlines := AllocMem(scanline_bytes);
    except
        if (p_img_res <> QM_NULL) then
            FreeMem(p_img_res);

        if (p_pixels <> QM_NULL) then
            FreeMem(p_pixels);

        Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
        Exit;
    end;

    for y := 0 to Height - 1 do
        pp_scanlines[y] := PQM_UINT8(p_pixels) + (QM_TIF_SIZE(y) * row_bytes);

    p_img_res^.Desc.Width   := Width;
    p_img_res^.Desc.Height  := Height;
    p_img_res^.Desc.Format  := Format;
    p_img_res^.p_Pixels     := p_pixels;
    p_img_res^.pp_Scanline  := pp_scanlines;

    pp_Out_Image^ := PQMAPPIMGIO_TIF_IMAGE(p_img_res);

    Result := QM_OK;
end;

procedure QMAppImgIO_TIF_Image_Release
    (
              p_Image               : PQMAPPIMGIO_TIF_IMAGE
    ); stdcall;
var
    p_img_res       : PQMAPPIMGIO_TIF_IMAGE_RES;
begin
    if (p_Image <> QM_NULL) then
    begin
        p_img_res := PQMAPPIMGIO_TIF_IMAGE_RES(p_Image);

        if (p_img_res^.pp_Scanline <> QM_NULL) then
            FreeMem(p_img_res^.pp_Scanline);

        if (p_img_res^.p_Pixels <> QM_NULL) then
            FreeMem(p_img_res^.p_Pixels);

        FillChar(p_img_res^, SizeOf(p_img_res^), 0);
        FreeMem(p_img_res);
    end;
end;

function QMAppImgIO_TIF_Image_Desc_Get
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
              p_Out_Desc            : PQMAPPIMGIO_TIF_DESC
    )                               : QM_RESULT; stdcall;
var
    p_img_res       : PQMAPPIMGIO_TIF_IMAGE_RES;
begin
    if (p_Image <> QM_NULL) and (p_Out_Desc <> QM_NULL) then
    begin
        p_img_res := PQMAPPIMGIO_TIF_IMAGE_RES(p_Image);
        p_Out_Desc^ := p_img_res^.Desc;
        Result := QM_OK;
    end
    else
        Result := QMAPPIMGIO_TIF_ERROR_NULL_POINTER;
end;

(*===========================================================*)

function QMAppImgIO_TIF_Image_PixelsData_Get
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const StartPixel            : QM_ULONG;     (* 0 .. (WxH - 1) *)
        const PixelsCount           : QM_ULONG;     (* 0 : up to the end;  StartPixel + PixelsCount <= WxH *)
              p_Out_PixelsData      : Pointer
    )                               : QM_RESULT; stdcall;
var
    p_img_res       : PQMAPPIMGIO_TIF_IMAGE_RES;
    WxH             : QM_UINT64;
    pixels_count    : QM_UINT64;
    sz              : QM_TIF_SIZE;
begin
    if (p_Image = QM_NULL) or (p_Out_PixelsData = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_NULL_POINTER;
        Exit;
    end;

    p_img_res := PQMAPPIMGIO_TIF_IMAGE_RES(p_Image);

    WxH := QM_UINT64(p_img_res^.Desc.Width) * QM_UINT64(p_img_res^.Desc.Height);

    if (QM_UINT64(StartPixel) >= WxH) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_PIXEL_INDEX_OUT_OF_RANGE;
        Exit;
    end;

    if (PixelsCount = 0) then
        pixels_count := WxH - StartPixel
    else
        pixels_count := PixelsCount;

    if ((QM_UINT64(StartPixel) + pixels_count) > WxH) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_PIXEL_INDEX_OUT_OF_RANGE;
        Exit;
    end;

    sz := QM_TIF_SIZE(QMAppImgIO_TIF_PixFmt_GetPixelSize(p_img_res^.Desc.Format));

    Move(
        (PQM_UINT8(p_img_res^.p_Pixels) + (QM_TIF_SIZE(StartPixel) * sz))^,
        PQM_UINT8(p_Out_PixelsData)^,
        QM_TIF_SIZE(pixels_count) * sz);

    Result := QM_OK;
end;

(*===========================================================*)

function QMAppImgIO_TIF_Image_PixelsData_Set
    (
              p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const StartPixel            : QM_ULONG;     (* 0 .. (WxH - 1) *)
        const PixelsCount           : QM_ULONG;     (* 0 : up to the end;  StartPixel + PixelsCount <= WxH *)
        const p_Src_PixelsData      : Pointer
    )                               : QM_RESULT; stdcall;
var
    p_img_res       : PQMAPPIMGIO_TIF_IMAGE_RES;
    WxH             : QM_UINT64;
    pixels_count    : QM_UINT64;
    sz              : QM_TIF_SIZE;
begin
    if (p_Image = QM_NULL) or (p_Src_PixelsData = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_NULL_POINTER;
        Exit;
    end;

    p_img_res := PQMAPPIMGIO_TIF_IMAGE_RES(p_Image);

    WxH := QM_UINT64(p_img_res^.Desc.Width) * QM_UINT64(p_img_res^.Desc.Height);

    if (QM_UINT64(StartPixel) >= WxH) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_PIXEL_INDEX_OUT_OF_RANGE;
        Exit;
    end;

    if (PixelsCount = 0) then
        pixels_count := WxH - StartPixel
    else
        pixels_count := PixelsCount;

    if ((QM_UINT64(StartPixel) + pixels_count) > WxH) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_PIXEL_INDEX_OUT_OF_RANGE;
        Exit;
    end;

    sz := QM_TIF_SIZE(QMAppImgIO_TIF_PixFmt_GetPixelSize(p_img_res^.Desc.Format));

    Move(
        PQM_UINT8(p_Src_PixelsData)^,
        (PQM_UINT8(p_img_res^.p_Pixels) + (QM_TIF_SIZE(StartPixel) * sz))^,
        QM_TIF_SIZE(pixels_count) * sz);

    Result := QM_OK;
end;

(*===========================================================*)
(* File helpers                                              *)
(*===========================================================*)

(* Reads a whole file given by an ANSI (p_name_a) or wide (p_name_w) name. *)
function QM_TIF_ReadWholeFile
    (
        p_name_a        : PQM_ACHAR;
        p_name_w        : PQM_WCHAR;
        var pp_Data     : PQM_UINT8;
        var p_Size      : QM_TIF_SIZE
    ) : QM_RESULT;
var
    Stream          : TFileStream;
    FileName        : string;
    FileSize        : Int64;
    p_buffer        : PQM_UINT8;
    used            : QM_TIF_SIZE;
    chunk           : Integer;
    count           : Integer;
begin
    if (p_name_a = QM_NULL) and (p_name_w = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    pp_Data := QM_NULL;
    p_Size  := 0;

    if (p_name_a <> QM_NULL) then
        FileName := string(AnsiString(PAnsiChar(p_name_a)))
    else
        FileName := string(PWideChar(p_name_w));

    try
        Stream := TFileStream.Create(FileName, fmOpenRead or fmShareDenyWrite);
    except
        Result := QMAPPIMGIO_TIF_ERROR_IO;
        Exit;
    end;

    try
        FileSize := Stream.Size;

        if (FileSize < 0) or (QM_UINT64(FileSize) >= QM_UINT64(High(QM_TIF_SIZE))) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OVERFLOW;
            Exit;
        end;

        try
            GetMem(p_buffer, QM_TIF_SIZE(FileSize) + 1);
        except
            Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
            Exit;
        end;

        used := 0;

        try
            while (used < QM_TIF_SIZE(FileSize)) do
            begin
                if ((QM_TIF_SIZE(FileSize) - used) > $40000000) then
                    chunk := $40000000
                else
                    chunk := Integer(QM_TIF_SIZE(FileSize) - used);

                count := Stream.Read((p_buffer + used)^, chunk);

                if (count <= 0) then
                    Break;

                Inc(used, QM_TIF_SIZE(count));
            end;
        except
            FreeMem(p_buffer);
            Result := QMAPPIMGIO_TIF_ERROR_IO;
            Exit;
        end;

        pp_Data := p_buffer;
        p_Size  := used;

        Result := QM_OK;
    finally
        Stream.Free;
    end;
end;

(*===========================================================*)
(* Directory parser                                          *)
(*===========================================================*)

const
    QM_TIF_TAG_NEWSUBFILETYPE       = 254;
    QM_TIF_TAG_IMAGEWIDTH           = 256;
    QM_TIF_TAG_IMAGELENGTH          = 257;
    QM_TIF_TAG_BITSPERSAMPLE        = 258;
    QM_TIF_TAG_COMPRESSION          = 259;
    QM_TIF_TAG_PHOTOMETRIC          = 262;
    QM_TIF_TAG_FILLORDER            = 266;
    QM_TIF_TAG_IMAGEDESCRIPTION     = 270;
    QM_TIF_TAG_STRIPOFFSETS         = 273;
    QM_TIF_TAG_ORIENTATION          = 274;
    QM_TIF_TAG_SAMPLESPERPIXEL      = 277;
    QM_TIF_TAG_ROWSPERSTRIP         = 278;
    QM_TIF_TAG_STRIPBYTECOUNTS      = 279;
    QM_TIF_TAG_XRESOLUTION          = 282;
    QM_TIF_TAG_YRESOLUTION          = 283;
    QM_TIF_TAG_PLANARCONFIG         = 284;
    QM_TIF_TAG_RESOLUTIONUNIT       = 296;
    QM_TIF_TAG_SOFTWARE             = 305;
    QM_TIF_TAG_PREDICTOR            = 317;
    QM_TIF_TAG_COLORMAP             = 320;
    QM_TIF_TAG_TILEWIDTH            = 322;
    QM_TIF_TAG_TILELENGTH           = 323;
    QM_TIF_TAG_TILEOFFSETS          = 324;
    QM_TIF_TAG_TILEBYTECOUNTS       = 325;
    QM_TIF_TAG_INKSET               = 332;
    QM_TIF_TAG_NUMBEROFINKS         = 334;
    QM_TIF_TAG_EXTRASAMPLES         = 338;
    QM_TIF_TAG_SAMPLEFORMAT         = 339;
    QM_TIF_TAG_ICCPROFILE           = 34675;

    QM_TIF_MAX_EXTRA                = 16;
    QM_TIF_MAX_PAGES                = 65536;

type
    QM_TIF_FILE = record
        p                   : PQM_UINT8;
        size                : QM_TIF_SIZE;
        be                  : Boolean;          (* "MM" *)
        big                 : Boolean;          (* BigTIFF *)
        first_ifd           : QM_UINT64;
    end;

    QM_TIF_ENTRY = record
        tag                 : QM_ULONG;
        etype               : QM_ULONG;
        count               : QM_UINT64;
        pos                 : QM_TIF_SIZE;      (* where the value bytes are (validated) *)
    end;

function QM_TIF_Rd16
    (
        const f         : QM_TIF_FILE;
        pos             : QM_TIF_SIZE
    ) : QM_UINT16;
var
    q               : PQM_UINT8;
begin
    q := f.p + pos;

    if (f.be) then
        Result := QM_UINT16((q[0] shl 8) or q[1])
    else
        Result := QM_UINT16((q[1] shl 8) or q[0]);
end;

function QM_TIF_Rd32
    (
        const f         : QM_TIF_FILE;
        pos             : QM_TIF_SIZE
    ) : QM_UINT32;
var
    q               : PQM_UINT8;
begin
    q := f.p + pos;

    if (f.be) then
        Result := (QM_UINT32(q[0]) shl 24) or (QM_UINT32(q[1]) shl 16) or
                  (QM_UINT32(q[2]) shl 8)  or  QM_UINT32(q[3])
    else
        Result := (QM_UINT32(q[3]) shl 24) or (QM_UINT32(q[2]) shl 16) or
                  (QM_UINT32(q[1]) shl 8)  or  QM_UINT32(q[0]);
end;

function QM_TIF_Rd64
    (
        const f         : QM_TIF_FILE;
        pos             : QM_TIF_SIZE
    ) : QM_UINT64;
var
    a, b            : QM_UINT64;
begin
    a := QM_TIF_Rd32(f, pos);
    b := QM_TIF_Rd32(f, pos + 4);

    if (f.be) then
        Result := (a shl 32) or b
    else
        Result := (b shl 32) or a;
end;

function QM_TIF_OpenHeader
    (
        p               : PQM_UINT8;
        size            : QM_TIF_SIZE;
        var f           : QM_TIF_FILE
    ) : QM_RESULT;
begin
    FillChar(f, SizeOf(f), 0);

    if (p = QM_NULL) or (size < 8) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    if (p[0] = Ord('I')) and (p[1] = Ord('I')) then
        f.be := False
    else
    if (p[0] = Ord('M')) and (p[1] = Ord('M')) then
        f.be := True
    else
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    f.p     := p;
    f.size  := size;

    case QM_TIF_Rd16(f, 2) of
        42 :
            begin
                f.big       := False;
                f.first_ifd := QM_TIF_Rd32(f, 4);
            end;

        43 :
            begin
                if (size < 16) or (QM_TIF_Rd16(f, 4) <> 8) or (QM_TIF_Rd16(f, 6) <> 0) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
                    Exit;
                end;

                f.big       := True;
                f.first_ifd := QM_TIF_Rd64(f, 8);
            end;
    else
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    Result := QM_OK;
end;

(* Size in bytes of one value of a TIFF field type (0 = unknown type). *)
function QM_TIF_TypeSize
    (
        etype           : QM_ULONG
    ) : QM_TIF_SIZE;
const
    size : array [0..18] of QM_UINT8 =
        (0, 1, 1, 2, 4, 8, 1, 1, 2, 4, 8, 4, 8, 4, 0, 0, 8, 8, 8);
begin
    if (etype >= 1) and (etype <= 18) then
        Result := size[etype]
    else
        Result := 0;
end;

(* Reads the directory entry at entry_pos.  Returns False when its values lie
   outside the file or the type is unknown (the entry is then ignored). *)
function QM_TIF_ReadEntry
    (
        const f         : QM_TIF_FILE;
        entry_pos       : QM_TIF_SIZE;
        var e           : QM_TIF_ENTRY
    ) : Boolean;
var
    inline_size     : QM_TIF_SIZE;
    field           : QM_TIF_SIZE;
    ts              : QM_TIF_SIZE;
    total           : QM_UINT64;
    off             : QM_UINT64;
begin
    if (f.big) then
    begin
        inline_size := 8;
        field       := entry_pos + 12;
    end
    else
    begin
        inline_size := 4;
        field       := entry_pos + 8;
    end;

    e.tag   := QM_TIF_Rd16(f, entry_pos);
    e.etype := QM_TIF_Rd16(f, entry_pos + 2);

    if (f.big) then
        e.count := QM_TIF_Rd64(f, entry_pos + 4)
    else
        e.count := QM_TIF_Rd32(f, entry_pos + 4);

    ts := QM_TIF_TypeSize(e.etype);

    if (ts = 0) then
    begin
        Result := False;
        Exit;
    end;

    if (e.count > (QM_UINT64(1) shl 40)) then
    begin
        Result := False;
        Exit;
    end;

    total := e.count * ts;

    if (total <= inline_size) then
    begin
        e.pos := field;
        Result := True;
    end
    else
    begin
        if (f.big) then
            off := QM_TIF_Rd64(f, field)
        else
            off := QM_TIF_Rd32(f, field);

        if (off > f.size) or (total > (f.size - off)) then
            Result := False
        else
        begin
            e.pos := QM_TIF_SIZE(off);
            Result := True;
        end;
    end;
end;

(* Value i of an integer-type entry (signed types are zero-extended). *)
function QM_TIF_Get
    (
        const f         : QM_TIF_FILE;
        const e         : QM_TIF_ENTRY;
        i               : QM_UINT64
    ) : QM_UINT64;
var
    pos             : QM_TIF_SIZE;
begin
    pos := e.pos + QM_TIF_SIZE(i) * QM_TIF_TypeSize(e.etype);

    case e.etype of
        1, 2, 6, 7      : Result := f.p[pos];
        3, 8            : Result := QM_TIF_Rd16(f, pos);
        4, 9, 13        : Result := QM_TIF_Rd32(f, pos);
        16, 17, 18      : Result := QM_TIF_Rd64(f, pos);
    else
        Result := 0;
    end;
end;

function QM_TIF_IsIntType
    (
        etype           : QM_ULONG
    ) : Boolean;
begin
    case etype of
        1, 3, 4, 6, 7, 8, 9, 13, 16, 17, 18 : Result := True;
    else
        Result := False;
    end;
end;

(* An integer-type entry with at least one value. *)
function QM_TIF_HasInt
    (
        const e         : QM_TIF_ENTRY
    ) : Boolean;
begin
    Result := QM_TIF_IsIntType(e.etype) and (e.count >= 1);
end;

function QM_TIF_GetRational
    (
        const f         : QM_TIF_FILE;
        const e         : QM_TIF_ENTRY
    ) : Double;
var
    num, den        : Double;
begin
    if ((e.etype = 5) or (e.etype = 10)) and (e.count >= 1) then
    begin
        num := QM_TIF_Rd32(f, e.pos);
        den := QM_TIF_Rd32(f, e.pos + 4);

        if (den <> 0.0) then
            Result := num / den
        else
            Result := 0.0;
    end
    else
        Result := 0.0;
end;

(*
    Locates the directory (IFD) of page `page_index`.
    p_page_count (may be QM_NULL) receives the number of pages found (<= QM_TIF_MAX_PAGES).
*)
function QM_TIF_FindIfd
    (
        const f         : QM_TIF_FILE;
        page_index      : QM_ULONG;
        var p_ifd       : QM_UINT64;
        p_page_count    : PQM_ULONG
    ) : QM_RESULT;
var
    ifd             : QM_UINT64;
    pages           : QM_ULONG;
    found           : QM_UINT64;
    have            : Boolean;
    count           : QM_UINT64;
    entries_pos     : QM_UINT64;
    next_pos        : QM_UINT64;
    esz             : QM_TIF_SIZE;
    min_head        : QM_TIF_SIZE;
    min_tail        : QM_TIF_SIZE;
begin
    ifd     := f.first_ifd;
    pages   := 0;
    found   := 0;
    have    := False;

    if (f.big) then
    begin
        esz         := 20;
        min_head    := 8;
        min_tail    := 8;
    end
    else
    begin
        esz         := 12;
        min_head    := 2;
        min_tail    := 4;
    end;

    while (ifd <> 0) and (pages < QM_TIF_MAX_PAGES) do
    begin
        if (ifd > f.size) or ((f.size - QM_TIF_SIZE(ifd)) < min_head) then
            Break;

        if (f.big) then
            count := QM_TIF_Rd64(f, QM_TIF_SIZE(ifd))
        else
            count := QM_TIF_Rd16(f, QM_TIF_SIZE(ifd));

        entries_pos := ifd + min_head;

        if (count > $FFFF) then
            Break;

        next_pos := entries_pos + count * esz;

        if (next_pos > f.size) or ((f.size - next_pos) < min_tail) then
        begin
            (* The directory itself is cut: it does not count as a page. *)
            Break;
        end;

        if (pages = page_index) then
        begin
            found := ifd;
            have  := True;
        end;

        Inc(pages);

        if (f.big) then
            ifd := QM_TIF_Rd64(f, QM_TIF_SIZE(next_pos))
        else
            ifd := QM_TIF_Rd32(f, QM_TIF_SIZE(next_pos));
    end;

    if (p_page_count <> QM_NULL) then
        p_page_count^ := pages;

    if (pages = 0) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    if (not have) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_PAGE_OUT_OF_RANGE;
        Exit;
    end;

    p_ifd := found;

    Result := QM_OK;
end;

type
    QM_TIF_PAGE = record
        width, height       : QM_ULONG;
        nsubfile            : QM_ULONG;
        spp, comp, photo,
        pred, planar, fill,
        orient              : QM_ULONG;
        tiled               : Boolean;
        tile_w, tile_h, rps : QM_ULONG;

        (* BitsPerSample / SampleFormat of every sample *)
        bps                 : array [0..QM_TIF_MAX_EXTRA + 7] of QM_ULONG;
        sfmt                : array [0..QM_TIF_MAX_EXTRA + 7] of QM_ULONG;
        bps_count           : QM_ULONG;
        sfmt_count          : QM_ULONG;
        has_photo           : Boolean;

        (* strip / tile tables *)
        offsets, counts     : QM_TIF_ENTRY;
        has_offsets         : Boolean;
        has_counts          : Boolean;

        (* extra samples *)
        extra_n             : QM_ULONG;         (* entries of the ExtraSamples tag *)
        extra               : array [0..QM_TIF_MAX_EXTRA - 1] of QM_ULONG;
        has_extra_tag       : Boolean;

        cmap                : QM_TIF_ENTRY;
        has_cmap            : Boolean;
        inkset, ninks       : QM_ULONG;

        icc_pos, icc_len    : QM_TIF_SIZE;

        has_res             : Boolean;
        xres, yres          : Double;
        res_unit            : QM_ULONG;

        software            : array [0..127] of QM_ACHAR;
        descr               : array [0..255] of QM_ACHAR;

        warning_count       : QM_ULONG;
        p_warning           : PAnsiChar;
    end;

    PQM_TIF_PAGE =
    ^QM_TIF_PAGE;

procedure QM_TIF_Warn
    (
        var pg          : QM_TIF_PAGE;
        p_text          : PAnsiChar
    );
begin
    Inc(pg.warning_count);

    if (pg.p_warning = QM_NULL) then
        pg.p_warning := p_text;
end;

procedure QM_TIF_ReadAscii
    (
        const f         : QM_TIF_FILE;
        const e         : QM_TIF_ENTRY;
        p_dst           : PQM_ACHAR;
        dst_size        : QM_TIF_SIZE
    );
var
    n               : QM_TIF_SIZE;
begin
    if (e.etype <> 2) and (e.etype <> 1) and (e.etype <> 7) then
        Exit;

    n := 0;

    while (n < e.count) and ((n + 1) < dst_size) and (f.p[e.pos + n] <> 0) do
    begin
        p_dst[n] := QM_ACHAR(f.p[e.pos + n]);
        Inc(n);
    end;

    p_dst[n] := QM_ACHAR(0);
end;

function QM_TIF_ParsePage
    (
        const f         : QM_TIF_FILE;
        ifd             : QM_UINT64;
        var pg          : QM_TIF_PAGE
    ) : QM_RESULT;
var
    esz             : QM_TIF_SIZE;
    count           : QM_UINT64;
    first           : QM_TIF_SIZE;
    i               : QM_UINT64;
    have_w          : Boolean;
    have_h          : Boolean;
    k               : Integer;
    e               : QM_TIF_ENTRY;
begin
    if (f.big) then
    begin
        esz     := 20;
        count   := QM_TIF_Rd64(f, QM_TIF_SIZE(ifd));
        first   := QM_TIF_SIZE(ifd) + 8;
    end
    else
    begin
        esz     := 12;
        count   := QM_TIF_Rd16(f, QM_TIF_SIZE(ifd));
        first   := QM_TIF_SIZE(ifd) + 2;
    end;

    have_w := False;
    have_h := False;

    FillChar(pg, SizeOf(pg), 0);

    pg.spp      := 1;
    pg.comp     := 1;
    pg.pred     := 1;
    pg.planar   := 1;
    pg.fill     := 1;
    pg.orient   := 1;
    pg.rps      := $FFFFFFFF;
    pg.res_unit := 2;

    i := 0;

    while (i < count) do
    begin
        if (QM_TIF_ReadEntry(f, first + QM_TIF_SIZE(i) * esz, e)) then
        begin
            case e.tag of
                QM_TIF_TAG_NEWSUBFILETYPE :
                    if (QM_TIF_HasInt(e)) then
                        pg.nsubfile := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_IMAGEWIDTH :
                    if (QM_TIF_HasInt(e)) then
                    begin
                        pg.width := QM_ULONG(QM_TIF_Get(f, e, 0));
                        have_w := True;
                    end;

                QM_TIF_TAG_IMAGELENGTH :
                    if (QM_TIF_HasInt(e)) then
                    begin
                        pg.height := QM_ULONG(QM_TIF_Get(f, e, 0));
                        have_h := True;
                    end;

                QM_TIF_TAG_BITSPERSAMPLE :
                    if (QM_TIF_HasInt(e)) then
                    begin
                        if (e.count > (QM_TIF_MAX_EXTRA + 8)) then
                            pg.bps_count := QM_TIF_MAX_EXTRA + 8
                        else
                            pg.bps_count := QM_ULONG(e.count);

                        for k := 0 to Integer(pg.bps_count) - 1 do
                            pg.bps[k] := QM_ULONG(QM_TIF_Get(f, e, k));
                    end;

                QM_TIF_TAG_SAMPLEFORMAT :
                    if (QM_TIF_HasInt(e)) then
                    begin
                        if (e.count > (QM_TIF_MAX_EXTRA + 8)) then
                            pg.sfmt_count := QM_TIF_MAX_EXTRA + 8
                        else
                            pg.sfmt_count := QM_ULONG(e.count);

                        for k := 0 to Integer(pg.sfmt_count) - 1 do
                            pg.sfmt[k] := QM_ULONG(QM_TIF_Get(f, e, k));
                    end;

                QM_TIF_TAG_COMPRESSION :
                    if (QM_TIF_HasInt(e)) then
                        pg.comp := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_PHOTOMETRIC :
                    if (QM_TIF_HasInt(e)) then
                    begin
                        pg.photo := QM_ULONG(QM_TIF_Get(f, e, 0));
                        pg.has_photo := True;
                    end;

                QM_TIF_TAG_FILLORDER :
                    if (QM_TIF_HasInt(e)) then
                        pg.fill := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_ORIENTATION :
                    if (QM_TIF_HasInt(e)) then
                        pg.orient := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_SAMPLESPERPIXEL :
                    if (QM_TIF_HasInt(e)) then
                        pg.spp := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_ROWSPERSTRIP :
                    if (QM_TIF_HasInt(e)) then
                        pg.rps := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_PLANARCONFIG :
                    if (QM_TIF_HasInt(e)) then
                        pg.planar := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_PREDICTOR :
                    if (QM_TIF_HasInt(e)) then
                        pg.pred := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_TILEWIDTH :
                    if (QM_TIF_HasInt(e)) then
                    begin
                        pg.tile_w := QM_ULONG(QM_TIF_Get(f, e, 0));
                        pg.tiled  := True;
                    end;

                QM_TIF_TAG_TILELENGTH :
                    if (QM_TIF_HasInt(e)) then
                    begin
                        pg.tile_h := QM_ULONG(QM_TIF_Get(f, e, 0));
                        pg.tiled  := True;
                    end;

                QM_TIF_TAG_STRIPOFFSETS,
                QM_TIF_TAG_TILEOFFSETS :
                    if (QM_TIF_IsIntType(e.etype)) then
                    begin
                        (* tile tags win over strip tags *)
                        if (not pg.has_offsets) or (e.tag = QM_TIF_TAG_TILEOFFSETS) then
                        begin
                            pg.offsets := e;
                            pg.has_offsets := True;
                        end;
                    end;

                QM_TIF_TAG_STRIPBYTECOUNTS,
                QM_TIF_TAG_TILEBYTECOUNTS :
                    if (QM_TIF_IsIntType(e.etype)) then
                    begin
                        if (not pg.has_counts) or (e.tag = QM_TIF_TAG_TILEBYTECOUNTS) then
                        begin
                            pg.counts := e;
                            pg.has_counts := True;
                        end;
                    end;

                QM_TIF_TAG_EXTRASAMPLES :
                    if (QM_TIF_IsIntType(e.etype)) then
                    begin
                        pg.has_extra_tag := True;

                        if (e.count > QM_TIF_MAX_EXTRA) then
                            pg.extra_n := QM_TIF_MAX_EXTRA
                        else
                            pg.extra_n := QM_ULONG(e.count);

                        for k := 0 to Integer(pg.extra_n) - 1 do
                            pg.extra[k] := QM_ULONG(QM_TIF_Get(f, e, k));
                    end;

                QM_TIF_TAG_COLORMAP :
                    if (e.etype = 3) then
                    begin
                        pg.cmap := e;
                        pg.has_cmap := True;
                    end;

                QM_TIF_TAG_INKSET :
                    if (QM_TIF_HasInt(e)) then
                        pg.inkset := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_NUMBEROFINKS :
                    if (QM_TIF_HasInt(e)) then
                        pg.ninks := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_XRESOLUTION :
                    if (e.etype = 5) and (e.count >= 1) then
                    begin
                        pg.xres := QM_TIF_GetRational(f, e);
                        pg.has_res := True;
                    end;

                QM_TIF_TAG_YRESOLUTION :
                    if (e.etype = 5) and (e.count >= 1) then
                        pg.yres := QM_TIF_GetRational(f, e);

                QM_TIF_TAG_RESOLUTIONUNIT :
                    if (QM_TIF_HasInt(e)) then
                        pg.res_unit := QM_ULONG(QM_TIF_Get(f, e, 0));

                QM_TIF_TAG_SOFTWARE :
                    if (pg.software[0] = #0) then               (* the first one wins *)
                        QM_TIF_ReadAscii(f, e, @pg.software[0], SizeOf(pg.software));

                QM_TIF_TAG_IMAGEDESCRIPTION :
                    if (pg.descr[0] = #0) then
                        QM_TIF_ReadAscii(f, e, @pg.descr[0], SizeOf(pg.descr));

                QM_TIF_TAG_ICCPROFILE :
                    if ((e.etype = 1) or (e.etype = 7)) and (e.count >= 1) then
                    begin
                        pg.icc_pos := e.pos;
                        pg.icc_len := QM_TIF_SIZE(e.count);
                    end;
            end;
        end;

        Inc(i);
    end;

    if (not have_w) or (not have_h) or (pg.width = 0) or (pg.height = 0) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    if (pg.bps_count = 0) then
    begin
        pg.bps[0] := 1;
        pg.bps_count := 1;
        QM_TIF_Warn(pg, 'BitsPerSample missing (1 assumed)');
    end;

    if (pg.spp = 0) or (pg.spp > QM_TIF_MAX_EXTRA) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
        Exit;
    end;

    if (not pg.has_photo) then
    begin
        if (pg.spp >= 3) then
            pg.photo := 2
        else
            pg.photo := 1;

        QM_TIF_Warn(pg, 'PhotometricInterpretation missing');
    end;

    Result := QM_OK;
end;

(*===========================================================*)
(* Decoding plan: what the page is and what Load returns     *)
(*===========================================================*)

type
    QM_TIF_PLAN = record
        dclass              : Integer;      (* output samples: 0 unsigned, 1 signed integer, 2 float *)
        dbytes              : Integer;      (* bytes of one output sample: 1, 2, 4 or 8 *)
        gray                : Boolean;      (* output gray *)
        alpha               : Boolean;      (* output alpha *)
        cls                 : Integer;      (* 0 gray, 1 RGB, 2 palette, 3 CMYK *)
        ncolor              : QM_ULONG;     (* colour samples in the file: 1, 3, 1, 4 *)
        alpha_k             : QM_SLONG;     (* file sample index of the alpha, or -1 *)
        bps                 : QM_ULONG;
        sf                  : Integer;      (* 1 unsigned, 2 signed, 3 float *)
        invert              : Boolean;      (* MinIsWhite *)
        premult             : Boolean;
        spp                 : QM_ULONG;
        pal_n               : QM_ULONG;     (* palette entries *)
        pal_mode            : Integer;      (* 0 use the low byte as 8 bit, 1 high byte, 2 full 16 bit *)
        outfmt              : QMAPPIMGIO_TIF_PIXEL_FORMAT;
    end;

    PQM_TIF_PLAN =
    ^QM_TIF_PLAN;

function QM_TIF_MakePlan(
    const f         : QM_TIF_FILE;
    var pg          : QM_TIF_PAGE;
    var pl          : QM_TIF_PLAN
    ) : QM_RESULT;
var
    k               : QM_ULONG;
    extras          : QM_ULONG;
    bps             : QM_ULONG;
    sf              : QM_ULONG;
    n               : QM_UINT64;
    i               : QM_UINT64;
    v               : QM_UINT32;
    all_low         : Boolean;
    all_rep         : Boolean;
begin
    FillChar(pl, SizeOf(pl), 0);

    pl.spp := pg.spp;

    (* uniform sample size and format *)
    bps := pg.bps[0];

    k := 1;
    while (k < pg.spp) do
    begin
        if (k < pg.bps_count) then
        begin
            if (pg.bps[k] <> bps) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
                Exit;
            end;
        end;

        Inc(k);
    end;

    if (pg.sfmt_count <> 0) then
        sf := pg.sfmt[0]
    else
        sf := 1;

    k := 1;
    while (k < pg.spp) do
    begin
        if (k < pg.sfmt_count) then
        begin
            if (pg.sfmt[k] <> sf) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
                Exit;
            end;
        end;

        Inc(k);
    end;

    if (sf = 4) then
        sf := 1;

    if (sf <> 1) and (sf <> 2) and (sf <> 3) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
        Exit;
    end;

    if (sf = 3) then
    begin
        if (bps <> 16) and (bps <> 32) and (bps <> 64) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
            Exit;
        end;
    end
    else
    if (bps < 1) or (bps > 64) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
        Exit;
    end;

    pl.bps  := bps;
    pl.sf   := Integer(sf);

    (* photometric interpretation *)
    case pg.photo of
        0, 1 :
            begin
                pl.cls := 0;
                pl.ncolor := 1;
                pl.invert := (pg.photo = 0);

                if (pl.invert) and (sf = 3) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
                    Exit;
                end;
            end;

        2 :
            begin
                pl.cls := 1;
                pl.ncolor := 3;

                if (pg.spp < 3) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
                    Exit;
                end;
            end;

        3 :
            begin
                pl.cls := 2;
                pl.ncolor := 1;

                if (sf <> 1) or (bps > 16) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
                    Exit;
                end;

                if (not pg.has_cmap) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
                    Exit;
                end;

                pl.pal_n := QM_ULONG(1) shl bps;

                if (pg.cmap.count < (QM_UINT64(3) * pl.pal_n)) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
                    Exit;
                end;
            end;

        5 :
            begin
                pl.cls := 3;
                pl.ncolor := 4;

                if (pg.spp < 4) or (sf = 3) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
                    Exit;
                end;

                if (
                        ((pg.inkset <> 0) and (pg.inkset <> 1)) or
                        ((pg.ninks <> 0) and (pg.ninks <> 4))
                    ) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
                    Exit;
                end;
            end;
    else
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;     (* YCbCr, CIELab, ... *)
        Exit;
    end;

    (* alpha: the first extra sample declared as (un)associated alpha *)
    extras := pg.spp - pl.ncolor;
    pl.alpha_k := -1;

    if (pl.cls <> 2) and (extras > 0) then
    begin
        if (pg.has_extra_tag) then
        begin
            k := 0;
            while (k < extras) and (k < pg.extra_n) do
            begin
                if (pg.extra[k] = 1) or (pg.extra[k] = 2) then
                begin
                    pl.alpha_k := QM_SLONG(pl.ncolor + k);
                    pl.premult := (pg.extra[k] = 1);
                    Break;
                end;

                Inc(k);
            end;
        end
        else
        begin
            pl.alpha_k := QM_SLONG(pl.ncolor);
            QM_TIF_Warn(pg, 'ExtraSamples missing (first extra sample taken as alpha)');
        end;
    end;

    pl.alpha := (pl.alpha_k >= 0);
    pl.gray  := (pl.cls = 0);

    (* output sample type *)
    if (sf = 3) then
    begin
        pl.dclass := 2;

        if (bps = 64) then
            pl.dbytes := 8                              (* half -> float, double stays double *)
        else
            pl.dbytes := 4;
    end
    else
    if (pl.cls = 2) then
    begin
        (* ColorMap entries are 16 bit; an 8-bit map is stored in the low byte
           by some writers and as v * 257 by others *)
        n := QM_UINT64(3) * pl.pal_n;
        i := 0;
        all_low := True;
        all_rep := True;

        while (i < n) do
        begin
            v := QM_TIF_Rd16(f, pg.cmap.pos + QM_TIF_SIZE(i) * 2);

            if (v > 255) then
                all_low := False;

            if (v <> ((v shr 8) * 257)) then
                all_rep := False;

            Inc(i);
        end;

        if (all_low) then
        begin
            pl.pal_mode := 0;
            pl.dbytes := 1;
        end
        else
        if (all_rep) then
        begin
            pl.pal_mode := 1;
            pl.dbytes := 1;
        end
        else
        begin
            pl.pal_mode := 2;
            pl.dbytes := 2;
        end;
    end
    else
    if (pl.cls = 3) then
    begin
        if (bps <= 8) then                              (* CMYK: unsigned 8 / 16-bit RGB *)
            pl.dbytes := 1
        else
            pl.dbytes := 2;
    end
    else
    begin
        if (sf = 2) then
            pl.dclass := 1
        else
            pl.dclass := 0;

        if (bps <= 8) then
            pl.dbytes := 1
        else
        if (bps <= 16) then
            pl.dbytes := 2
        else
        if (bps <= 32) then
            pl.dbytes := 4
        else
            pl.dbytes := 8;
    end;

    pl.outfmt := QM_TIF_MakeFormat(pl.dclass, pl.dbytes, pl.gray, pl.alpha);

    Result := QM_OK;
end;

(*===========================================================*)
(* Info                                                      *)
(*===========================================================*)

procedure QM_TIF_FillInfo(
    const f         : QM_TIF_FILE;
    const pg        : QM_TIF_PAGE;
    p_plan          : PQM_TIF_PLAN;     (* QM_NULL when the page is unsupported *)
    page_index      : QM_ULONG;
    page_count      : QM_ULONG;
    var Info        : QMAPPIMGIO_TIF_INFO
    );
begin
    FillChar(Info, SizeOf(Info), 0);

    Info.IsBigEndian    := QM_ToBool(f.be);
    Info.IsBigTIFF      := QM_ToBool(f.big);
    Info.PageIndex      := page_index;
    Info.PageCount      := page_count;

    Info.Width          := pg.width;
    Info.Height         := pg.height;
    Info.NewSubfileType := pg.nsubfile;
    Info.BitsPerSample  := pg.bps[0];
    Info.SamplesPerPixel := pg.spp;

    if (pg.sfmt_count <> 0) then
        Info.SampleFormat := pg.sfmt[0]
    else
        Info.SampleFormat := 1;

    Info.Photometric    := pg.photo;
    Info.Compression    := pg.comp;
    Info.Predictor      := pg.pred;
    Info.PlanarConfig   := pg.planar;
    Info.FillOrder      := pg.fill;
    Info.IsTiled        := QM_ToBool(pg.tiled);
    Info.TileWidth      := pg.tile_w;
    Info.TileHeight     := pg.tile_h;

    if (pg.tiled) then
        Info.RowsPerStrip := 0
    else
    if (pg.rps > pg.height) then
        Info.RowsPerStrip := pg.height
    else
        Info.RowsPerStrip := pg.rps;

    if (pg.has_offsets) then
        Info.ChunkCount := QM_ULONG(pg.offsets.count)
    else
        Info.ChunkCount := 0;

    Info.Orientation    := pg.orient;

    if (p_plan <> QM_NULL) then
    begin
        Info.OutputFormat           := QM_ULONG(p_plan^.outfmt);
        Info.IsGray                 := QM_ToBool(p_plan^.gray);
        Info.HasAlpha               := QM_ToBool(p_plan^.alpha);
        Info.AlphaIsPremultiplied   := QM_ToBool(p_plan^.premult);
        Info.PaletteSize            := p_plan^.pal_n;

        if (pg.spp > p_plan^.ncolor) then
            Info.ExtraSampleCount := pg.spp - p_plan^.ncolor
        else
            Info.ExtraSampleCount := 0;
    end;

    Info.HasResolution  := QM_ToBool(pg.has_res);
    Info.XResolution    := pg.xres;
    Info.YResolution    := pg.yres;
    Info.ResolutionUnit := pg.res_unit;

    if (pg.icc_len <> 0) then
    begin
        Info.HasICCProfile  := QM_TRUE;
        Info.ICCProfileSize := QM_ULONG(pg.icc_len);
    end;

    Move(pg.software, Info.Software, SizeOf(Info.Software));
    Move(pg.descr, Info.ImageDescription, SizeOf(Info.ImageDescription));
end;

(*===========================================================*)
(* Decompressors                                             *)
(*===========================================================*)

(* PackBits: fills exactly out_len bytes. *)
function QM_TIF_PackBitsDecode(
    p_in            : PQM_UINT8;
    n               : QM_TIF_SIZE;
    p_out           : PQM_UINT8;
    out_len         : QM_TIF_SIZE
    ) : QM_RESULT;
var
    i, o            : QM_TIF_SIZE;
    cnt             : QM_TIF_SIZE;
    b               : Integer;
begin
    i := 0;
    o := 0;

    while (o < out_len) and (i < n) do
    begin
        b := QM_SINT8(p_in[i]);
        Inc(i);

        if (b >= 0) then
        begin
            cnt := QM_TIF_SIZE(b) + 1;

            if (cnt > (n - i)) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
                Exit;
            end;

            if (cnt > (out_len - o)) then
                cnt := out_len - o;

            Move((p_in + i)^, (p_out + o)^, cnt);
            Inc(o, cnt);
            Inc(i, QM_TIF_SIZE(b) + 1);
        end
        else
        if (b <> -128) then
        begin
            cnt := QM_TIF_SIZE(1 - b);

            if (i >= n) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
                Exit;
            end;

            if (cnt > (out_len - o)) then
                cnt := out_len - o;

            FillChar((p_out + o)^, cnt, p_in[i]);
            Inc(i);
            Inc(o, cnt);
        end;
    end;

    if (o = out_len) then
        Result := QM_OK
    else
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
end;

(*
    TIFF LZW (MSB first, 9..12 bit codes, clear 256, end 257).  The code
    size grows one code EARLIER than in GIF ("early change").
*)
function QM_TIF_LzwDecode(
    p_in            : PQM_UINT8;
    n               : QM_TIF_SIZE;
    p_out           : PQM_UINT8;
    out_len         : QM_TIF_SIZE
    ) : QM_RESULT;
var
    prefix          : array [0..4095] of QM_UINT16;
    suffix          : array [0..4095] of QM_UINT8;
    stack           : array [0..4096] of QM_UINT8;
    next            : QM_ULONG;
    size            : QM_ULONG;
    first           : QM_ULONG;
    old             : QM_SLONG;
    o, pos          : QM_TIF_SIZE;
    acc             : QM_UINT64;
    bits            : QM_ULONG;
    k               : QM_ULONG;
    code, c, sp     : QM_ULONG;
begin
    next    := 258;
    size    := 9;
    first   := 0;
    old     := -1;
    o       := 0;
    pos     := 0;
    acc     := 0;
    bits    := 0;

    if (n >= 2) and (p_in[0] = 0) and ((p_in[1] and 1) <> 0) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;      (* old-style (LSB) LZW *)
        Exit;
    end;

    for k := 0 to 255 do
    begin
        prefix[k] := 0;
        suffix[k] := QM_UINT8(k);
    end;

    while (o < out_len) do
    begin
        while (bits < size) and (pos < n) do
        begin
            acc := (acc shl 8) or p_in[pos];
            Inc(pos);
            Inc(bits, 8);
        end;

        if (bits < size) then
            Break;

        code := QM_ULONG((acc shr (bits - size)) and ((QM_UINT64(1) shl size) - 1));
        Dec(bits, size);

        if (code = 257) then
            Break;

        if (code = 256) then
        begin
            next := 258;
            size := 9;
            old  := -1;
            Continue;
        end;

        if (old < 0) then
        begin
            if (code >= 256) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
                Exit;
            end;

            p_out[o] := QM_UINT8(code);
            Inc(o);
            old   := QM_SLONG(code);
            first := code;
            Continue;
        end;

        sp := 0;

        if (code = next) and (next < 4096) then
        begin
            stack[sp] := QM_UINT8(first);
            Inc(sp);
            c := QM_ULONG(old);
        end
        else
        if (code >= next) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
            Exit;
        end
        else
            c := code;

        while (c >= 256) do
        begin
            if (sp >= 4096) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
                Exit;
            end;

            stack[sp] := suffix[c];
            Inc(sp);
            c := prefix[c];
        end;

        stack[sp] := QM_UINT8(c);
        Inc(sp);
        first := c;

        while (sp > 0) and (o < out_len) do
        begin
            Dec(sp);
            p_out[o] := stack[sp];
            Inc(o);
        end;

        if (next < 4096) then
        begin
            prefix[next] := QM_UINT16(old);
            suffix[next] := QM_UINT8(first);
            Inc(next);

            if (next = ((QM_ULONG(1) shl size) - 1)) and (size < 12) then
                Inc(size);
        end;

        old := QM_SLONG(code);
    end;

    if (o = out_len) then
        Result := QM_OK
    else
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
end;

(* Adler-32 (the zlib checksum). *)
function QM_TIF_Adler32(
    adler           : QM_UINT32;
    p               : PQM_UINT8;
    n               : QM_TIF_SIZE
    ) : QM_UINT32;
var
    a, b            : QM_UINT32;
    chunk           : QM_TIF_SIZE;
    i               : QM_TIF_SIZE;
begin
    a := adler and $FFFF;
    b := (adler shr 16) and $FFFF;

    while (n > 0) do
    begin
        if (n > 5552) then
            chunk := 5552
        else
            chunk := n;

        i := 0;
        while (i < chunk) do
        begin
            Inc(a, p[i]);
            Inc(b, a);
            Inc(i);
        end;

        a := a mod 65521;
        b := b mod 65521;
        Inc(p, chunk);
        Dec(n, chunk);
    end;

    Result := (b shl 16) or a;
end;

(*===========================================================*)
(* Inflate (zlib decompression)                              *)
(*===========================================================*)

const
    QM_TIF_FAST_BITS    = 10;

type
    QM_TIF_BITS = record
        p                   : PQM_UINT8;
        n                   : QM_TIF_SIZE;
        pos                 : QM_TIF_SIZE;
        buf                 : QM_UINT64;
        cnt                 : QM_ULONG;
        overrun             : Boolean;
    end;

    QM_TIF_HUFF = record
        count               : array [0..15]  of QM_UINT16;
        symbol              : array [0..287] of QM_UINT16;
        fast                : array [0..(1 shl QM_TIF_FAST_BITS) - 1] of QM_UINT16;    (* (length << 9 | symbol), 0 = slow path *)
    end;

    PQM_TIF_HUFF =
    ^QM_TIF_HUFF;

procedure QM_TIF_BitsRefill(
    var b           : QM_TIF_BITS
    );
begin
    while (b.cnt <= 56) do
    begin
        if (b.pos < b.n) then
            b.buf := b.buf or (QM_UINT64(b.p[b.pos]) shl b.cnt);

        Inc(b.pos);             (* count the zeros we invent: see overrun test *)

        Inc(b.cnt, 8);
    end;
end;

function QM_TIF_BitsGet(
    var b           : QM_TIF_BITS;
    n               : QM_ULONG
    ) : QM_UINT32;
begin
    if (n = 0) then
    begin
        Result := 0;
        Exit;
    end;

    if (b.cnt < n) then
        QM_TIF_BitsRefill(b);

    Result := QM_UINT32(b.buf and ((QM_UINT64(1) shl n) - 1));
    b.buf := b.buf shr n;
    Dec(b.cnt, n);
end;

(* Builds the canonical code.  Returns 0 when complete, > 0 incomplete,
   < 0 over-subscribed. *)
function QM_TIF_HuffBuild(
    var h           : QM_TIF_HUFF;
    p_length        : PQM_UINT8;
    n               : QM_ULONG
    ) : Integer;
var
    offs            : array [0..15] of QM_UINT16;
    next_code       : array [0..15] of QM_UINT16;
    k               : QM_ULONG;
    left            : Integer;
    code            : QM_UINT32;
    len             : QM_ULONG;
    c               : QM_UINT32;
    rev             : QM_UINT32;
    t               : QM_UINT32;
    j               : QM_ULONG;
begin
    left := 1;
    code := 0;

    FillChar(h, SizeOf(h), 0);

    k := 0;
    while (k < n) do
    begin
        Inc(h.count[p_length[k]]);
        Inc(k);
    end;

    if (h.count[0] = n) then
    begin
        Result := 0;
        Exit;
    end;

    for k := 1 to 15 do
    begin
        left := left * 2;
        Dec(left, h.count[k]);

        if (left < 0) then
        begin
            Result := left;
            Exit;
        end;
    end;

    offs[1] := 0;

    for k := 1 to 14 do
        offs[k + 1] := QM_UINT16(offs[k] + h.count[k]);

    k := 0;
    while (k < n) do
    begin
        if (p_length[k] <> 0) then
        begin
            h.symbol[offs[p_length[k]]] := QM_UINT16(k);
            Inc(offs[p_length[k]]);
        end;

        Inc(k);
    end;

    (* fast table: canonical codes, bit-reversed for the LSB-first stream *)
    for k := 1 to 15 do
    begin
        if (k > 1) then
            code := (code + h.count[k - 1]) shl 1
        else
            code := code shl 1;

        next_code[k] := QM_UINT16(code);
    end;

    k := 0;
    while (k < n) do
    begin
        len := p_length[k];

        if (len <> 0) then
        begin
            c := next_code[len];
            Inc(next_code[len]);

            if (len <= QM_TIF_FAST_BITS) then
            begin
                rev := 0;

                for j := 0 to len - 1 do
                    if ((c and (QM_UINT32(1) shl j)) <> 0) then
                        rev := rev or (QM_UINT32(1) shl (len - 1 - j));

                t := rev;
                while (t < (QM_UINT32(1) shl QM_TIF_FAST_BITS)) do
                begin
                    h.fast[t] := QM_UINT16((len shl 9) or k);
                    Inc(t, QM_UINT32(1) shl len);
                end;
            end;
        end;

        Inc(k);
    end;

    Result := left;
end;

(* Decodes one symbol; -1 on an invalid code. *)
function QM_TIF_HuffDecode(
    var b           : QM_TIF_BITS;
    const h         : QM_TIF_HUFF
    ) : Integer;
var
    code            : QM_UINT32;
    first           : QM_UINT32;
    index           : QM_UINT32;
    len             : QM_ULONG;
    f               : QM_UINT16;
    l               : QM_ULONG;
    count           : QM_UINT32;
begin
    code    := 0;
    first   := 0;
    index   := 0;

    if (b.cnt < 16) then
        QM_TIF_BitsRefill(b);

    f := h.fast[Integer(b.buf and ((QM_UINT32(1) shl QM_TIF_FAST_BITS) - 1))];

    if (f <> 0) then
    begin
        l := f shr 9;

        b.buf := b.buf shr l;
        Dec(b.cnt, l);

        Result := f and 511;
        Exit;
    end;

    for len := 1 to 15 do
    begin
        count := h.count[len];

        code := code or QM_UINT32(b.buf and 1);
        b.buf := b.buf shr 1;
        Dec(b.cnt, 1);

        if (code < (first + count)) then
        begin
            Result := h.symbol[index + (code - first)];
            Exit;
        end;

        Inc(index, count);
        Inc(first, count);
        first := first shl 1;
        code  := code shl 1;
    end;

    Result := -1;
end;

const
    QM_TIF_LEN_BASE : array [0..28] of QM_UINT16 =
        (3,4,5,6,7,8,9,10,11,13,15,17,19,23,27,31,35,43,51,59,67,83,99,115,131,163,195,227,258);
    QM_TIF_LEN_EXTRA : array [0..28] of QM_UINT16 =
        (0,0,0,0,0,0,0,0,1,1,1,1,2,2,2,2,3,3,3,3,4,4,4,4,5,5,5,5,0);
    QM_TIF_DIST_BASE : array [0..29] of QM_UINT16 =
        (1,2,3,4,5,7,9,13,17,25,33,49,65,97,129,193,257,385,513,769,1025,1537,2049,3073,4097,6145,8193,12289,16385,24577);
    QM_TIF_DIST_EXTRA : array [0..29] of QM_UINT16 =
        (0,0,0,0,1,1,2,2,3,3,4,4,5,5,6,6,7,7,8,8,9,9,10,10,11,11,12,12,13,13);

(* One compressed block body.  Returns 0 or an error code. *)
function QM_TIF_InflateCodes(
    var b           : QM_TIF_BITS;
    p_out           : PQM_UINT8;
    out_len         : QM_TIF_SIZE;
    var o           : QM_TIF_SIZE;
    const lit       : QM_TIF_HUFF;
    const dist      : QM_TIF_HUFF
    ) : Integer;
var
    sym             : Integer;
    ds              : Integer;
    len             : QM_ULONG;
    d               : QM_ULONG;
begin
    while (True) do
    begin
        sym := QM_TIF_HuffDecode(b, lit);

        if (sym < 0) then
        begin
            Result := 1;
            Exit;
        end;

        if (sym < 256) then
        begin
            if (o >= out_len) then
            begin
                Result := 0;            (* more data than expected: ignore *)
                Exit;
            end;

            p_out[o] := QM_UINT8(sym);
            Inc(o);
        end
        else
        if (sym = 256) then
            Break
        else
        begin
            Dec(sym, 257);

            if (sym >= 29) then
            begin
                Result := 1;
                Exit;
            end;

            len := QM_TIF_LEN_BASE[sym] + QM_TIF_BitsGet(b, QM_TIF_LEN_EXTRA[sym]);

            ds := QM_TIF_HuffDecode(b, dist);

            if (ds < 0) or (ds >= 30) then
            begin
                Result := 1;
                Exit;
            end;

            d := QM_TIF_DIST_BASE[ds] + QM_TIF_BitsGet(b, QM_TIF_DIST_EXTRA[ds]);

            if (d > o) then
            begin
                Result := 1;
                Exit;
            end;

            while (len > 0) and (o < out_len) do
            begin
                p_out[o] := p_out[o - d];
                Inc(o);
                Dec(len);
            end;

            if (o >= out_len) and (len > 0) then
            begin
                Result := 0;
                Exit;
            end;
        end;

        if (b.pos > (b.n + 8)) then
        begin
            Result := 1;                (* ran far past the end of the data *)
            Exit;
        end;
    end;

    Result := 0;
end;

(* The block loop of the inflate.  p_lit points to two QM_TIF_HUFF
   (literal / length and distance).  Every error simply exits with
   ERROR_INVALID_FILE. *)
function QM_TIF_InflateRun(
    p_in            : PQM_UINT8;
    n               : QM_TIF_SIZE;
    p_out           : PQM_UINT8;
    out_len         : QM_TIF_SIZE;
    p_lit           : PQM_TIF_HUFF
    ) : QM_RESULT;
const
    order : array [0..18] of QM_UINT8 =
        (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15);
var
    b               : QM_TIF_BITS;
    o               : QM_TIF_SIZE;
    last            : Integer;
    btype           : Integer;
    p_dist          : PQM_TIF_HUFF;
    p_cl            : PQM_TIF_HUFF;
    lens            : array [0..319] of QM_UINT8;
    len, nlen       : QM_ULONG;
    ndist, ncode    : QM_ULONG;
    idx, k, rep     : QM_ULONG;
    c               : QM_ULONG;
    bytes_pos       : QM_TIF_SIZE;
    sym             : Integer;
    prev            : QM_UINT8;
    used            : QM_TIF_SIZE;
    q               : PQM_UINT8;
    want            : QM_UINT32;
begin
    Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;

    FillChar(b, SizeOf(b), 0);
    b.p     := p_in;
    b.n     := n;
    b.pos   := 2;

    o       := 0;
    p_dist  := p_lit + 1;

    repeat
        last    := Integer(QM_TIF_BitsGet(b, 1));
        btype   := Integer(QM_TIF_BitsGet(b, 2));

        if (btype = 0) then
        begin
            (* back to a byte boundary, return the unused whole bytes *)
            b.buf := b.buf shr (b.cnt and 7);
            Dec(b.cnt, b.cnt and 7);

            len  := QM_TIF_BitsGet(b, 16);
            nlen := QM_TIF_BitsGet(b, 16);

            if ((len xor $FFFF) <> nlen) then
                Exit;

            (* the bit buffer may hold bytes read ahead: drain it first *)
            while (len > 0) and (b.cnt >= 8) do
            begin
                if (o < out_len) then
                begin
                    p_out[o] := QM_UINT8(b.buf and 255);
                    Inc(o);
                end;

                b.buf := b.buf shr 8;
                Dec(b.cnt, 8);
                Dec(len);
            end;

            if (len > 0) then
            begin
                (* b.cnt is 0 here: continue from the byte position *)
                bytes_pos := b.pos;

                if (bytes_pos > b.n) or (len > (b.n - bytes_pos)) then
                    Exit;

                c := len;

                if (c > (out_len - o)) then
                    c := QM_ULONG(out_len - o);

                Move((p_in + bytes_pos)^, (p_out + o)^, c);
                Inc(o, c);

                Inc(b.pos, len);
            end;
        end
        else
        if (btype = 1) then
        begin
            for k := 0 to 143 do lens[k] := 8;
            for k := 144 to 255 do lens[k] := 9;
            for k := 256 to 279 do lens[k] := 7;
            for k := 280 to 287 do lens[k] := 8;

            QM_TIF_HuffBuild(p_lit^, @lens[0], 288);

            for k := 0 to 29 do lens[k] := 5;

            QM_TIF_HuffBuild(p_dist^, @lens[0], 30);

            if (QM_TIF_InflateCodes(b, p_out, out_len, o, p_lit^, p_dist^) <> 0) then
                Exit;
        end
        else
        if (btype = 2) then
        begin
            nlen    := QM_TIF_BitsGet(b, 5) + 257;
            ndist   := QM_TIF_BitsGet(b, 5) + 1;
            ncode   := QM_TIF_BitsGet(b, 4) + 4;
            idx     := 0;
            p_cl    := p_dist;          (* temporary use *)

            if (nlen > 286) or (ndist > 30) then
                Exit;

            for k := 0 to 18 do
            begin
                if (k < ncode) then
                    lens[order[k]] := QM_UINT8(QM_TIF_BitsGet(b, 3))
                else
                    lens[order[k]] := 0;
            end;

            if (QM_TIF_HuffBuild(p_cl^, @lens[0], 19) <> 0) then
                Exit;

            while (idx < (nlen + ndist)) do
            begin
                sym := QM_TIF_HuffDecode(b, p_cl^);

                if (sym < 0) then
                    Exit;

                if (sym < 16) then
                begin
                    lens[idx] := QM_UINT8(sym);
                    Inc(idx);
                end
                else
                begin
                    prev := 0;

                    if (sym = 16) then
                    begin
                        if (idx = 0) then
                            Exit;

                        prev := lens[idx - 1];
                        rep  := 3 + QM_TIF_BitsGet(b, 2);
                    end
                    else
                    if (sym = 17) then
                        rep := 3 + QM_TIF_BitsGet(b, 3)
                    else
                        rep := 11 + QM_TIF_BitsGet(b, 7);

                    if ((idx + rep) > (nlen + ndist)) then
                        Exit;

                    while (rep > 0) do
                    begin
                        lens[idx] := prev;
                        Inc(idx);
                        Dec(rep);
                    end;
                end;
            end;

            if (lens[256] = 0) then
                Exit;

            if (QM_TIF_HuffBuild(p_lit^, @lens[0], nlen) < 0) then
                Exit;

            (* over-subscribed distance codes are an error; incomplete ones are
               tolerated (zlib accepts them, e.g. a single distance code) *)
            if (QM_TIF_HuffBuild(p_dist^, @lens[nlen], ndist) < 0) then
                Exit;

            if (QM_TIF_InflateCodes(b, p_out, out_len, o, p_lit^, p_dist^) <> 0) then
                Exit;
        end
        else
            Exit;

        if (b.pos > (b.n + 8)) then
            Exit;

        if (o >= out_len) and (last = 0) then
        begin
            (* all the output we need: the rest is not read *)
            Result := QM_OK;
            Exit;
        end;
    until (last <> 0);

    if (o = out_len) then
    begin
        (* adler-32 follows the last block *)
        used := b.pos - (b.cnt div 8);

        Result := QM_OK;

        if (used <= b.n) and ((b.n - used) >= 4) then
        begin
            q := p_in + used;
            want := (QM_UINT32(q[0]) shl 24) or (QM_UINT32(q[1]) shl 16) or
                    (QM_UINT32(q[2]) shl 8)  or  QM_UINT32(q[3]);

            if (QM_TIF_Adler32(1, p_out, out_len) <> want) then
                Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        end;
    end;
end;

function QM_TIF_InflateDecode(
    p_in            : PQM_UINT8;
    n               : QM_TIF_SIZE;
    p_out           : PQM_UINT8;
    out_len         : QM_TIF_SIZE
    ) : QM_RESULT;
var
    p_lit           : PQM_TIF_HUFF;
begin
    if (n < 6) or ((p_in[0] and 15) <> 8) or
       ((((QM_ULONG(p_in[0]) shl 8) or p_in[1]) mod 31) <> 0) or
       ((p_in[1] and $20) <> 0) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    try
        p_lit := AllocMem(SizeOf(QM_TIF_HUFF) * 2);
    except
        Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
        Exit;
    end;

    try
        Result := QM_TIF_InflateRun(p_in, n, p_out, out_len, p_lit);
    finally
        FreeMem(p_lit);
    end;
end;

function QM_TIF_ZDecode(
    p_in            : PQM_UINT8;
    n               : QM_TIF_SIZE;
    p_out           : PQM_UINT8;
    out_len         : QM_TIF_SIZE
    ) : QM_RESULT;
begin
    Result := QM_TIF_InflateDecode(p_in, n, p_out, out_len);
end;

(*===========================================================*)
(* Sample conversion                                         *)
(*===========================================================*)

(* Sample number `index` of a row (bit-packed / multi-byte as stored), 1..64 bits. *)
function QM_TIF_GetSample(
    p_row           : PQM_UINT8;
    index           : QM_UINT64;
    bps             : QM_ULONG;
    be              : Boolean
    ) : QM_UINT64;
var
    nb              : QM_ULONG;
    q               : PQM_UINT8;
    k               : QM_ULONG;
    bit             : QM_UINT64;
    left            : QM_ULONG;
    in_byte         : QM_ULONG;
    take            : QM_ULONG;
    byte_           : QM_UINT32;
    part            : QM_UINT32;
begin
    Result := 0;

    if ((bps and 7) = 0) then
    begin
        nb := bps div 8;
        q  := p_row + (QM_TIF_SIZE(index) * nb);

        if (be) then
        begin
            for k := 0 to nb - 1 do
                Result := (Result shl 8) or q[k];
        end
        else
        begin
            k := nb;
            while (k > 0) do
            begin
                Result := (Result shl 8) or q[k - 1];
                Dec(k);
            end;
        end;
    end
    else
    begin
        (* bit-packed, most significant bit first *)
        bit  := index * bps;
        left := bps;

        while (left > 0) do
        begin
            in_byte := 8 - QM_ULONG(bit and 7);

            if (left < in_byte) then
                take := left
            else
                take := in_byte;

            byte_ := p_row[QM_TIF_SIZE(bit shr 3)];
            part  := (byte_ shr (in_byte - take)) and ((QM_UINT32(1) shl take) - 1);

            Result := (Result shl take) or part;
            Inc(bit, take);
            Dec(left, take);
        end;
    end;
end;

(* Writes sample number `index` (the low bps bits of v) into a row: whole
   bytes in the given byte order, or bit-packed most significant bit first
   (then the row must have been zeroed). *)
procedure QM_TIF_PutSample(
    p_row           : PQM_UINT8;
    index           : QM_UINT64;
    bps             : QM_ULONG;
    be              : Boolean;
    v               : QM_UINT64
    );
var
    nb              : QM_ULONG;
    q               : PQM_UINT8;
    k               : QM_ULONG;
    bit             : QM_UINT64;
    left            : QM_ULONG;
    room, take      : QM_ULONG;
    part            : QM_UINT32;
begin
    if ((bps and 7) = 0) then
    begin
        nb := bps div 8;
        q  := p_row + (QM_TIF_SIZE(index) * nb);

        if (be) then
        begin
            for k := 0 to nb - 1 do
                q[k] := QM_UINT8(v shr (8 * (nb - 1 - k)));
        end
        else
        begin
            for k := 0 to nb - 1 do
                q[k] := QM_UINT8(v shr (8 * k));
        end;
    end
    else
    begin
        bit  := index * bps;
        left := bps;

        while (left > 0) do
        begin
            room := 8 - QM_ULONG(bit and 7);

            if (left < room) then
                take := left
            else
                take := room;

            part := QM_UINT32((v shr (left - take)) and ((QM_UINT64(1) shl take) - 1));

            p_row[QM_TIF_SIZE(bit shr 3)] :=
                p_row[QM_TIF_SIZE(bit shr 3)] or QM_UINT8(part shl (room - take));

            Inc(bit, take);
            Dec(left, take);
        end;
    end;
end;

(* The conversions below work on the BITS of the float, never on a float
   value, so NaN / Inf / overflow can not raise a floating-point exception. *)
function QM_TIF_HalfToFloatBits(
    h               : QM_UINT32
    ) : QM_UINT32;
var
    sign            : QM_UINT32;
    exp             : QM_UINT32;
    man             : QM_UINT32;
    e               : QM_UINT32;
    m               : QM_UINT32;
begin
    sign    := (h shr 15) and 1;
    exp     := (h shr 10) and 31;
    man     := h and 1023;

    if (exp = 0) then
    begin
        if (man = 0) then
            Result := sign shl 31
        else
        begin
            (* subnormal half -> normal float *)
            e := 127 - 15 + 1;
            m := man;

            while ((m and 1024) = 0) do
            begin
                m := m shl 1;
                Dec(e);
            end;

            m := m and 1023;
            Result := (sign shl 31) or (e shl 23) or (m shl 13);
        end;
    end
    else
    if (exp = 31) then
        Result := (sign shl 31) or $7F800000 or (man shl 13)
    else
        Result := (sign shl 31) or ((exp + 127 - 15) shl 23) or (man shl 13);
end;

(* Float bits -> half bits, round to nearest even. *)
function QM_TIF_FloatToHalfBits(
    x               : QM_UINT32
    ) : QM_UINT32;
var
    sign            : QM_UINT32;
    e               : QM_UINT32;
    m               : QM_UINT32;
    exp             : Integer;
    half            : QM_UINT32;
    shift           : QM_UINT32;
    rem_            : QM_UINT32;
    halfway         : QM_UINT32;
begin
    sign    := (x shr 16) and $8000;
    e       := (x shr 23) and $FF;
    m       := x and $7FFFFF;

    if (e = 255) then                                   (* Inf / NaN (NaN stays a NaN) *)
    begin
        if (m <> 0) then
            Result := sign or $7C00 or $200 or (m shr 13)
        else
            Result := sign or $7C00;

        Exit;
    end;

    exp := Integer(e) - 127 + 15;

    if (exp >= 31) then                                 (* too large: Inf *)
    begin
        Result := sign or $7C00;
        Exit;
    end;

    if (exp <= 0) then
    begin
        if (exp < -10) then                             (* too small: zero *)
        begin
            Result := sign;
            Exit;
        end;

        m       := m or $800000;
        shift   := QM_UINT32(14 - exp);
        half    := m shr shift;
        rem_    := m and ((QM_UINT32(1) shl shift) - 1);
        halfway := QM_UINT32(1) shl (shift - 1);

        if (rem_ > halfway) or ((rem_ = halfway) and ((half and 1) <> 0)) then
            Inc(half);                                  (* may become the smallest normal number *)

        Result := sign or half;
        Exit;
    end;

    half := (QM_UINT32(exp) shl 10) or (m shr 13);

    if ((m and $1FFF) > $1000) or (((m and $1FFF) = $1000) and ((half and 1) <> 0)) then
        Inc(half);                                      (* a carry into the exponent is right *)

    Result := sign or half;
end;

(* Float bits -> double bits (exact). *)
function QM_TIF_FloatToDoubleBits(
    x               : QM_UINT32
    ) : QM_UINT64;
var
    sign            : QM_UINT64;
    e               : QM_UINT32;
    m               : QM_UINT64;
    p               : Integer;
begin
    sign    := QM_UINT64(x shr 31) shl 63;
    e       := (x shr 23) and $FF;
    m       := QM_UINT64(x and $7FFFFF);

    if (e = 255) then                                   (* Inf / NaN *)
        Result := sign or (QM_UINT64($7FF) shl 52) or (m shl 29)
    else
    if (e = 0) then
    begin
        if (m = 0) then
            Result := sign
        else
        begin
            (* subnormal float -> normal double *)
            p := 22;

            while (((m shr p) and 1) = 0) do
                Dec(p);

            Result := sign or (QM_UINT64(p - 149 + 1023) shl 52) or
                      ((m shl (52 - p)) and QM_UINT64($000FFFFFFFFFFFFF));
        end;
    end
    else
        Result := sign or (QM_UINT64(Integer(e) - 127 + 1023) shl 52) or (m shl 29);
end;

(* IEEE double bits -> IEEE float bits (round to nearest even). *)
function QM_TIF_DoubleToFloatBits(
    v               : QM_UINT64
    ) : QM_UINT32;
var
    sign            : QM_UINT32;
    exp             : Integer;
    man             : QM_UINT64;
    e               : Integer;
    m               : QM_UINT32;
    rem_, half      : QM_UINT64;
    full            : QM_UINT64;
    shift           : Integer;
begin
    sign    := QM_UINT32(v shr 63) shl 31;
    exp     := Integer((v shr 52) and $7FF);
    man     := v and QM_UINT64($000FFFFFFFFFFFFF);

    if (exp = $7FF) then
    begin
        if (man = 0) then
            Result := sign or $7F800000
        else
            Result := sign or $7FC00000 or QM_UINT32(man shr 29);   (* quiet NaN *)
        Exit;
    end;

    e := exp - 1023 + 127;

    if (e >= 255) then
        Result := sign or $7F800000                                 (* overflow -> Inf *)
    else
    if (e <= 0) then
    begin
        (* subnormal float or zero *)
        if (exp = 0) then
            full := 0                                               (* zero / double subnormal *)
        else
            full := man or (QM_UINT64(1) shl 52);

        shift := 29 + 1 - e;

        if (full = 0) or (shift > 53) then
            Result := sign
        else
        begin
            m     := QM_UINT32(full shr shift);
            rem_  := full and ((QM_UINT64(1) shl shift) - 1);
            half  := QM_UINT64(1) shl (shift - 1);

            if (rem_ > half) or ((rem_ = half) and ((m and 1) <> 0)) then
                Inc(m);

            Result := sign or m;
        end;
    end
    else
    begin
        m     := QM_UINT32(man shr 29);
        rem_  := man and $1FFFFFFF;
        half  := $10000000;

        if (rem_ > half) or ((rem_ = half) and ((m and 1) <> 0)) then
            Inc(m);

        Result := sign or ((QM_UINT32(e) shl 23) + m);
    end;
end;

(* The bits of one floating-point sample of a row (16, 32 or 64 bit) as a 32-bit float. *)
function QM_TIF_GetFloatBits(
    p_row           : PQM_UINT8;
    index           : QM_UINT64;
    bps             : QM_ULONG;
    be              : Boolean
    ) : QM_UINT32;
begin
    if (bps = 16) then
        Result := QM_TIF_HalfToFloatBits(QM_UINT32(QM_TIF_GetSample(p_row, index, 16, be)))
    else
    if (bps = 32) then
        Result := QM_UINT32(QM_TIF_GetSample(p_row, index, 32, be))
    else
        Result := QM_TIF_DoubleToFloatBits(QM_TIF_GetSample(p_row, index, 64, be));
end;

type
    QM_TIF_CONV = record
        bps                 : QM_ULONG;     (* bits of a sample in the file *)
        sf                  : Integer;      (* 1 unsigned, 2 signed, 3 float *)
        val_kind            : Integer;      (* 0: integer (rescaled), 2: float, 3: raw index *)
        invert              : Boolean;
        dst_elem            : Integer;      (* bytes of one destination sample: 1, 2, 4 or 8 *)
        dom_bits            : QM_ULONG;     (* integer: bits of the output domain (8, 16, 32 or 64) *)
        dst_signed          : Boolean;      (* integer: the output samples are signed *)
        p_lut               : PQM_UINT16;   (* bps <= 16 and dst_elem <= 2: sample -> output value *)
        cspp                : QM_ULONG;     (* samples per pixel in a chunk row *)
        och                 : QM_ULONG;     (* destination samples per pixel *)
        slot                : array [0..QM_TIF_MAX_EXTRA - 1] of QM_SLONG;     (* chunk sample -> destination slot or -1 *)
        identity            : Boolean;      (* slot[k] == k for all k < cspp and och == cspp *)
    end;

(* Converts one integer sample (already read) to the output domain; the
   result is the bit pattern of the output sample (dom_bits bits). *)
function QM_TIF_IntValue(
    const c         : QM_TIF_CONV;
    v               : QM_UINT64
    ) : QM_UINT64;
var
    maxv            : QM_UINT64;
    maxd            : QM_UINT64;
begin
    maxv := QM_TIF_BitMask(c.bps);
    maxd := QM_TIF_BitMask(c.dom_bits);

    if (c.invert) then
        v := maxv - v;

    if (c.sf = 2) then
    begin
        if (c.dst_signed) then
        begin
            Result := QM_TIF_SignedRescale(v, c.bps, c.dom_bits);
            Exit;
        end;

        v := v xor (QM_UINT64(1) shl (c.bps - 1));      (* biased to unsigned *)
    end;

    Result := QM_TIF_Rescale(v, maxv, maxd);
end;

function QM_TIF_BuildLut(
    var c           : QM_TIF_CONV
    ) : QM_RESULT;
var
    n, v            : QM_UINT32;
begin
    c.p_lut := QM_NULL;

    if (c.val_kind <> 0) or (c.bps > 16) or (c.dst_elem > 2) then
    begin
        Result := QM_OK;
        Exit;
    end;

    n := QM_UINT32(1) shl c.bps;

    try
        c.p_lut := GetMemory(QM_TIF_SIZE(n) * SizeOf(QM_UINT16));
    except
        c.p_lut := QM_NULL;
    end;

    if (c.p_lut = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
        Exit;
    end;

    v := 0;
    while (v < n) do
    begin
        c.p_lut[v] := QM_UINT16(QM_TIF_IntValue(c, v));
        Inc(v);
    end;

    Result := QM_OK;
end;

(* Converts n pixels of a chunk row to the destination. *)
procedure QM_TIF_ConvertRow(
    const c         : QM_TIF_CONV;
    p_src           : PQM_UINT8;
    be              : Boolean;
    n               : QM_ULONG;
    p_dst           : PQM_UINT8
    );
var
    x, k            : QM_ULONG;
    s               : QM_SLONG;
    q               : PQM_UINT8;
    index           : QM_UINT64;
    v               : QM_UINT64;
    w16             : QM_UINT16;
    w32             : QM_UINT32;
    bits32          : QM_UINT32;
    bits64          : QM_UINT64;
    cnt, i          : QM_TIF_SIZE;
    es, b           : QM_ULONG;
    same            : Boolean;
begin
    (* fast paths: plain copies (only the byte order may differ) *)
    if (c.identity) and (c.val_kind <> 3) and (not c.invert) then
    begin
        es := QM_ULONG(c.dst_elem);

        if (c.val_kind = 2) then
            same := (c.bps = es * 8)                    (* float -> F32, double -> F64 *)
        else
            same := (c.bps = es * 8) and (c.dom_bits = c.bps) and
                    ((c.sf = 2) = c.dst_signed);

        if (same) then
        begin
            cnt := QM_TIF_SIZE(n) * c.cspp;

            if (es = 1) or (be <> QM_TIF_IsLittleEndian) then
                Move(p_src^, p_dst^, cnt * es)          (* file order == host order *)
            else
            begin
                i := 0;
                while (i < cnt) do
                begin
                    b := 0;
                    while (b < es) do
                    begin
                        p_dst[es * i + b] := p_src[es * i + (es - 1 - b)];
                        Inc(b);
                    end;

                    Inc(i);
                end;
            end;

            Exit;
        end;
    end;

    x := 0;
    while (x < n) do
    begin
        k := 0;
        while (k < c.cspp) do
        begin
            s := c.slot[k];

            if (s >= 0) then
            begin
                index := QM_UINT64(x) * c.cspp + k;

                q := p_dst + ((QM_TIF_SIZE(x) * c.och + QM_TIF_SIZE(s)) * QM_TIF_SIZE(c.dst_elem));

                if (c.val_kind = 2) then
                begin
                    if (c.dst_elem = 8) then
                    begin
                        bits64 := QM_TIF_GetSample(p_src, index, 64, be);

                        Move(bits64, q^, 8);
                    end
                    else
                    begin
                        bits32 := QM_TIF_GetFloatBits(p_src, index, c.bps, be);

                        Move(bits32, q^, 4);
                    end;
                end
                else
                begin
                    v := QM_TIF_GetSample(p_src, index, c.bps, be);

                    if (c.val_kind <> 3) then
                    begin
                        if (c.p_lut <> QM_NULL) then
                            v := c.p_lut[QM_TIF_SIZE(v)]
                        else
                            v := QM_TIF_IntValue(c, v);
                    end;

                    case c.dst_elem of
                        1 :
                            q^ := QM_UINT8(v);

                        2 :
                            begin
                                w16 := QM_UINT16(v);

                                Move(w16, q^, 2);
                            end;

                        4 :
                            begin
                                w32 := QM_UINT32(v);

                                Move(w32, q^, 4);
                            end;
                    else
                        Move(v, q^, 8);
                    end;
                end;
            end;

            Inc(k);
        end;

        Inc(x);
    end;
end;

(*===========================================================*)
(* Predictors                                                *)
(*===========================================================*)

(* Horizontal differencing (predictor 2) of a row of n pixels. *)
procedure QM_TIF_UndoPredictor2(
    p_row           : PQM_UINT8;
    n               : QM_ULONG;
    cspp            : QM_ULONG;
    bps             : QM_ULONG;
    be              : Boolean
    );
var
    count           : QM_UINT64;
    i               : QM_UINT64;
    mask            : QM_UINT64;
    a, b            : QM_UINT64;
begin
    count := QM_UINT64(n) * cspp;

    if (bps = 8) then
    begin
        i := cspp;
        while (i < count) do
        begin
            p_row[i] := QM_UINT8(p_row[i] + p_row[i - cspp]);
            Inc(i);
        end;
    end
    else
    begin
        mask := QM_TIF_BitMask(bps);

        i := cspp;
        while (i < count) do
        begin
            a := QM_TIF_GetSample(p_row, i, bps, be);
            b := QM_TIF_GetSample(p_row, i - cspp, bps, be);

            QM_TIF_PutSample(p_row, i, bps, be, (a + b) and mask);
            Inc(i);
        end;
    end;
end;

(* Floating-point predictor (3): bytes of every sample were split into planes,
   most significant first, and differenced.  The row becomes big-endian samples. *)
function QM_TIF_UndoPredictor3(
    p_row           : PQM_UINT8;
    p_tmp           : PQM_UINT8;        (* at least the row size *)
    n               : QM_ULONG;
    cspp            : QM_ULONG;
    bps             : QM_ULONG
    ) : QM_RESULT;
var
    nb              : QM_TIF_SIZE;
    wc              : QM_TIF_SIZE;      (* samples *)
    cc              : QM_TIF_SIZE;
    i, s            : QM_TIF_SIZE;
    b               : QM_ULONG;
begin
    nb := bps div 8;
    wc := QM_TIF_SIZE(n) * cspp;
    cc := wc * nb;

    i := cspp;
    while (i < cc) do
    begin
        p_row[i] := QM_UINT8(p_row[i] + p_row[i - cspp]);
        Inc(i);
    end;

    Move(p_row^, p_tmp^, cc);

    s := 0;
    while (s < wc) do
    begin
        b := 0;
        while (b < nb) do
        begin
            p_row[s * nb + b] := p_tmp[b * wc + s];
            Inc(b);
        end;

        Inc(s);
    end;

    Result := QM_OK;
end;

(*===========================================================*)
(* Load                                                      *)
(*===========================================================*)

(* Allocation that returns QM_NULL instead of raising (size 0 -> 1 byte). *)
function QM_TIF_Alloc(
    size            : QM_TIF_SIZE;
    zero            : Boolean
    ) : Pointer;
begin
    if (size = 0) then
        size := 1;

    try
        if (zero) then
            Result := AllocMem(size)
        else
            GetMem(Result, size);
    except
        Result := QM_NULL;
    end;
end;

function QM_TIF_RowBytes(
    width           : QM_ULONG;
    cspp            : QM_ULONG;
    bps             : QM_ULONG
    ) : QM_TIF_SIZE;
begin
    Result := QM_TIF_SIZE((QM_UINT64(width) * cspp * bps + 7) div 8);
end;

var
    QM_TIF_BitRevTable  : array [0..255] of QM_UINT8;
    QM_TIF_BitRevReady  : Boolean = False;

function QM_TIF_BitReverseTable : PQM_UINT8;
var
    i, k            : Integer;
    r, v            : QM_UINT8;
begin
    if (not QM_TIF_BitRevReady) then
    begin
        for i := 0 to 255 do
        begin
            r := 0;
            v := QM_UINT8(i);

            for k := 0 to 7 do
            begin
                r := QM_UINT8((r shl 1) or (v and 1));
                v := v shr 1;
            end;

            QM_TIF_BitRevTable[i] := r;
        end;

        QM_TIF_BitRevReady := True;
    end;

    Result := @QM_TIF_BitRevTable[0];
end;

function QM_TIF_Decompress(
    comp            : QM_ULONG;
    p_in            : PQM_UINT8;
    n               : QM_TIF_SIZE;
    p_out           : PQM_UINT8;
    out_len         : QM_TIF_SIZE
    ) : QM_RESULT;
begin
    case comp of
        1 :
            begin
                if (n < out_len) then
                    Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE
                else
                begin
                    Move(p_in^, p_out^, out_len);
                    Result := QM_OK;
                end;
            end;

        5 :
            Result := QM_TIF_LzwDecode(p_in, n, p_out, out_len);

        8, 32946 :
            Result := QM_TIF_ZDecode(p_in, n, p_out, out_len);

        32773 :
            Result := QM_TIF_PackBitsDecode(p_in, n, p_out, out_len);
    else
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
    end;
end;

(*
    Checks the chunk tables against the file BEFORE any big allocation:
    the tables must exist, every chunk must lie inside the file, and the
    data must be large enough for the announced image (uncompressed) or not
    absurdly small for it (compressed: the best ratios are about 1032:1).
*)
function QM_TIF_Precheck(
    const f         : QM_TIF_FILE;
    const pg        : QM_TIF_PAGE;
    const pl        : QM_TIF_PLAN
    ) : QM_RESULT;
var
    W, H            : QM_ULONG;
    planar          : Boolean;
    planes          : QM_ULONG;
    cspp            : QM_ULONG;
    n_chunks        : QM_UINT64;
    c               : QM_UINT64;
    total_comp      : QM_UINT64;
    total_raw       : QM_UINT64;
    bound           : QM_UINT64;
    per_plane       : QM_UINT64;
    tw, th          : QM_UINT64;
    rps             : QM_UINT64;
    off, cnt        : QM_UINT64;
begin
    W := pg.width;
    H := pg.height;

    planar := (pg.planar = 2) and (pg.spp > 1);

    if (planar) then
    begin
        planes  := pg.spp;
        cspp    := 1;
    end
    else
    begin
        planes  := 1;
        cspp    := pg.spp;
    end;

    total_comp := 0;

    if (pg.comp <> 1) and (pg.comp <> 5) and (pg.comp <> 8) and
       (pg.comp <> 32946) and (pg.comp <> 32773) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
        Exit;
    end;

    if (pg.tiled) then
    begin
        tw := pg.tile_w;
        th := pg.tile_h;

        if (tw = 0) or (th = 0) or (tw > $7FFFFFFF) or (th > $7FFFFFFF) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
            Exit;
        end;

        per_plane := ((QM_UINT64(W) + tw - 1) div tw) * ((QM_UINT64(H) + th - 1) div th);

        (* every tile is stored whole (padded to the tile size) *)
        total_raw := per_plane * planes *
            QM_UINT64(QM_TIF_RowBytes(QM_ULONG(tw), cspp, pl.bps)) * th;
    end
    else
    begin
        if (pg.rps = 0) or (pg.rps > H) then
            rps := H
        else
            rps := pg.rps;

        per_plane := (QM_UINT64(H) + rps - 1) div rps;
        total_raw := QM_UINT64(QM_TIF_RowBytes(W, cspp, pl.bps)) * H * planes;
    end;

    n_chunks := per_plane * planes;

    if (not pg.has_offsets) or (not pg.has_counts) or
       (pg.offsets.count < n_chunks) or (pg.counts.count < n_chunks) or
       (n_chunks > f.size) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    c := 0;
    while (c < n_chunks) do
    begin
        off := QM_TIF_Get(f, pg.offsets, c);
        cnt := QM_TIF_Get(f, pg.counts, c);

        if (off > f.size) or (cnt > (f.size - off)) or (cnt = 0) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
            Exit;
        end;

        Inc(total_comp, cnt);
        Inc(c);
    end;

    if (pg.comp = 1) then
        bound := 1
    else
    if (pg.comp = 32773) then
        bound := 64
    else
    if (pg.comp = 5) then
        bound := 4096
    else
        bound := 1100;

    if (pg.comp = 1) then
    begin
        if (total_comp < total_raw) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
            Exit;
        end;
    end
    else
    if ((total_raw div bound) > (total_comp + n_chunks * 8 + 1024)) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    Result := QM_OK;
end;

function QM_TIF_LoadPixels(
    const f         : QM_TIF_FILE;
    const pg        : QM_TIF_PAGE;
    const pl        : QM_TIF_PLAN;
    p_img           : PQMAPPIMGIO_TIF_IMAGE_RES
    ) : QM_RESULT;
var
    W, H            : QM_ULONG;
    planar          : Boolean;
    planes          : QM_ULONG;
    cspp            : QM_ULONG;
    tiled           : Boolean;
    work            : Boolean;
    tw, th, rps     : QM_ULONG;
    across, down    : QM_ULONG;
    per_plane       : QM_ULONG;
    n_chunks        : QM_UINT64;
    c_idx           : QM_UINT64;
    och, esz        : QM_ULONG;
    conv            : QM_TIF_CONV;
    cv              : QM_TIF_CONV;
    p_raw           : PQM_UINT8;
    p_in_copy       : PQM_UINT8;
    p_tmp           : PQM_UINT8;
    p_work          : PQM_UINT16;
    raw_max         : QM_TIF_SIZE;
    row_bytes_max   : QM_TIF_SIZE;
    wh              : QM_TIF_SIZE;
    k               : QM_ULONG;
    pred            : QM_ULONG;
    s               : QM_SLONG;
    cw, crows       : QM_ULONG;

    plane, ci       : QM_ULONG;
    x0, y0          : QM_ULONG;
    crows_total     : QM_ULONG;
    crows_use       : QM_ULONG;
    n_px, r         : QM_ULONG;
    off, cnt        : QM_UINT64;
    rb, raw_len     : QM_TIF_SIZE;
    p_data          : PQM_UINT8;
    row_be          : Boolean;
    rev             : PQM_UINT8;
    i               : QM_TIF_SIZE;
    p_row           : PQM_UINT8;
    p_dst           : PQM_UINT8;
    y               : QM_ULONG;

    och_out         : QM_ULONG;
    x               : QM_ULONG;
    p_w             : PQM_UINT16;
    p_o             : PQM_UINT8;
    q               : PQM_UINT16;
    rr, gg, bb      : QM_UINT32;
    cr, cg, cb      : QM_UINT32;
    idx             : QM_ULONG;
    base            : QM_TIF_SIZE;
    D, k_inv        : QM_UINT64;
    o               : PQM_UINT8;
    v               : array [0..3] of QM_UINT16;
begin
    W := pg.width;
    H := pg.height;

    planar := (pg.planar = 2) and (pg.spp > 1);

    if (planar) then
    begin
        planes  := pg.spp;
        cspp    := 1;
    end
    else
    begin
        planes  := 1;
        cspp    := pg.spp;
    end;

    tiled   := pg.tiled;
    work    := (pl.cls >= 2);

    tw := 0;
    th := 0;
    rps := 0;
    across := 1;
    down := 1;

    p_raw       := QM_NULL;
    p_in_copy   := QM_NULL;
    p_tmp       := QM_NULL;
    p_work      := QM_NULL;

    if (pg.comp = 5) or (pg.comp = 8) or (pg.comp = 32946) then
        pred := pg.pred
    else
        pred := 1;

    FillChar(conv, SizeOf(conv), 0);

    if (pg.comp <> 1) and (pg.comp <> 5) and (pg.comp <> 8) and
       (pg.comp <> 32946) and (pg.comp <> 32773) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
        Exit;
    end;

    (* As libtiff does, the Predictor tag counts only with LZW / deflate. *)
    if (pred <> 1) then
    begin
        if (pred = 2) then
        begin
            if (pl.sf = 3) or ((pl.bps <> 8) and (pl.bps <> 16) and (pl.bps <> 32) and (pl.bps <> 64)) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
                Exit;
            end;
        end
        else
        if (pred = 3) then
        begin
            if (pl.sf <> 3) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
                Exit;
            end;
        end
        else
        begin
            Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
            Exit;
        end;
    end;

    if (pg.fill <> 1) and (pg.fill <> 2) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
        Exit;
    end;

    (* chunk geometry *)
    if (tiled) then
    begin
        tw := pg.tile_w;
        th := pg.tile_h;

        if (tw = 0) or (th = 0) or (tw > $7FFFFFFF) or (th > $7FFFFFFF) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
            Exit;
        end;

        across := QM_ULONG((QM_UINT64(W) + tw - 1) div tw);
        down   := QM_ULONG((QM_UINT64(H) + th - 1) div th);

        if ((QM_UINT64(across) * down) > $7FFFFFFF) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
            Exit;
        end;

        per_plane := across * down;
    end
    else
    begin
        if (pg.rps = 0) or (pg.rps > H) then
            rps := H
        else
            rps := pg.rps;

        per_plane := QM_ULONG((QM_UINT64(H) + rps - 1) div rps);
    end;

    n_chunks := QM_UINT64(per_plane) * planes;

    if (not pg.has_offsets) or (not pg.has_counts) or
       (pg.offsets.count < n_chunks) or (pg.counts.count < n_chunks) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    if (n_chunks > f.size) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    (* destination layout *)
    och := QM_TIF_FormatChannels(p_img^.Desc.Format);
    esz := QM_TIF_FormatSampleSize(p_img^.Desc.Format);

    if (work) then
    begin
        if (pl.alpha) then
            och := pl.ncolor + 1
        else
            och := pl.ncolor;

        esz := 2;

        if (not QM_TIF_MulSize(QM_TIF_SIZE(W), QM_TIF_SIZE(H), wh)) or
           (not QM_TIF_MulSize(wh, QM_TIF_SIZE(och) * 2, raw_max)) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OVERFLOW;
            Exit;
        end;

        p_work := QM_TIF_Alloc(raw_max, True);

        if (p_work = QM_NULL) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
            Exit;
        end;
    end;

    try
        conv.bps        := pl.bps;
        conv.sf         := pl.sf;
        conv.invert     := pl.invert;
        conv.cspp       := cspp;
        conv.och        := och;
        conv.dst_elem   := Integer(esz);

        if (pl.dclass = 2) then
            conv.val_kind := 2
        else
        if (pl.cls = 2) then
            conv.val_kind := 3                          (* palette index, raw *)
        else
        begin
            conv.val_kind := 0;

            if (work) then
            begin
                if (pl.bps <= 8) then                   (* CMYK in the sample domain *)
                    conv.dom_bits := 8
                else
                    conv.dom_bits := 16;

                conv.dst_signed := False;
            end
            else
            begin
                conv.dom_bits   := QM_ULONG(pl.dbytes) * 8;
                conv.dst_signed := (pl.dclass = 1);
            end;
        end;

        for k := 0 to QM_TIF_MAX_EXTRA - 1 do
            conv.slot[k] := -1;

        (* file sample -> destination slot *)
        k := 0;
        while (k < pg.spp) do
        begin
            s := -1;

            if (k < pl.ncolor) then
                s := QM_SLONG(k)
            else
            if (QM_SLONG(k) = pl.alpha_k) then
                s := QM_SLONG(pl.ncolor);

            if (not planar) then
                conv.slot[k] := s;
            (* planar: chunk sample 0 belongs to plane k: handled per plane below *)

            Inc(k);
        end;

        if (not planar) then
        begin
            conv.identity := (och = cspp);

            k := 0;
            while (k < cspp) do
            begin
                if (conv.slot[k] <> QM_SLONG(k)) then
                    conv.identity := False;

                Inc(k);
            end;
        end;

        Result := QM_TIF_BuildLut(conv);

        if (Result <> QM_OK) then
            Exit;

        (* sizes of the buffers *)
        if (tiled) then
        begin
            cw      := tw;
            crows   := th;
        end
        else
        begin
            cw      := W;
            crows   := rps;
        end;

        row_bytes_max := QM_TIF_RowBytes(cw, cspp, pl.bps);

        if (not QM_TIF_MulSize(row_bytes_max, QM_TIF_SIZE(crows), raw_max)) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OVERFLOW;
            Exit;
        end;

        p_raw := QM_TIF_Alloc(raw_max, False);
        p_tmp := QM_TIF_Alloc(row_bytes_max, False);

        if (p_raw = QM_NULL) or (p_tmp = QM_NULL) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
            Exit;
        end;

        c_idx := 0;
        while (c_idx < n_chunks) do
        begin
            plane   := QM_ULONG(c_idx div per_plane);
            ci      := QM_ULONG(c_idx mod per_plane);
            off     := QM_TIF_Get(f, pg.offsets, c_idx);
            cnt     := QM_TIF_Get(f, pg.counts, c_idx);
            row_be  := f.be;
            cv      := conv;

            if (tiled) then
            begin
                x0 := (ci mod across) * tw;
                y0 := (ci div across) * th;
                cw := tw;
                crows_total := th;
            end
            else
            begin
                x0 := 0;
                y0 := ci * rps;
                cw := W;

                if ((QM_UINT64(y0) + rps) > H) then
                    crows_total := H - y0
                else
                    crows_total := rps;
            end;

            rb      := QM_TIF_RowBytes(cw, cspp, pl.bps);
            raw_len := rb * crows_total;

            if ((QM_UINT64(x0) + cw) > W) then
                n_px := W - x0
            else
                n_px := cw;

            if ((QM_UINT64(y0) + crows_total) > H) then
                crows_use := H - y0
            else
                crows_use := crows_total;

            if (off > f.size) or (cnt > (f.size - off)) or (cnt = 0) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
                Exit;
            end;

            p_data := f.p + QM_TIF_SIZE(off);

            if (pg.fill = 2) then
            begin
                rev := QM_TIF_BitReverseTable;

                if (p_in_copy <> QM_NULL) then
                begin
                    FreeMem(p_in_copy);
                    p_in_copy := QM_NULL;
                end;

                p_in_copy := QM_TIF_Alloc(QM_TIF_SIZE(cnt), False);

                if (p_in_copy = QM_NULL) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
                    Exit;
                end;

                i := 0;
                while (i < QM_TIF_SIZE(cnt)) do
                begin
                    p_in_copy[i] := rev[p_data[i]];
                    Inc(i);
                end;

                p_data := p_in_copy;
            end;

            Result := QM_TIF_Decompress(pg.comp, p_data, QM_TIF_SIZE(cnt), p_raw, raw_len);

            if (Result <> QM_OK) then
                Exit;

            (* predictors work on every row of the chunk *)
            if (pred <> 1) then
            begin
                r := 0;
                while (r < crows_total) do
                begin
                    p_row := p_raw + (QM_TIF_SIZE(r) * rb);

                    if (pred = 2) then
                        QM_TIF_UndoPredictor2(p_row, cw, cspp, pl.bps, f.be)
                    else
                        QM_TIF_UndoPredictor3(p_row, p_tmp, cw, cspp, pl.bps);

                    Inc(r);
                end;

                if (pred = 3) then
                    row_be := True;
            end;

            s := 0;

            if (planar) then
            begin
                s := -1;

                if (plane < pl.ncolor) then
                    s := QM_SLONG(plane)
                else
                if (QM_SLONG(plane) = pl.alpha_k) then
                    s := QM_SLONG(pl.ncolor);

                for k := 0 to QM_TIF_MAX_EXTRA - 1 do
                    cv.slot[k] := -1;

                cv.slot[0]   := s;
                cv.identity  := False;
            end;

            if (not planar) or (s >= 0) then
            begin
                r := 0;
                while (r < crows_use) do
                begin
                    p_row := p_raw + (QM_TIF_SIZE(r) * rb);
                    y     := y0 + r;

                    if (work) then
                        p_dst := PQM_UINT8(p_work + ((QM_TIF_SIZE(y) * W + x0) * och))
                    else
                        p_dst := PQM_UINT8(p_img^.pp_Scanline[y]) + (QM_TIF_SIZE(x0) * och * esz);

                    QM_TIF_ConvertRow(cv, p_row, row_be, n_px, p_dst);

                    Inc(r);
                end;
            end;

            Inc(c_idx);
        end;

        (* palette / CMYK expansion *)
        if (work) then
        begin
            och_out := QM_TIF_FormatChannels(p_img^.Desc.Format);

            y := 0;
            while (y < H) do
            begin
                p_w := p_work + (QM_TIF_SIZE(y) * W * och);
                p_o := PQM_UINT8(p_img^.pp_Scanline[y]);

                x := 0;
                while (x < W) do
                begin
                    q := p_w + (QM_TIF_SIZE(x) * och);

                    if (pl.cls = 2) then
                    begin
                        idx  := q[0];
                        base := pg.cmap.pos;
                        rr := QM_TIF_Rd16(f, base + QM_TIF_SIZE(idx) * 2);
                        gg := QM_TIF_Rd16(f, base + (QM_TIF_SIZE(pl.pal_n) + idx) * 2);
                        bb := QM_TIF_Rd16(f, base + (QM_TIF_SIZE(2) * pl.pal_n + idx) * 2);

                        if (pl.pal_mode = 1) then
                        begin
                            rr := rr shr 8;
                            gg := gg shr 8;
                            bb := bb shr 8;
                        end;

                        cr := rr;
                        cg := gg;
                        cb := bb;
                    end
                    else
                    begin
                        if (pl.bps <= 8) then
                            D := 255
                        else
                            D := 65535;

                        k_inv := D - q[3];

                        cr := QM_UINT32(((D - q[0]) * k_inv + D div 2) div D);
                        cg := QM_UINT32(((D - q[1]) * k_inv + D div 2) div D);
                        cb := QM_UINT32(((D - q[2]) * k_inv + D div 2) div D);
                    end;

                    if (pl.dbytes = 1) then
                    begin
                        o := p_o + (QM_TIF_SIZE(x) * och_out);

                        o[0] := QM_UINT8(cr);
                        o[1] := QM_UINT8(cg);
                        o[2] := QM_UINT8(cb);

                        if (pl.alpha) then
                            o[3] := QM_UINT8(q[4]);
                    end
                    else
                    begin
                        v[0] := QM_UINT16(cr);
                        v[1] := QM_UINT16(cg);
                        v[2] := QM_UINT16(cb);

                        if (pl.alpha) then
                            v[3] := q[4]
                        else
                            v[3] := 0;

                        Move(v, (p_o + (QM_TIF_SIZE(x) * och_out * 2))^, QM_TIF_SIZE(och_out) * 2);
                    end;

                    Inc(x);
                end;

                Inc(y);
            end;
        end;

        Result := QM_OK;
    finally
        if (p_raw <> QM_NULL) then
            FreeMem(p_raw);

        if (p_tmp <> QM_NULL) then
            FreeMem(p_tmp);

        if (p_in_copy <> QM_NULL) then
            FreeMem(p_in_copy);

        if (p_work <> QM_NULL) then
            FreeMem(p_work);

        if (conv.p_lut <> QM_NULL) then
            FreeMem(conv.p_lut);
    end;
end;

(*===========================================================*)
(* Output buffer                                             *)
(*===========================================================*)

type
    QM_TIF_BUF = record
        p                   : PQM_UINT8;
        len                 : QM_TIF_SIZE;
        cap                 : QM_TIF_SIZE;
        failed              : Boolean;
    end;

    PQM_TIF_BUF =
    ^QM_TIF_BUF;

procedure QM_TIF_BufFree(
    var s           : QM_TIF_BUF
    );
begin
    if (s.p <> QM_NULL) then
        FreeMem(s.p);

    s.p     := QM_NULL;
    s.len   := 0;
    s.cap   := 0;
end;

procedure QM_TIF_BufReserve(
    var s           : QM_TIF_BUF;
    extra           : QM_TIF_SIZE
    );
var
    needed          : QM_TIF_SIZE;
    cap             : QM_TIF_SIZE;
    p_new           : Pointer;
begin
    if (s.failed) then
        Exit;

    if (not QM_TIF_AddSize(s.len, extra, needed)) then
    begin
        s.failed := True;
        Exit;
    end;

    if (needed > s.cap) then
    begin
        if (s.cap = 0) then
            cap := 65536
        else
            cap := s.cap;

        while (cap < needed) do
        begin
            if (cap > (High(QM_TIF_SIZE) div 2)) then
            begin
                s.failed := True;
                Exit;
            end;

            cap := cap * 2;
        end;

        p_new := s.p;

        try
            ReallocMem(p_new, cap);
        except
            s.failed := True;
            Exit;
        end;

        s.p     := p_new;
        s.cap   := cap;
    end;
end;

procedure QM_TIF_BufPut(
    var s           : QM_TIF_BUF;
    p_data          : Pointer;
    n               : QM_TIF_SIZE
    );
begin
    QM_TIF_BufReserve(s, n);

    if (s.failed) or (n = 0) then
        Exit;

    Move(PQM_UINT8(p_data)^, (s.p + s.len)^, n);
    Inc(s.len, n);
end;

procedure QM_TIF_BufByte(
    var s           : QM_TIF_BUF;
    v               : QM_UINT8
    );
begin
    QM_TIF_BufPut(s, @v, 1);
end;

(*===========================================================*)
(* PackBits encoder                                          *)
(*===========================================================*)

procedure QM_TIF_PackBitsEncode(
    var Out_        : QM_TIF_BUF;
    p               : PQM_UINT8;
    n               : QM_TIF_SIZE
    );
var
    i               : QM_TIF_SIZE;
    run             : QM_TIF_SIZE;
    len             : QM_TIF_SIZE;
begin
    i := 0;

    while (i < n) do
    begin
        run := 1;

        while ((i + run) < n) and (run < 128) and (p[i + run] = p[i]) do
            Inc(run);

        if (run >= 3) then
        begin
            QM_TIF_BufByte(Out_, QM_UINT8(257 - run));      (* -(run - 1) *)
            QM_TIF_BufByte(Out_, p[i]);
            Inc(i, run);
        end
        else
        begin
            (* literal: up to the next run of 3 or 128 bytes *)
            len := 0;

            while ((i + len) < n) and (len < 128) do
            begin
                if ((i + len + 2) < n) and
                   (p[i + len] = p[i + len + 1]) and (p[i + len] = p[i + len + 2]) then
                    Break;

                Inc(len);
            end;

            if (len = 0) then
                len := 1;

            QM_TIF_BufByte(Out_, QM_UINT8(len - 1));
            QM_TIF_BufPut(Out_, p + i, len);
            Inc(i, len);
        end;
    end;
end;

(*===========================================================*)
(* LZW encoder (TIFF flavour)                                *)
(*===========================================================*)

const
    QM_TIF_LZW_HASH     = 16384;

type
    QM_TIF_LZWOUT = record
        p_buf               : PQM_TIF_BUF;
        acc                 : QM_UINT64;
        nbits               : QM_ULONG;
    end;

procedure QM_TIF_LzwPut(
    var o           : QM_TIF_LZWOUT;
    code            : QM_ULONG;
    size            : QM_ULONG
    );
begin
    o.acc := (o.acc shl size) or code;
    Inc(o.nbits, size);

    while (o.nbits >= 8) do
    begin
        QM_TIF_BufByte(o.p_buf^, QM_UINT8((o.acc shr (o.nbits - 8)) and 255));
        Dec(o.nbits, 8);
    end;
end;

(* Encodes one strip.  The code size follows exactly what the decoder will
   do (it adds its table entry one code later than the encoder), so the two
   always agree. *)
function QM_TIF_LzwEncode(
    var buf         : QM_TIF_BUF;
    p_in            : PQM_UINT8;
    n               : QM_TIF_SIZE
    ) : QM_RESULT;
var
    out_            : QM_TIF_LZWOUT;
    p_key           : PQM_UINT32;
    p_val           : PQM_UINT16;
    free_code       : QM_ULONG;
    dnext           : QM_ULONG;
    size            : QM_ULONG;
    j               : QM_ULONG;
    cur             : QM_ULONG;
    k               : QM_TIF_SIZE;
    c               : QM_ULONG;
    key             : QM_UINT32;
    h               : QM_UINT32;
    found           : Boolean;

    procedure AfterCode;
    begin
        Inc(j);

        if (j >= 2) and (dnext < 4096) then
        begin
            Inc(dnext);

            if (dnext = ((QM_ULONG(1) shl size) - 1)) and (size < 12) then
                Inc(size);
        end;
    end;

begin
    FillChar(out_, SizeOf(out_), 0);
    out_.p_buf := @buf;

    free_code   := 258;
    dnext       := 258;
    size        := 9;
    j           := 0;

    p_key := QM_TIF_Alloc(QM_TIF_LZW_HASH * SizeOf(QM_UINT32), True);
    p_val := QM_TIF_Alloc(QM_TIF_LZW_HASH * SizeOf(QM_UINT16), False);

    if (p_key = QM_NULL) or (p_val = QM_NULL) then
    begin
        if (p_key <> QM_NULL) then
            FreeMem(p_key);

        if (p_val <> QM_NULL) then
            FreeMem(p_val);

        Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
        Exit;
    end;

    QM_TIF_LzwPut(out_, 256, size);

    if (n > 0) then
    begin
        cur := p_in[0];

        k := 1;
        while (k < n) do
        begin
            c   := p_in[k];
            key := (QM_UINT32(cur) shl 8) or c or $10000000;
            h   := QM_UINT32((QM_UINT64(key) * 2654435761) shr 7) and (QM_TIF_LZW_HASH - 1);

            found := False;

            while (p_key[h] <> 0) do
            begin
                if (p_key[h] = key) then
                begin
                    found := True;
                    Break;
                end;

                h := (h + 1) and (QM_TIF_LZW_HASH - 1);
            end;

            if (found) then
                cur := p_val[h]
            else
            begin
                QM_TIF_LzwPut(out_, cur, size);
                AfterCode;

                if (free_code < 4095) then
                begin
                    p_key[h] := key;
                    p_val[h] := QM_UINT16(free_code);
                    Inc(free_code);
                end
                else
                begin
                    QM_TIF_LzwPut(out_, 256, size);

                    FillChar(p_key^, QM_TIF_LZW_HASH * SizeOf(QM_UINT32), 0);
                    free_code   := 258;
                    dnext       := 258;
                    size        := 9;
                    j           := 0;
                end;

                cur := c;
            end;

            Inc(k);
        end;

        QM_TIF_LzwPut(out_, cur, size);
        AfterCode;
    end;

    QM_TIF_LzwPut(out_, 257, size);

    if (out_.nbits > 0) then
        QM_TIF_BufByte(buf, QM_UINT8((out_.acc shl (8 - out_.nbits)) and 255));

    FreeMem(p_key);
    FreeMem(p_val);

    if (buf.failed) then
        Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY
    else
        Result := QM_OK;
end;

(*===========================================================*)
(* Deflate encoder                                           *)
(*===========================================================*)

const
    QM_TIF_WSIZE        = 32768;
    QM_TIF_HBITS        = 15;
    QM_TIF_HSIZE        = 1 shl QM_TIF_HBITS;
    QM_TIF_MAX_TOKENS   = 32768;

type
    QM_TIF_DEFLATE = record
        head                : array [0..QM_TIF_HSIZE - 1] of QM_UINT32;         (* position + 1, 0 = empty *)
        prev                : array [0..QM_TIF_WSIZE - 1] of QM_UINT32;
        tok_len             : array [0..QM_TIF_MAX_TOKENS - 1] of QM_UINT16;    (* literal value, or match length *)
        tok_dist            : array [0..QM_TIF_MAX_TOKENS - 1] of QM_UINT16;    (* 0 = literal *)
        ntok                : QM_ULONG;
        lit_freq            : array [0..285] of QM_UINT32;
        dist_freq           : array [0..29] of QM_UINT32;
        bitbuf              : QM_UINT64;
        bitcnt              : QM_ULONG;
        p_out               : PQM_TIF_BUF;
    end;

    PQM_TIF_DEFLATE =
    ^QM_TIF_DEFLATE;

procedure QM_TIF_DfPut(
    d               : PQM_TIF_DEFLATE;
    v               : QM_UINT32;
    n               : QM_ULONG
    );
begin
    d^.bitbuf := d^.bitbuf or (QM_UINT64(v) shl d^.bitcnt);
    Inc(d^.bitcnt, n);

    while (d^.bitcnt >= 8) do
    begin
        QM_TIF_BufByte(d^.p_out^, QM_UINT8(d^.bitbuf and 255));
        d^.bitbuf := d^.bitbuf shr 8;
        Dec(d^.bitcnt, 8);
    end;
end;

procedure QM_TIF_DfAlign(
    d               : PQM_TIF_DEFLATE
    );
begin
    if (d^.bitcnt > 0) then
    begin
        QM_TIF_BufByte(d^.p_out^, QM_UINT8(d^.bitbuf and 255));
        d^.bitbuf := 0;
        d^.bitcnt := 0;
    end;
end;

function QM_TIF_Reverse(
    code            : QM_UINT32;
    len             : QM_ULONG
    ) : QM_UINT32;
var
    k               : QM_ULONG;
begin
    Result := 0;

    k := 0;
    while (k < len) do
    begin
        Result := (Result shl 1) or (code and 1);
        code := code shr 1;
        Inc(k);
    end;
end;

(* Length-limited Huffman code lengths (maxbits <= 15). *)
procedure QM_TIF_BuildLengths(
    p_freq          : PQM_UINT32;
    n               : QM_ULONG;
    maxbits         : QM_ULONG;
    p_len           : PQM_UINT8
    );
var
    sorted          : array [0..319] of QM_UINT16;
    nf              : array [0..639] of QM_UINT32;
    parent          : array [0..639] of QM_UINT16;
    depth           : array [0..639] of QM_UINT16;
    bl_count        : array [0..15] of QM_ULONG;
    m, i, j, k, t   : QM_ULONG;
    overflow        : QM_ULONG;
    v               : QM_UINT16;
    a, b            : QM_ULONG;
    bits            : QM_ULONG;
    c               : QM_ULONG;
begin
    m := 0;
    overflow := 0;

    i := 0;
    while (i < n) do
    begin
        p_len[i] := 0;
        Inc(i);
    end;

    i := 0;
    while (i < n) do
    begin
        if (p_freq[i] <> 0) then
        begin
            sorted[m] := QM_UINT16(i);
            Inc(m);
        end;

        Inc(i);
    end;

    if (m = 0) then
        Exit;

    if (m = 1) then
    begin
        (* like zlib: always at least two codes, so that the code is complete *)
        p_len[sorted[0]] := 1;

        if (sorted[0] = 0) then
            p_len[1] := 1
        else
            p_len[0] := 1;

        Exit;
    end;

    (* sort ascending by frequency (insertion sort on indices, stable) *)
    i := 1;
    while (i < m) do
    begin
        v := sorted[i];

        j := i;

        while (j > 0) and (p_freq[sorted[j - 1]] > p_freq[v]) do
        begin
            sorted[j] := sorted[j - 1];
            Dec(j);
        end;

        sorted[j] := v;
        Inc(i);
    end;

    i := 0;
    while (i < m) do
    begin
        nf[i] := p_freq[sorted[i]];
        Inc(i);
    end;

    (* two-queue Huffman construction *)
    i := 0;
    j := m;
    k := m;

    t := 0;
    while ((t + 1) < m) do
    begin
        if (i < m) and ((j >= k) or (nf[i] <= nf[j])) then
        begin
            a := i;
            Inc(i);
        end
        else
        begin
            a := j;
            Inc(j);
        end;

        if (i < m) and ((j >= k) or (nf[i] <= nf[j])) then
        begin
            b := i;
            Inc(i);
        end
        else
        begin
            b := j;
            Inc(j);
        end;

        nf[k] := nf[a] + nf[b];
        parent[a] := QM_UINT16(k);
        parent[b] := QM_UINT16(k);
        Inc(k);

        Inc(t);
    end;

    (* depths from the root down, clamped to maxbits exactly like zlib does:
       every node (leaf or internal) that would be deeper counts as overflow *)
    FillChar(bl_count, SizeOf(bl_count), 0);

    depth[k - 1] := 0;

    t := k - 1;
    while (t > 0) do
    begin
        bits := QM_ULONG(depth[parent[t - 1]]) + 1;

        if (bits > maxbits) then
        begin
            bits := maxbits;
            Inc(overflow);
        end;

        depth[t - 1] := QM_UINT16(bits);

        if ((t - 1) < m) then
            Inc(bl_count[bits]);

        Dec(t);
    end;

    while (overflow > 0) do
    begin
        bits := maxbits - 1;

        while (bl_count[bits] = 0) do
            Dec(bits);

        Dec(bl_count[bits]);
        Inc(bl_count[bits + 1], 2);
        Dec(bl_count[maxbits]);

        if (overflow >= 2) then
            Dec(overflow, 2)
        else
            overflow := 0;
    end;

    (* the least frequent symbols get the longest codes *)
    i := 0;

    k := maxbits;
    while (k > 0) do
    begin
        c := bl_count[k];

        while (c > 0) do
        begin
            p_len[sorted[i]] := QM_UINT8(k);
            Inc(i);
            Dec(c);
        end;

        Dec(k);
    end;
end;

procedure QM_TIF_CanonicalCodes(
    p_len           : PQM_UINT8;
    n               : QM_ULONG;
    p_code          : PQM_UINT16
    );
var
    bl_count        : array [0..15] of QM_ULONG;
    next            : array [0..15] of QM_UINT32;
    c               : QM_UINT32;
    i               : QM_ULONG;
begin
    c := 0;

    FillChar(bl_count, SizeOf(bl_count), 0);
    FillChar(next, SizeOf(next), 0);

    i := 0;
    while (i < n) do
    begin
        Inc(bl_count[p_len[i]]);
        Inc(i);
    end;

    bl_count[0] := 0;

    for i := 1 to 15 do
    begin
        c := (c + bl_count[i - 1]) shl 1;
        next[i] := c;
    end;

    i := 0;
    while (i < n) do
    begin
        if (p_len[i] <> 0) then
        begin
            p_code[i] := QM_UINT16(QM_TIF_Reverse(next[p_len[i]], p_len[i]));
            Inc(next[p_len[i]]);
        end
        else
            p_code[i] := 0;

        Inc(i);
    end;
end;

function QM_TIF_LenCode(                (* 3..258 -> 0..28 *)
    length          : QM_ULONG
    ) : QM_ULONG;
begin
    Result := 28;

    while (Result > 0) and (QM_TIF_LEN_BASE[Result] > length) do
        Dec(Result);
end;

function QM_TIF_DistCode(               (* 1..32768 -> 0..29 *)
    dist            : QM_ULONG
    ) : QM_ULONG;
begin
    Result := 29;

    while (Result > 0) and (QM_TIF_DIST_BASE[Result] > dist) do
        Dec(Result);
end;

(* Writes the pending tokens as one block. *)
procedure QM_TIF_DfFlushBlock(
    d               : PQM_TIF_DEFLATE;
    p_block         : PQM_UINT8;        (* the raw bytes of the block (for stored) *)
    raw_len         : QM_TIF_SIZE;
    last            : Integer
    );
const
    order : array [0..18] of QM_UINT8 =
        (16,17,18,0,8,7,9,6,10,5,11,4,12,3,13,2,14,1,15);
var
    ll              : array [0..285] of QM_UINT8;
    dl              : array [0..29] of QM_UINT8;
    cl              : array [0..18] of QM_UINT8;
    lc              : array [0..285] of QM_UINT16;
    dc              : array [0..29] of QM_UINT16;
    cc              : array [0..18] of QM_UINT16;
    cl_freq         : array [0..18] of QM_UINT32;
    rle_sym         : array [0..315] of QM_UINT8;
    rle_ext         : array [0..315] of QM_UINT8;
    all_            : array [0..315] of QM_UINT8;
    fixed_ll        : array [0..287] of QM_UINT8;
    fixed_lc        : array [0..287] of QM_UINT16;
    fixed_dc        : array [0..29] of QM_UINT16;
    fixed_dl        : array [0..29] of QM_UINT8;
    nrle            : QM_ULONG;
    hlit, hdist     : QM_ULONG;
    hclen           : QM_ULONG;
    total           : QM_ULONG;
    i               : QM_ULONG;
    run, r          : QM_ULONG;
    nd              : QM_ULONG;
    dyn_bits        : QM_UINT64;
    fix_bits        : QM_UINT64;
    stored_bits     : QM_UINT64;
    f               : QM_UINT64;
    extra           : QM_ULONG;
    pos, chunk      : QM_TIF_SIZE;
    fin             : Integer;
    lcode, dcode    : QM_ULONG;
    tl, td          : QM_ULONG;
begin
    nrle := 0;

    d^.lit_freq[256] := 1;

    QM_TIF_BuildLengths(@d^.lit_freq[0], 286, 15, @ll[0]);
    QM_TIF_BuildLengths(@d^.dist_freq[0], 30, 15, @dl[0]);

    (* a lone distance code must still be a valid (complete) description *)
    nd := 0;

    for i := 0 to 29 do
        if (dl[i] <> 0) then
            Inc(nd);

    if (nd = 0) then
        dl[0] := 1;

    QM_TIF_CanonicalCodes(@ll[0], 286, @lc[0]);
    QM_TIF_CanonicalCodes(@dl[0], 30, @dc[0]);

    hlit := 286;

    while (hlit > 257) and (ll[hlit - 1] = 0) do
        Dec(hlit);

    hdist := 30;

    while (hdist > 1) and (dl[hdist - 1] = 0) do
        Dec(hdist);

    Move(ll[0], all_[0], hlit);
    Move(dl[0], all_[hlit], hdist);

    total := hlit + hdist;

    (* run-length code the lengths *)
    i := 0;

    while (i < total) do
    begin
        run := 1;

        while ((i + run) < total) and (all_[i + run] = all_[i]) do
            Inc(run);

        if (all_[i] = 0) and (run >= 3) then
        begin
            if (run > 138) then
                run := 138;

            if (run >= 11) then
            begin
                rle_sym[nrle] := 18;
                rle_ext[nrle] := QM_UINT8(run - 11);
            end
            else
            begin
                rle_sym[nrle] := 17;
                rle_ext[nrle] := QM_UINT8(run - 3);
            end;

            Inc(nrle);
            Inc(i, run);
        end
        else
        if (all_[i] <> 0) and (run >= 4) then
        begin
            rle_sym[nrle] := all_[i];
            rle_ext[nrle] := 0;
            Inc(nrle);
            Inc(i);
            Dec(run);

            while (run >= 3) do
            begin
                if (run > 6) then
                    r := 6
                else
                    r := run;

                rle_sym[nrle] := 16;
                rle_ext[nrle] := QM_UINT8(r - 3);
                Inc(nrle);
                Inc(i, r);
                Dec(run, r);
            end;

            while (run > 0) do
            begin
                rle_sym[nrle] := all_[i];
                rle_ext[nrle] := 0;
                Inc(nrle);
                Inc(i);
                Dec(run);
            end;
        end
        else
        begin
            rle_sym[nrle] := all_[i];
            rle_ext[nrle] := 0;
            Inc(nrle);
            Inc(i);
        end;
    end;

    FillChar(cl_freq, SizeOf(cl_freq), 0);

    i := 0;
    while (i < nrle) do
    begin
        Inc(cl_freq[rle_sym[i]]);
        Inc(i);
    end;

    QM_TIF_BuildLengths(@cl_freq[0], 19, 7, @cl[0]);
    QM_TIF_CanonicalCodes(@cl[0], 19, @cc[0]);

    hclen := 19;

    while (hclen > 4) and (cl[order[hclen - 1]] = 0) do
        Dec(hclen);

    (* costs in bits *)
    dyn_bits := 3 + 5 + 5 + 4 + QM_UINT64(hclen) * 3;

    i := 0;
    while (i < nrle) do
    begin
        Inc(dyn_bits, cl[rle_sym[i]]);

        if (rle_sym[i] = 16) then
            Inc(dyn_bits, 2)
        else
        if (rle_sym[i] = 17) then
            Inc(dyn_bits, 3)
        else
        if (rle_sym[i] = 18) then
            Inc(dyn_bits, 7);

        Inc(i);
    end;

    for i := 0 to 287 do
    begin
        if (i < 144) then
            fixed_ll[i] := 8
        else
        if (i < 256) then
            fixed_ll[i] := 9
        else
        if (i < 280) then
            fixed_ll[i] := 7
        else
            fixed_ll[i] := 8;
    end;

    for i := 0 to 29 do
        fixed_dl[i] := 5;

    QM_TIF_CanonicalCodes(@fixed_ll[0], 288, @fixed_lc[0]);
    QM_TIF_CanonicalCodes(@fixed_dl[0], 30, @fixed_dc[0]);

    fix_bits := 3;

    for i := 0 to 285 do
    begin
        f := d^.lit_freq[i];
        extra := 0;

        if (i >= 257) then
            extra := QM_TIF_LEN_EXTRA[i - 257];

        Inc(dyn_bits, f * (ll[i] + extra));
        Inc(fix_bits, f * (fixed_ll[i] + extra));
    end;

    for i := 0 to 29 do
    begin
        f := d^.dist_freq[i];

        Inc(dyn_bits, f * (dl[i] + QM_TIF_DIST_EXTRA[i]));
        Inc(fix_bits, f * (5 + QM_TIF_DIST_EXTRA[i]));
    end;

    stored_bits := QM_UINT64(raw_len + 5 * ((raw_len div 65535) + 1)) * 8 + 8;

    if (stored_bits <= dyn_bits) and (stored_bits <= fix_bits) and (raw_len <= (65535 * 8)) then
    begin
        (* stored block(s) *)
        pos := 0;

        repeat
            if ((raw_len - pos) > 65535) then
                chunk := 65535
            else
                chunk := raw_len - pos;

            if (last <> 0) and ((pos + chunk) >= raw_len) then
                fin := 1
            else
                fin := 0;

            QM_TIF_DfPut(d, QM_UINT32(fin), 1);
            QM_TIF_DfPut(d, 0, 2);
            QM_TIF_DfAlign(d);
            QM_TIF_BufByte(d^.p_out^, QM_UINT8(chunk and 255));
            QM_TIF_BufByte(d^.p_out^, QM_UINT8(chunk shr 8));
            QM_TIF_BufByte(d^.p_out^, QM_UINT8((not chunk) and 255));
            QM_TIF_BufByte(d^.p_out^, QM_UINT8(((not chunk) shr 8) and 255));
            QM_TIF_BufPut(d^.p_out^, p_block + pos, chunk);
            Inc(pos, chunk);
        until (pos >= raw_len);

        Exit;
    end;

    if (fix_bits <= dyn_bits) then
    begin
        if (last <> 0) then
            QM_TIF_DfPut(d, 1, 1)
        else
            QM_TIF_DfPut(d, 0, 1);

        QM_TIF_DfPut(d, 1, 2);

        i := 0;
        while (i < d^.ntok) do
        begin
            tl := d^.tok_len[i];
            td := d^.tok_dist[i];

            if (td = 0) then
                QM_TIF_DfPut(d, fixed_lc[tl], fixed_ll[tl])
            else
            begin
                lcode := QM_TIF_LenCode(tl);
                dcode := QM_TIF_DistCode(td);

                QM_TIF_DfPut(d, fixed_lc[257 + lcode], fixed_ll[257 + lcode]);
                QM_TIF_DfPut(d, QM_UINT32(tl - QM_TIF_LEN_BASE[lcode]), QM_TIF_LEN_EXTRA[lcode]);
                QM_TIF_DfPut(d, fixed_dc[dcode], 5);
                QM_TIF_DfPut(d, QM_UINT32(td - QM_TIF_DIST_BASE[dcode]), QM_TIF_DIST_EXTRA[dcode]);
            end;

            Inc(i);
        end;

        QM_TIF_DfPut(d, fixed_lc[256], fixed_ll[256]);
        Exit;
    end;

    (* dynamic block *)
    if (last <> 0) then
        QM_TIF_DfPut(d, 1, 1)
    else
        QM_TIF_DfPut(d, 0, 1);

    QM_TIF_DfPut(d, 2, 2);
    QM_TIF_DfPut(d, QM_UINT32(hlit - 257), 5);
    QM_TIF_DfPut(d, QM_UINT32(hdist - 1), 5);
    QM_TIF_DfPut(d, QM_UINT32(hclen - 4), 4);

    i := 0;
    while (i < hclen) do
    begin
        QM_TIF_DfPut(d, cl[order[i]], 3);
        Inc(i);
    end;

    i := 0;
    while (i < nrle) do
    begin
        QM_TIF_DfPut(d, cc[rle_sym[i]], cl[rle_sym[i]]);

        if (rle_sym[i] = 16) then
            QM_TIF_DfPut(d, rle_ext[i], 2)
        else
        if (rle_sym[i] = 17) then
            QM_TIF_DfPut(d, rle_ext[i], 3)
        else
        if (rle_sym[i] = 18) then
            QM_TIF_DfPut(d, rle_ext[i], 7);

        Inc(i);
    end;

    i := 0;
    while (i < d^.ntok) do
    begin
        tl := d^.tok_len[i];
        td := d^.tok_dist[i];

        if (td = 0) then
            QM_TIF_DfPut(d, lc[tl], ll[tl])
        else
        begin
            lcode := QM_TIF_LenCode(tl);
            dcode := QM_TIF_DistCode(td);

            QM_TIF_DfPut(d, lc[257 + lcode], ll[257 + lcode]);
            QM_TIF_DfPut(d, QM_UINT32(tl - QM_TIF_LEN_BASE[lcode]), QM_TIF_LEN_EXTRA[lcode]);
            QM_TIF_DfPut(d, dc[dcode], dl[dcode]);
            QM_TIF_DfPut(d, QM_UINT32(td - QM_TIF_DIST_BASE[dcode]), QM_TIF_DIST_EXTRA[dcode]);
        end;

        Inc(i);
    end;

    QM_TIF_DfPut(d, lc[256], ll[256]);
end;

function QM_TIF_Hash3(
    p               : PQM_UINT8
    ) : QM_UINT32;
begin
    Result := ((QM_UINT32(p[0]) shl 10) xor (QM_UINT32(p[1]) shl 5) xor QM_UINT32(p[2])) and (QM_TIF_HSIZE - 1);
end;

(* Longest match at position pos: returns the length (>= 3) or 0. *)
function QM_TIF_LongestMatch(
    d               : PQM_TIF_DEFLATE;
    p               : PQM_UINT8;
    n               : QM_TIF_SIZE;
    pos             : QM_TIF_SIZE;
    prev_len        : QM_ULONG;
    nice            : QM_ULONG;
    chain           : QM_ULONG;
    var p_dist      : QM_ULONG
    ) : QM_ULONG;
var
    cand            : QM_UINT32;
    best            : QM_ULONG;
    max_len         : QM_ULONG;
    cpos            : QM_TIF_SIZE;
    len             : QM_ULONG;
begin
    cand := d^.head[QM_TIF_Hash3(p + pos)];

    if (prev_len >= 3) then
        best := prev_len
    else
        best := 2;

    if ((n - pos) > 258) then
        max_len := 258
    else
        max_len := QM_ULONG(n - pos);

    p_dist := 0;

    if (best >= max_len) then
    begin
        Result := 0;
        Exit;
    end;

    while (cand <> 0) and (chain > 0) do
    begin
        Dec(chain);

        cpos := QM_TIF_SIZE(cand) - 1;
        len  := 0;

        if (cpos >= pos) or ((pos - cpos) > QM_TIF_WSIZE) then
            Break;

        if (p[cpos + best] = p[pos + best]) then
        begin
            while (len < max_len) and (p[cpos + len] = p[pos + len]) do
                Inc(len);

            if (len > best) then
            begin
                best := len;
                p_dist := QM_ULONG(pos - cpos);

                if (len >= nice) or (len >= max_len) then
                    Break;
            end;
        end;

        cand := d^.prev[cpos and (QM_TIF_WSIZE - 1)];
    end;

    if (p_dist <> 0) and (best >= 3) then
        Result := best
    else
        Result := 0;
end;

procedure QM_TIF_Insert(
    d               : PQM_TIF_DEFLATE;
    p               : PQM_UINT8;
    n               : QM_TIF_SIZE;
    pos             : QM_TIF_SIZE
    );
var
    h               : QM_UINT32;
begin
    if ((pos + 3) <= n) then
    begin
        h := QM_TIF_Hash3(p + pos);

        d^.prev[pos and (QM_TIF_WSIZE - 1)] := d^.head[h];
        d^.head[h] := QM_UINT32(pos + 1);
    end;
end;

procedure QM_TIF_AddToken(
    d               : PQM_TIF_DEFLATE;
    len_or_lit      : QM_ULONG;
    dist            : QM_ULONG
    );
begin
    d^.tok_len[d^.ntok]  := QM_UINT16(len_or_lit);
    d^.tok_dist[d^.ntok] := QM_UINT16(dist);
    Inc(d^.ntok);

    if (dist = 0) then
        Inc(d^.lit_freq[len_or_lit])
    else
    begin
        Inc(d^.lit_freq[257 + QM_TIF_LenCode(len_or_lit)]);
        Inc(d^.dist_freq[QM_TIF_DistCode(dist)]);
    end;
end;

(* zlib stream (RFC 1950) with the built-in deflate. *)
function QM_TIF_ZEncode(
    var buf         : QM_TIF_BUF;
    p               : PQM_UINT8;
    n               : QM_TIF_SIZE;
    level           : QM_ULONG
    ) : QM_RESULT;
const
    cfg : array [0..9, 0..3] of QM_UINT16 =
        (   (* good, lazy, nice, chain *)
            (0,0,0,0), (4,4,8,4), (4,5,16,8), (4,6,32,32), (4,4,16,16),
            (8,16,32,32), (8,16,128,128), (8,32,128,256), (32,128,258,1024), (32,258,258,4096)
        );
var
    d               : PQM_TIF_DEFLATE;
    pos             : QM_TIF_SIZE;
    block_start     : QM_TIF_SIZE;
    lazy_max, nice  : QM_ULONG;
    good, chain0    : QM_ULONG;
    lazy            : Boolean;
    hdr             : array [0..1] of QM_UINT8;
    at_             : QM_TIF_SIZE;
    chunk           : QM_TIF_SIZE;
    fin             : Integer;
    prev_len        : QM_ULONG;
    prev_dist       : QM_ULONG;
    have_prev       : Boolean;
    len, dist       : QM_ULONG;
    chain           : QM_ULONG;
    end_            : QM_TIF_SIZE;
    k               : QM_ULONG;
    ad              : QM_UINT32;
begin
    if (level > 9) then
        level := 9;

    lazy_max    := cfg[level][1];
    nice        := cfg[level][2];
    good        := cfg[level][0];
    chain0      := cfg[level][3];
    lazy        := (level >= 4);

    pos         := 0;
    block_start := 0;

    if (QM_UINT64(n) > QM_UINT64($FFFFFFF0)) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_OVERFLOW;
        Exit;
    end;

    d := QM_TIF_Alloc(SizeOf(QM_TIF_DEFLATE), True);

    if (d = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
        Exit;
    end;

    try
        d^.p_out := @buf;

        hdr[0] := $78;

        if (level <= 1) then
            hdr[1] := $01
        else
        if (level <= 5) then
            hdr[1] := $5E
        else
        if (level = 6) then
            hdr[1] := $9C
        else
            hdr[1] := $DA;

        QM_TIF_BufPut(buf, @hdr[0], 2);

        if (level = 0) or (n = 0) then
        begin
            (* stored blocks only *)
            at_ := 0;

            repeat
                if ((n - at_) > 65535) then
                    chunk := 65535
                else
                    chunk := n - at_;

                if ((at_ + chunk) >= n) then
                    fin := 1
                else
                    fin := 0;

                QM_TIF_DfPut(d, QM_UINT32(fin), 1);
                QM_TIF_DfPut(d, 0, 2);
                QM_TIF_DfAlign(d);
                QM_TIF_BufByte(buf, QM_UINT8(chunk and 255));
                QM_TIF_BufByte(buf, QM_UINT8(chunk shr 8));
                QM_TIF_BufByte(buf, QM_UINT8((not chunk) and 255));
                QM_TIF_BufByte(buf, QM_UINT8(((not chunk) shr 8) and 255));
                QM_TIF_BufPut(buf, p + at_, chunk);
                Inc(at_, chunk);
            until (at_ >= n);
        end
        else
        begin
            prev_len    := 0;
            prev_dist   := 0;
            have_prev   := False;

            while (pos < n) do
            begin
                len     := 0;
                dist    := 0;

                if (d^.ntok >= (QM_TIF_MAX_TOKENS - 4)) then
                begin
                    (* the byte before pos is still pending when have_prev is set *)
                    if (have_prev) then
                        end_ := pos - 1
                    else
                        end_ := pos;

                    QM_TIF_DfFlushBlock(d, p + block_start, end_ - block_start, 0);
                    block_start := end_;
                    d^.ntok := 0;
                    FillChar(d^.lit_freq, SizeOf(d^.lit_freq), 0);
                    FillChar(d^.dist_freq, SizeOf(d^.dist_freq), 0);
                end;

                if ((pos + 3) <= n) then
                begin
                    chain := chain0;

                    if (prev_len >= good) then
                        chain := chain shr 2;

                    if (not lazy) or (prev_len < lazy_max) then
                    begin
                        if (lazy) then
                            len := QM_TIF_LongestMatch(d, p, n, pos, prev_len, nice, chain, dist)
                        else
                            len := QM_TIF_LongestMatch(d, p, n, pos, 0, nice, chain, dist);
                    end;
                end;

                if (not lazy) then
                begin
                    if (len >= 3) then
                    begin
                        QM_TIF_AddToken(d, len, dist);

                        k := 0;
                        while (k < len) do
                        begin
                            QM_TIF_Insert(d, p, n, pos + k);
                            Inc(k);
                        end;

                        Inc(pos, len);
                    end
                    else
                    begin
                        QM_TIF_AddToken(d, p[pos], 0);
                        QM_TIF_Insert(d, p, n, pos);
                        Inc(pos);
                    end;
                end
                else
                begin
                    (* lazy matching: a match found one byte later may be longer *)
                    if (have_prev) and (prev_len >= 3) and (len <= prev_len) then
                    begin
                        QM_TIF_AddToken(d, prev_len, prev_dist);

                        (* pos - 1 is already inserted; insert the rest of the match *)
                        k := 1;
                        while (k < prev_len) do
                        begin
                            QM_TIF_Insert(d, p, n, pos - 1 + k);
                            Inc(k);
                        end;

                        pos := pos - 1 + prev_len;
                        have_prev := False;
                        prev_len := 0;
                        prev_dist := 0;
                    end
                    else
                    begin
                        if (have_prev) then
                            QM_TIF_AddToken(d, p[pos - 1], 0);

                        QM_TIF_Insert(d, p, n, pos);
                        have_prev := True;

                        if (len >= 3) then
                            prev_len := len
                        else
                            prev_len := 0;

                        prev_dist := dist;
                        Inc(pos);
                    end;
                end;
            end;

            if (lazy) and (have_prev) then
            begin
                QM_TIF_AddToken(d, p[pos - 1], 0);
             (* have_prev := False; // never used *)
            end;

            QM_TIF_DfFlushBlock(d, p + block_start, pos - block_start, 1);
        end;

        QM_TIF_DfAlign(d);

        ad := QM_TIF_Adler32(1, p, n);

        QM_TIF_BufByte(buf, QM_UINT8(ad shr 24));
        QM_TIF_BufByte(buf, QM_UINT8(ad shr 16));
        QM_TIF_BufByte(buf, QM_UINT8(ad shr 8));
        QM_TIF_BufByte(buf, QM_UINT8(ad));
    finally
        FreeMem(d);
    end;

    if (buf.failed) then
        Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY
    else
        Result := QM_OK;
end;

(*===========================================================*)
(* Save options                                              *)
(*===========================================================*)

function QMAppImgIO_TIF_SaveOptions_Init
    (
        p_Out_Options               : PQMAPPIMGIO_TIF_SAVE_OPTIONS
    )                               : QM_RESULT; stdcall;
begin
    if (p_Out_Options = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_NULL_POINTER;
        Exit;
    end;

    FillChar(p_Out_Options^, SizeOf(p_Out_Options^), 0);

    p_Out_Options^.Compression          := QMAPPIMGIO_TIF_COMPRESSION_NONE;
    p_Out_Options^.Predictor            := QMAPPIMGIO_TIF_PREDICTOR_AUTO;
    p_Out_Options^.CompressionLevel     := 0;
    p_Out_Options^.RowsPerStrip         := 0;
    p_Out_Options^.BitsPerSample        := 0;
    p_Out_Options^.ByteOrder            := QMAPPIMGIO_TIF_BYTEORDER_LITTLE;
    p_Out_Options^.BigTIFF              := QMAPPIMGIO_TIF_BIGTIFF_AUTO;
    p_Out_Options^.AlphaPremultiplied   := QM_FALSE;
    p_Out_Options^.Orientation          := 0;
    p_Out_Options^.WriteResolution      := QM_FALSE;
    p_Out_Options^.XResolution          := 72.0;
    p_Out_Options^.YResolution          := 72.0;
    p_Out_Options^.ResolutionUnit       := 2;

    Result := QM_OK;
end;

function QM_TIF_ValidateImageForSave(
    p_Image         : PQMAPPIMGIO_TIF_IMAGE_RES
    ) : QM_RESULT;
var
    y               : QM_ULONG;
    img_H           : QM_ULONG;
begin
    if (p_Image = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    if (not QM_TIF_ValidDimensions(p_Image^.Desc.Width, p_Image^.Desc.Height)) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    if (QMAppImgIO_TIF_PixFmt_GetPixelSize(p_Image^.Desc.Format) = 0) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
        Exit;
    end;

    if (p_Image^.pp_Scanline = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    img_H := p_Image^.Desc.Height;

    y := 0;
    while (y < img_H) do
    begin
        if (p_Image^.pp_Scanline[y] = QM_NULL) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
            Exit;
        end;

        Inc(y);
    end;

    Result := QM_OK;
end;

(* Everything decided about the file before the pixels are converted. *)
type
    QM_TIF_SAVEPLAN = record
        opt                 : QMAPPIMGIO_TIF_SAVE_OPTIONS;
        W, H                : QM_ULONG;
        spp                 : QM_ULONG;         (* samples per pixel *)
        dclass              : Integer;          (* 0 unsigned, 1 signed integer, 2 float *)
        dbytes              : Integer;          (* bytes of one in-memory sample: 1, 2, 4 or 8 *)
        native_bits         : QM_ULONG;         (* 8, 16, 32 or 64 *)
        bps                 : QM_ULONG;         (* bits per sample in the file *)
        gray, alpha         : Boolean;
        be                  : Boolean;          (* file byte order *)
        comp                : QM_ULONG;         (* TIFF compression code *)
        pred                : QM_ULONG;         (* 1, 2 or 3 *)
        level               : QM_ULONG;
        row_bytes           : QM_TIF_SIZE;
        rps                 : QM_ULONG;
        n_strips            : QM_ULONG;
    end;

function QM_TIF_AsciiOk(
    p               : PQM_ACHAR
    ) : Boolean;
var
    n               : QM_TIF_SIZE;
begin
    Result := True;

    if (p = QM_NULL) then
        Exit;

    n := 0;

    while (p[n] <> #0) do
    begin
        if (Ord(p[n]) >= 128) then
        begin
            Result := False;
            Exit;
        end;

        Inc(n);

        if (n > 60000) then
        begin
            Result := False;
            Exit;
        end;
    end;
end;

function QM_TIF_MakeSavePlan(
    p_Image         : PQMAPPIMGIO_TIF_IMAGE_RES;
    p_Options       : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
    var sp          : QM_TIF_SAVEPLAN
    ) : QM_RESULT;
var
    fmt             : QMAPPIMGIO_TIF_PIXEL_FORMAT;
    fi              : QM_TIF_FMTINFO;
    k               : QM_ULONG;
    rb              : QM_UINT64;
    r               : QM_UINT64;
begin
    fmt := p_Image^.Desc.Format;

    FillChar(sp, SizeOf(sp), 0);

    if (p_Options <> QM_NULL) then
        sp.opt := p_Options^
    else
        QMAppImgIO_TIF_SaveOptions_Init(@sp.opt);

    if (QM_ULONG(sp.opt.Compression) > 3) or (QM_ULONG(sp.opt.Predictor) > 3) or
       (sp.opt.CompressionLevel > 9) or
       (QM_ULONG(sp.opt.ByteOrder) > 1) or (QM_ULONG(sp.opt.BigTIFF) > 2) or
       (sp.opt.Orientation > 8) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    for k := 0 to 3 do
    begin
        if (sp.opt.Reserved[k] <> 0) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
            Exit;
        end;
    end;

    if (QM_BoolIs(sp.opt.WriteResolution)) then
    begin
        if (not ((sp.opt.XResolution > 0.0) and (sp.opt.XResolution < 1e12) and
                 (sp.opt.YResolution > 0.0) and (sp.opt.YResolution < 1e12))) or
           (sp.opt.ResolutionUnit < 1) or (sp.opt.ResolutionUnit > 3) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
            Exit;
        end;
    end;

    if (sp.opt.p_ICCProfile <> QM_NULL) then
    begin
        if (sp.opt.ICCProfileSize < 128) or (sp.opt.ICCProfileSize > $7FFFFFFF) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
            Exit;
        end;
    end
    else
    if (sp.opt.ICCProfileSize <> 0) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    if (not QM_TIF_AsciiOk(sp.opt.p_Software)) or
       (not QM_TIF_AsciiOk(sp.opt.p_ImageDescription)) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    sp.W    := p_Image^.Desc.Width;
    sp.H    := p_Image^.Desc.Height;
    sp.spp  := QM_TIF_FormatChannels(fmt);

    QM_TIF_FormatInfo(fmt, fi);

    sp.dclass       := fi.cls;
    sp.dbytes       := fi.bytes;

    sp.native_bits  := QM_TIF_FormatSampleSize(fmt) * 8;
    sp.gray         := (sp.spp <= 2);
    sp.alpha        := (sp.spp = 2) or (sp.spp = 4);
    sp.be           := (sp.opt.ByteOrder = QMAPPIMGIO_TIF_BYTEORDER_BIG);

    (* bits per sample *)
    if (sp.opt.BitsPerSample = 0) then
        sp.bps := sp.native_bits
    else
    if (sp.dclass = 2) then
    begin
        (* half, float or double, whatever the in-memory format is *)
        if (sp.opt.BitsPerSample <> 16) and (sp.opt.BitsPerSample <> 32) and
           (sp.opt.BitsPerSample <> 64) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
            Exit;
        end;

        sp.bps := sp.opt.BitsPerSample;
    end
    else
    begin
        if (sp.opt.BitsPerSample < 1) or (sp.opt.BitsPerSample > sp.native_bits) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
            Exit;
        end;

        sp.bps := sp.opt.BitsPerSample;
    end;

    case sp.opt.Compression of
        QMAPPIMGIO_TIF_COMPRESSION_PACKBITS : sp.comp := 32773;
        QMAPPIMGIO_TIF_COMPRESSION_LZW      : sp.comp := 5;
        QMAPPIMGIO_TIF_COMPRESSION_DEFLATE  : sp.comp := 8;
    else
        sp.comp := 1;
    end;

    if (sp.opt.CompressionLevel = 0) then
        sp.level := 6
    else
        sp.level := sp.opt.CompressionLevel;

    (* predictor *)
    case sp.opt.Predictor of
        QMAPPIMGIO_TIF_PREDICTOR_AUTO :
            begin
                sp.pred := 1;

                if (sp.comp = 5) or (sp.comp = 8) then
                begin
                    if (sp.dclass = 2) then
                        sp.pred := 3
                    else
                    if (sp.bps = 8) or (sp.bps = 16) or (sp.bps = 32) or (sp.bps = 64) then
                        sp.pred := 2;
                end;
            end;

        QMAPPIMGIO_TIF_PREDICTOR_NONE :
            sp.pred := 1;

        QMAPPIMGIO_TIF_PREDICTOR_HORIZONTAL :
            begin
                if (sp.dclass = 2) or
                   ((sp.bps <> 8) and (sp.bps <> 16) and (sp.bps <> 32) and (sp.bps <> 64)) or
                   ((sp.comp <> 5) and (sp.comp <> 8)) then
                begin
                    Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
                    Exit;
                end;

                sp.pred := 2;
            end;
    else
        if (sp.dclass <> 2) or ((sp.comp <> 5) and (sp.comp <> 8)) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
            Exit;
        end;

        sp.pred := 3;
    end;

    rb := (QM_UINT64(sp.W) * sp.spp * sp.bps + 7) div 8;

    if (rb > QM_UINT64(High(QM_TIF_SIZE))) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_OVERFLOW;
        Exit;
    end;

    sp.row_bytes := QM_TIF_SIZE(rb);

    if (sp.opt.RowsPerStrip <> 0) then
    begin
        if (sp.opt.RowsPerStrip > sp.H) then
            sp.rps := sp.H
        else
            sp.rps := sp.opt.RowsPerStrip;

        if ((QM_UINT64(sp.rps) * sp.row_bytes) > QM_UINT64($FFFFFFF0)) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
            Exit;
        end;
    end
    else
    begin
        if (sp.row_bytes <> 0) then
            r := 65536 div sp.row_bytes
        else
            r := 65536;

        if (r < 1) then
            r := 1;

        if (r > sp.H) then
            sp.rps := sp.H
        else
            sp.rps := QM_ULONG(r);
    end;

    sp.n_strips := QM_ULONG((QM_UINT64(sp.H) + sp.rps - 1) div sp.rps);

    Result := QM_OK;
end;

(*===========================================================*)
(* Rows                                                      *)
(*===========================================================*)

procedure QM_TIF_Put16(
    q               : PQM_UINT8;
    v               : QM_UINT32;
    be              : Boolean
    );
begin
    if (be) then
    begin
        q[0] := QM_UINT8(v shr 8);
        q[1] := QM_UINT8(v);
    end
    else
    begin
        q[0] := QM_UINT8(v);
        q[1] := QM_UINT8(v shr 8);
    end;
end;

procedure QM_TIF_Put32(
    q               : PQM_UINT8;
    v               : QM_UINT32;
    be              : Boolean
    );
begin
    if (be) then
    begin
        q[0] := QM_UINT8(v shr 24);
        q[1] := QM_UINT8(v shr 16);
        q[2] := QM_UINT8(v shr 8);
        q[3] := QM_UINT8(v);
    end
    else
    begin
        q[0] := QM_UINT8(v);
        q[1] := QM_UINT8(v shr 8);
        q[2] := QM_UINT8(v shr 16);
        q[3] := QM_UINT8(v shr 24);
    end;
end;

(* Image row -> file row (samples in file byte order, bit-packed if needed). *)
procedure QM_TIF_BuildRow(
    const sp        : QM_TIF_SAVEPLAN;
    p_src           : PQM_UINT8;
    p_out           : PQM_UINT8
    );
var
    count           : QM_TIF_SIZE;
    mb, es, b       : QM_ULONG;
    i               : QM_TIF_SIZE;
    v               : QM_UINT64;
    bits32          : QM_UINT32;
    w16             : QM_UINT16;
    w32             : QM_UINT32;
begin
    count   := QM_TIF_SIZE(sp.W) * sp.spp;
    es      := QM_ULONG(sp.dbytes);
    mb      := es * 8;                                  (* bits of an in-memory sample *)

    if (sp.bps = mb) then
    begin
        (* same bits (and for floats the same width): only the byte order may differ *)
        if (es = 1) or (sp.be <> QM_TIF_IsLittleEndian) then
            Move(p_src^, p_out^, count * es)
        else
        begin
            i := 0;
            while (i < count) do
            begin
                b := 0;
                while (b < es) do
                begin
                    p_out[es * i + b] := p_src[es * i + (es - 1 - b)];
                    Inc(b);
                end;

                Inc(i);
            end;
        end;

        Exit;
    end;

    (* another number of bits: convert, then pack *)
    FillChar(p_out^, sp.row_bytes, 0);

    i := 0;
    while (i < count) do
    begin
        if (sp.dclass = 2) then
        begin
            (* float <-> double <-> half, through the bits only *)
            if (mb = 32) then
            begin
                Move((p_src + 4 * i)^, bits32, 4);

                if (sp.bps = 64) then
                    v := QM_TIF_FloatToDoubleBits(bits32)
                else
                    v := QM_TIF_FloatToHalfBits(bits32);
            end
            else
            begin
                Move((p_src + 8 * i)^, v, 8);

                bits32 := QM_TIF_DoubleToFloatBits(v);

                if (sp.bps = 32) then
                    v := bits32
                else
                    v := QM_TIF_FloatToHalfBits(bits32);
            end;
        end
        else
        begin
            case es of
                1 :
                    v := p_src[i];

                2 :
                    begin
                        Move((p_src + 2 * i)^, w16, 2);
                        v := w16;
                    end;

                4 :
                    begin
                        Move((p_src + 4 * i)^, w32, 4);
                        v := w32;
                    end;
            else
                Move((p_src + 8 * i)^, v, 8);
            end;

            if (sp.dclass = 1) then
                v := QM_TIF_SignedRescale(v, mb, sp.bps)
            else
                v := QM_TIF_Rescale(v, QM_TIF_BitMask(mb), QM_TIF_BitMask(sp.bps));
        end;

        QM_TIF_PutSample(p_out, i, sp.bps, sp.be, v);

        Inc(i);
    end;
end;

(* Predictor 2: differences between neighbouring pixels (inverse of the reader). *)
procedure QM_TIF_DoPredictor2(
    p_row           : PQM_UINT8;
    n               : QM_ULONG;
    cspp            : QM_ULONG;
    bps             : QM_ULONG;
    be              : Boolean
    );
var
    i               : QM_UINT64;
    mask            : QM_UINT64;
    a, b            : QM_UINT64;
begin
    i := QM_UINT64(n) * cspp;

    if (bps = 8) then
    begin
        while (i > cspp) do
        begin
            Dec(i);
            p_row[QM_TIF_SIZE(i)] := QM_UINT8(p_row[QM_TIF_SIZE(i)] - p_row[QM_TIF_SIZE(i - cspp)]);
        end;
    end
    else
    begin
        mask := QM_TIF_BitMask(bps);

        while (i > cspp) do
        begin
            Dec(i);

            a := QM_TIF_GetSample(p_row, i, bps, be);
            b := QM_TIF_GetSample(p_row, i - cspp, bps, be);

            QM_TIF_PutSample(p_row, i, bps, be, (a - b) and mask);
        end;
    end;
end;

(* Predictor 3 for float rows (16, 32 or 64 bit) given in file byte order. *)
procedure QM_TIF_DoPredictor3(
    p_row           : PQM_UINT8;
    p_tmp           : PQM_UINT8;
    n               : QM_ULONG;
    cspp            : QM_ULONG;
    bps             : QM_ULONG;
    be              : Boolean
    );
var
    nb              : QM_TIF_SIZE;
    wc, cc          : QM_TIF_SIZE;
    s, i, b         : QM_TIF_SIZE;
    bits            : QM_UINT64;
begin
    nb := bps div 8;
    wc := QM_TIF_SIZE(n) * cspp;
    cc := wc * nb;

    s := 0;
    while (s < wc) do
    begin
        bits := QM_TIF_GetSample(p_row, s, bps, be);

        b := 0;
        while (b < nb) do
        begin
            p_tmp[b * wc + s] := QM_UINT8(bits shr (8 * (nb - 1 - b)));
            Inc(b);
        end;

        Inc(s);
    end;

    i := cc;
    while (i > cspp) do
    begin
        Dec(i);
        p_tmp[i] := QM_UINT8(p_tmp[i] - p_tmp[i - cspp]);
    end;

    Move(p_tmp^, p_row^, cc);
end;

(*===========================================================*)
(* Encoder                                                   *)
(*===========================================================*)

type
    QM_TIF_ENTRY_OUT = record
        tag, etype          : QM_ULONG;
        count               : QM_UINT64;
        value               : QM_TIF_BUF;       (* the value bytes, in file byte order *)
    end;

procedure QM_TIF_VPut16(
    var b           : QM_TIF_BUF;
    v               : QM_UINT32;
    be              : Boolean
    );
var
    q               : array [0..1] of QM_UINT8;
begin
    QM_TIF_Put16(@q[0], v, be);
    QM_TIF_BufPut(b, @q[0], 2);
end;

procedure QM_TIF_VPut32(
    var b           : QM_TIF_BUF;
    v               : QM_UINT32;
    be              : Boolean
    );
var
    q               : array [0..3] of QM_UINT8;
begin
    QM_TIF_Put32(@q[0], v, be);
    QM_TIF_BufPut(b, @q[0], 4);
end;

procedure QM_TIF_VPut64(
    var b           : QM_TIF_BUF;
    v               : QM_UINT64;
    be              : Boolean
    );
begin
    if (be) then
    begin
        QM_TIF_VPut32(b, QM_UINT32(v shr 32), be);
        QM_TIF_VPut32(b, QM_UINT32(v), be);
    end
    else
    begin
        QM_TIF_VPut32(b, QM_UINT32(v), be);
        QM_TIF_VPut32(b, QM_UINT32(v shr 32), be);
    end;
end;

procedure QM_TIF_PutRational(
    var b           : QM_TIF_BUF;
    v               : Double;
    be              : Boolean
    );
var
    den             : QM_UINT32;
begin
    den := 1000000;

    if ((v * den) > 4.0e9) then
        den := 1000;

    if ((v * den) > 4.0e9) then
        den := 1;

    QM_TIF_VPut32(b, QM_UINT32(Trunc(v * den + 0.5)), be);
    QM_TIF_VPut32(b, den, be);
end;

(* Assembles the file (header, strips, values, directory). *)
function QM_TIF_Assemble(
    const sp        : QM_TIF_SAVEPLAN;
    p_data          : PQM_UINT8;
    data_len        : QM_TIF_SIZE;
    p_strip_off     : PQM_UINT64;       (* relative to the start of the data *)
    p_strip_cnt     : PQM_UINT64;
    big             : Boolean;
    var out_        : QM_TIF_BUF
    ) : QM_RESULT;
var
    be              : Boolean;
    hdr             : QM_TIF_SIZE;
    inl             : QM_TIF_SIZE;
    e               : array [0..23] of QM_TIF_ENTRY_OUT;
    ne              : QM_ULONG;
    i, k            : QM_ULONG;
    ex              : QM_TIF_BUF;
    ex_base         : QM_TIF_SIZE;
    ifd_off         : QM_TIF_SIZE;
    ifd_size        : QM_TIF_SIZE;
    limit           : QM_UINT64;
    v               : PQM_TIF_BUF;
    n               : QM_TIF_SIZE;
    off             : QM_UINT64;
    pad             : QM_TIF_SIZE;
    h               : array [0..15] of QM_UINT8;
    d               : QM_TIF_BUF;
    field           : array [0..7] of QM_UINT8;

    function NewEntry(
        t               : QM_ULONG;
        ty              : QM_ULONG;
        cnt             : QM_UINT64
        ) : PQM_TIF_BUF;
    begin
        e[ne].tag   := t;
        e[ne].etype := ty;
        e[ne].count := cnt;
        Result := @e[ne].value;
        Inc(ne);
    end;

begin
    be  := sp.be;
    ne  := 0;

    if (big) then
    begin
        hdr     := 16;
        inl     := 8;
        limit   := High(QM_UINT64);
    end
    else
    begin
        hdr     := 8;
        inl     := 4;
        limit   := $FFFFFFFF;
    end;

    FillChar(e, SizeOf(e), 0);
    FillChar(ex, SizeOf(ex), 0);

    Result := QM_OK;

    try
        v := NewEntry(256, 4, 1);  QM_TIF_VPut32(v^, sp.W, be);
        v := NewEntry(257, 4, 1);  QM_TIF_VPut32(v^, sp.H, be);

        v := NewEntry(258, 3, sp.spp);

        for k := 0 to sp.spp - 1 do
            QM_TIF_VPut16(v^, sp.bps, be);

        v := NewEntry(259, 3, 1);  QM_TIF_VPut16(v^, sp.comp, be);

        if (sp.gray) then
        begin
            v := NewEntry(262, 3, 1);  QM_TIF_VPut16(v^, 1, be);
        end
        else
        begin
            v := NewEntry(262, 3, 1);  QM_TIF_VPut16(v^, 2, be);
        end;

        if (sp.opt.p_ImageDescription <> QM_NULL) then
        begin
            n := QM_TIF_StrLen(PAnsiChar(sp.opt.p_ImageDescription)) + 1;

            v := NewEntry(270, 2, n);
            QM_TIF_BufPut(v^, sp.opt.p_ImageDescription, n);
        end;

        if (big) then
            v := NewEntry(273, 16, sp.n_strips)
        else
            v := NewEntry(273, 4, sp.n_strips);

        i := 0;
        while (i < sp.n_strips) do
        begin
            off := QM_UINT64(hdr) + p_strip_off[i];

            if (big) then
                QM_TIF_VPut64(v^, off, be)
            else
                QM_TIF_VPut32(v^, QM_UINT32(off), be);

            Inc(i);
        end;

        if (sp.opt.Orientation <> 0) then
        begin
            v := NewEntry(274, 3, 1);  QM_TIF_VPut16(v^, sp.opt.Orientation, be);
        end;

        v := NewEntry(277, 3, 1);  QM_TIF_VPut16(v^, sp.spp, be);
        v := NewEntry(278, 4, 1);  QM_TIF_VPut32(v^, sp.rps, be);

        if (big) then
            v := NewEntry(279, 16, sp.n_strips)
        else
            v := NewEntry(279, 4, sp.n_strips);

        i := 0;
        while (i < sp.n_strips) do
        begin
            if (big) then
                QM_TIF_VPut64(v^, p_strip_cnt[i], be)
            else
                QM_TIF_VPut32(v^, QM_UINT32(p_strip_cnt[i]), be);

            Inc(i);
        end;

        if (QM_BoolIs(sp.opt.WriteResolution)) then
        begin
            v := NewEntry(282, 5, 1);  QM_TIF_PutRational(v^, sp.opt.XResolution, be);
            v := NewEntry(283, 5, 1);  QM_TIF_PutRational(v^, sp.opt.YResolution, be);
        end;

        v := NewEntry(284, 3, 1);  QM_TIF_VPut16(v^, 1, be);

        if (QM_BoolIs(sp.opt.WriteResolution)) then
        begin
            v := NewEntry(296, 3, 1);  QM_TIF_VPut16(v^, sp.opt.ResolutionUnit, be);
        end;

        if (sp.opt.p_Software <> QM_NULL) then
        begin
            n := QM_TIF_StrLen(PAnsiChar(sp.opt.p_Software)) + 1;

            v := NewEntry(305, 2, n);
            QM_TIF_BufPut(v^, sp.opt.p_Software, n);
        end;

        if (sp.pred <> 1) then
        begin
            v := NewEntry(317, 3, 1);  QM_TIF_VPut16(v^, sp.pred, be);
        end;

        if (sp.alpha) then
        begin
            v := NewEntry(338, 3, 1);

            if (QM_BoolIs(sp.opt.AlphaPremultiplied)) then
                QM_TIF_VPut16(v^, 1, be)
            else
                QM_TIF_VPut16(v^, 2, be);
        end;

        if (sp.dclass <> 0) then
        begin
            v := NewEntry(339, 3, sp.spp);

            for k := 0 to sp.spp - 1 do
            begin
                if (sp.dclass = 1) then
                    QM_TIF_VPut16(v^, 2, be)            (* 2 signed *)
                else
                    QM_TIF_VPut16(v^, 3, be);           (* 3 IEEE float *)
            end;
        end;

        if (sp.opt.p_ICCProfile <> QM_NULL) then
        begin
            v := NewEntry(34675, 7, sp.opt.ICCProfileSize);
            QM_TIF_BufPut(v^, sp.opt.p_ICCProfile, sp.opt.ICCProfileSize);
        end;

        (* values that do not fit into the entry go after the strips *)
        ex_base := hdr + data_len;

        i := 0;
        while (i < ne) do
        begin
            if (e[i].value.failed) then
            begin
                Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
                Exit;
            end;

            if (e[i].value.len > inl) then
            begin
                pad := (ex.len and 1);

                if (pad <> 0) then
                    QM_TIF_BufByte(ex, 0);

                (* remember where the value went: reuse cap of the buffer as offset *)
                e[i].value.cap := ex_base + ex.len;   (* offset of the value (cap is free now) *)
                QM_TIF_BufPut(ex, e[i].value.p, e[i].value.len);
            end;

            Inc(i);
        end;

        if (ex.failed) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
            Exit;
        end;

        ifd_off := ex_base + ex.len;

        if ((ifd_off and 1) <> 0) then
        begin
            QM_TIF_BufByte(ex, 0);
            Inc(ifd_off);
        end;

        if (big) then
            ifd_size := 8 + QM_TIF_SIZE(ne) * 20 + 8
        else
            ifd_size := 2 + QM_TIF_SIZE(ne) * 12 + 4;

        if ((QM_UINT64(ifd_off) + ifd_size) > limit) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OVERFLOW;
            Exit;
        end;

        (* the file *)
        QM_TIF_BufReserve(out_, hdr + data_len + ex.len + ifd_size);

        if (out_.failed) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
            Exit;
        end;

        FillChar(h, SizeOf(h), 0);

        if (be) then
        begin
            h[0] := Ord('M');
            h[1] := Ord('M');
        end
        else
        begin
            h[0] := Ord('I');
            h[1] := Ord('I');
        end;

        if (big) then
            QM_TIF_Put16(@h[2], 43, be)
        else
            QM_TIF_Put16(@h[2], 42, be);

        if (big) then
        begin
            QM_TIF_Put16(@h[4], 8, be);
            QM_TIF_Put16(@h[6], 0, be);

            if (be) then
            begin
                QM_TIF_Put32(@h[8], QM_UINT32(QM_UINT64(ifd_off) shr 32), be);
                QM_TIF_Put32(@h[12], QM_UINT32(ifd_off), be);
            end
            else
            begin
                QM_TIF_Put32(@h[8], QM_UINT32(ifd_off), be);
                QM_TIF_Put32(@h[12], QM_UINT32(QM_UINT64(ifd_off) shr 32), be);
            end;
        end
        else
            QM_TIF_Put32(@h[4], QM_UINT32(ifd_off), be);

        QM_TIF_BufPut(out_, @h[0], hdr);

        QM_TIF_BufPut(out_, p_data, data_len);
        QM_TIF_BufPut(out_, ex.p, ex.len);

        (* directory *)
        FillChar(d, SizeOf(d), 0);

        try
            if (big) then
                QM_TIF_VPut64(d, ne, be)
            else
                QM_TIF_VPut16(d, ne, be);

            i := 0;
            while (i < ne) do
            begin
                FillChar(field, SizeOf(field), 0);

                QM_TIF_VPut16(d, e[i].tag, be);
                QM_TIF_VPut16(d, e[i].etype, be);

                if (big) then
                    QM_TIF_VPut64(d, e[i].count, be)
                else
                    QM_TIF_VPut32(d, QM_UINT32(e[i].count), be);

                if (e[i].value.len <= inl) then
                begin
                    Move(e[i].value.p^, field[0], e[i].value.len);
                    QM_TIF_BufPut(d, @field[0], inl);
                end
                else
                if (big) then
                    QM_TIF_VPut64(d, e[i].value.cap, be)
                else
                    QM_TIF_VPut32(d, QM_UINT32(e[i].value.cap), be);

                Inc(i);
            end;

            QM_TIF_VPut32(d, 0, be);            (* next IFD: none *)

            if (big) then
                QM_TIF_VPut32(d, 0, be);

            if (d.failed) then
                Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY
            else
                QM_TIF_BufPut(out_, d.p, d.len);
        finally
            QM_TIF_BufFree(d);
        end;

        if (out_.failed) then
            Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
    finally
        i := 0;
        while (i < ne) do
        begin
            QM_TIF_BufFree(e[i].value);
            Inc(i);
        end;

        QM_TIF_BufFree(ex);
    end;
end;

function QM_TIF_EncodeMemory(
    p_Image         : PQMAPPIMGIO_TIF_IMAGE_RES;
    p_Options       : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
    var p_Out_Data  : PQM_UINT8;
    var Out_Size    : QM_TIF_SIZE
    ) : QM_RESULT;
var
    sp              : QM_TIF_SAVEPLAN;
    p_raw           : PQM_UINT8;
    p_tmp           : PQM_UINT8;
    p_off           : PQM_UINT64;
    p_cnt           : PQM_UINT64;
    data, out_      : QM_TIF_BUF;
    s               : QM_ULONG;
    raw_max         : QM_TIF_SIZE;
    strips_bytes    : QM_TIF_SIZE;
    big             : Boolean;
    r               : QM_ULONG;
    y0, rows        : QM_ULONG;
    start           : QM_TIF_SIZE;
    p_row           : PQM_UINT8;
begin
    p_Out_Data  := QM_NULL;
    Out_Size    := 0;

    Result := QM_TIF_ValidateImageForSave(p_Image);

    if (Result <> QM_OK) then
        Exit;

    Result := QM_TIF_MakeSavePlan(p_Image, p_Options, sp);

    if (Result <> QM_OK) then
        Exit;

    FillChar(data, SizeOf(data), 0);
    FillChar(out_, SizeOf(out_), 0);

    p_raw   := QM_NULL;
    p_tmp   := QM_NULL;
    p_off   := QM_NULL;
    p_cnt   := QM_NULL;

    try
        if (not QM_TIF_MulSize(sp.row_bytes, QM_TIF_SIZE(sp.rps), raw_max)) or
           (not QM_TIF_MulSize(QM_TIF_SIZE(sp.n_strips), SizeOf(QM_UINT64), strips_bytes)) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OVERFLOW;
            Exit;
        end;

        p_raw := QM_TIF_Alloc(raw_max, False);
        p_tmp := QM_TIF_Alloc(sp.row_bytes, False);
        p_off := QM_TIF_Alloc(strips_bytes, False);
        p_cnt := QM_TIF_Alloc(strips_bytes, False);

        if (p_raw = QM_NULL) or (p_tmp = QM_NULL) or (p_off = QM_NULL) or (p_cnt = QM_NULL) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;
            Exit;
        end;

        s := 0;
        while (s < sp.n_strips) do
        begin
            y0 := s * sp.rps;

            if ((QM_UINT64(y0) + sp.rps) > sp.H) then
                rows := sp.H - y0
            else
                rows := sp.rps;

            start := data.len;

            r := 0;
            while (r < rows) do
            begin
                p_row := p_raw + (QM_TIF_SIZE(r) * sp.row_bytes);

                QM_TIF_BuildRow(sp, PQM_UINT8(p_Image^.pp_Scanline[y0 + r]), p_row);

                if (sp.pred = 2) then
                    QM_TIF_DoPredictor2(p_row, sp.W, sp.spp, sp.bps, sp.be)
                else
                if (sp.pred = 3) then
                    QM_TIF_DoPredictor3(p_row, p_tmp, sp.W, sp.spp, sp.bps, sp.be);

                Inc(r);
            end;

            case sp.comp of
                32773 :
                    begin
                        r := 0;
                        while (r < rows) do
                        begin
                            QM_TIF_PackBitsEncode(data, p_raw + (QM_TIF_SIZE(r) * sp.row_bytes), sp.row_bytes);
                            Inc(r);
                        end;
                    end;

                5 :
                    Result := QM_TIF_LzwEncode(data, p_raw, QM_TIF_SIZE(rows) * sp.row_bytes);

                8 :
                    Result := QM_TIF_ZEncode(data, p_raw, QM_TIF_SIZE(rows) * sp.row_bytes, sp.level);
            else
                QM_TIF_BufPut(data, p_raw, QM_TIF_SIZE(rows) * sp.row_bytes);
            end;

            if (Result <> QM_OK) or (data.failed) then
            begin
                if (Result = QM_OK) then
                    Result := QMAPPIMGIO_TIF_ERROR_OUT_OF_MEMORY;

                Exit;
            end;

            p_off[s] := start;
            p_cnt[s] := data.len - start;

            if ((data.len and 1) <> 0) then
                QM_TIF_BufByte(data, 0);          (* strips start on word boundaries *)

            Inc(s);
        end;

        (* classic TIFF unless the file does not fit in 4 GB *)
        big := (sp.opt.BigTIFF = QMAPPIMGIO_TIF_BIGTIFF_ON);

        if (not big) and (sp.opt.BigTIFF = QMAPPIMGIO_TIF_BIGTIFF_AUTO) and
           ((QM_UINT64(data.len) + QM_UINT64(sp.opt.ICCProfileSize) +
             QM_UINT64(sp.n_strips) * 8 + 65536) >= QM_UINT64($FFFFFFF0)) then
            big := True;

        Result := QM_TIF_Assemble(sp, data.p, data.len, p_off, p_cnt, big, out_);

        if (Result = QMAPPIMGIO_TIF_ERROR_OVERFLOW) and (not big) and
           (sp.opt.BigTIFF = QMAPPIMGIO_TIF_BIGTIFF_AUTO) then
        begin
            QM_TIF_BufFree(out_);
            FillChar(out_, SizeOf(out_), 0);
            Result := QM_TIF_Assemble(sp, data.p, data.len, p_off, p_cnt, True, out_);
        end;

        if (Result = QM_OK) then
        begin
            p_Out_Data  := out_.p;
            Out_Size    := out_.len;
            out_.p      := QM_NULL;
        end;
    finally
        if (p_raw <> QM_NULL) then
            FreeMem(p_raw);

        if (p_tmp <> QM_NULL) then
            FreeMem(p_tmp);

        if (p_off <> QM_NULL) then
            FreeMem(p_off);

        if (p_cnt <> QM_NULL) then
            FreeMem(p_cnt);

        QM_TIF_BufFree(data);
        QM_TIF_BufFree(out_);
    end;
end;

(*===========================================================*)
(* Load / Info / ICC / PageCount                             *)
(*===========================================================*)

function QM_TIF_Prepare(
    p_data          : PQM_UINT8;
    size            : QM_TIF_SIZE;
    page_index      : QM_ULONG;
    var f           : QM_TIF_FILE;
    var pg          : QM_TIF_PAGE;
    p_page_count    : PQM_ULONG
    ) : QM_RESULT;
var
    ifd             : QM_UINT64;
begin
    ifd := 0;

    Result := QM_TIF_OpenHeader(p_data, size, f);

    if (Result <> QM_OK) then
        Exit;

    Result := QM_TIF_FindIfd(f, page_index, ifd, p_page_count);

    if (Result <> QM_OK) then
        Exit;

    Result := QM_TIF_ParsePage(f, ifd, pg);
end;

function QMAppImgIO_TIF_PageCount_Get_FromMemory
    (
        const p_Memory              : Pointer;
        const MemorySize            : QM_SIZET;
              p_Out_PageCount       : PQM_ULONG
    )                               : QM_RESULT; stdcall;
var
    f               : QM_TIF_FILE;
    ifd             : QM_UINT64;
    pages           : QM_ULONG;
begin
    pages := 0;
    ifd   := 0;

    if (p_Out_PageCount <> QM_NULL) then
        p_Out_PageCount^ := 0;

    if (p_Memory = QM_NULL) or (p_Out_PageCount = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_OpenHeader(PQM_UINT8(p_Memory), QM_TIF_SIZE(MemorySize), f);

    if (Result <> QM_OK) then
        Exit;

    Result := QM_TIF_FindIfd(f, 0, ifd, @pages);

    if (Result <> QM_OK) then
        Exit;

    p_Out_PageCount^ := pages;

    Result := QM_OK;
end;

function QMAppImgIO_TIF_Info_Get_FromMemory
    (
        const p_Memory              : Pointer;
        const MemorySize            : QM_SIZET;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;
var
    f               : QM_TIF_FILE;
    pg              : QM_TIF_PAGE;
    pl              : QM_TIF_PLAN;
    pages           : QM_ULONG;
begin
    pages := 0;

    if (p_Out_Info <> QM_NULL) then
        FillChar(p_Out_Info^, SizeOf(p_Out_Info^), 0);

    if (p_Memory = QM_NULL) or (p_Out_Info = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_Prepare(PQM_UINT8(p_Memory), QM_TIF_SIZE(MemorySize), PageIndex, f, pg, @pages);

    if (Result <> QM_OK) then
        Exit;

    (* an unsupported page still has an info (OutputFormat = 0) *)
    if (QM_TIF_MakePlan(f, pg, pl) = QM_OK) then
        QM_TIF_FillInfo(f, pg, @pl, PageIndex, pages, p_Out_Info^)
    else
        QM_TIF_FillInfo(f, pg, QM_NULL, PageIndex, pages, p_Out_Info^);

    Result := QM_OK;
end;

function QMAppImgIO_TIF_ICCProfile_Get_FromMemory
    (
        const p_Memory              : Pointer;
        const MemorySize            : QM_SIZET;
        const PageIndex             : QM_ULONG;
              p_Out_Profile         : Pointer;
        const ProfileBufferSize     : QM_SIZET;
              p_Out_ProfileSize     : PQM_SIZET
    )                               : QM_RESULT; stdcall;
var
    f               : QM_TIF_FILE;
    pg              : QM_TIF_PAGE;
    pages           : QM_ULONG;
begin
    pages := 0;

    if (p_Out_ProfileSize <> QM_NULL) then
        p_Out_ProfileSize^ := 0;

    if (p_Memory = QM_NULL) or (p_Out_ProfileSize = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_Prepare(PQM_UINT8(p_Memory), QM_TIF_SIZE(MemorySize), PageIndex, f, pg, @pages);

    if (Result <> QM_OK) then
        Exit;

    if (pg.icc_len = 0) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_NOT_FOUND;
        Exit;
    end;

    p_Out_ProfileSize^ := QM_SIZET(pg.icc_len);

    if (p_Out_Profile = QM_NULL) or (QM_TIF_SIZE(ProfileBufferSize) < pg.icc_len) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_BUFFER_TOO_SMALL;
        Exit;
    end;

    Move((f.p + pg.icc_pos)^, PQM_UINT8(p_Out_Profile)^, pg.icc_len);

    Result := QM_OK;
end;

function QMAppImgIO_TIF_Image_Create_LoadFromMemory
    (
              pp_Out_Image          : PPQMAPPIMGIO_TIF_IMAGE;
        const p_Memory              : Pointer;
        const MemorySize            : QM_SIZET;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;
var
    f               : QM_TIF_FILE;
    pg              : QM_TIF_PAGE;
    pl              : QM_TIF_PLAN;
    desc            : QMAPPIMGIO_TIF_DESC;
    p_new           : PQMAPPIMGIO_TIF_IMAGE;
    pages           : QM_ULONG;
begin
    p_new   := QM_NULL;
    pages   := 0;

    if (p_Out_Info <> QM_NULL) then
        FillChar(p_Out_Info^, SizeOf(p_Out_Info^), 0);

    if (pp_Out_Image = QM_NULL) or (p_Memory = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_Prepare(PQM_UINT8(p_Memory), QM_TIF_SIZE(MemorySize), PageIndex, f, pg, @pages);

    if (Result <> QM_OK) then
        Exit;

    Result := QM_TIF_MakePlan(f, pg, pl);

    if (Result <> QM_OK) then
    begin
        if (p_Out_Info <> QM_NULL) then
            QM_TIF_FillInfo(f, pg, QM_NULL, PageIndex, pages, p_Out_Info^);

        Exit;
    end;

    if (p_Out_Info <> QM_NULL) then
        QM_TIF_FillInfo(f, pg, @pl, PageIndex, pages, p_Out_Info^);

    if (not QM_TIF_ValidDimensions(pg.width, pg.height)) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_UNSUPPORTED;
        Exit;
    end;

    (* the data is checked against the announced size before the image exists *)
    Result := QM_TIF_Precheck(f, pg, pl);

    if (Result <> QM_OK) then
        Exit;

    desc.Width  := pg.width;
    desc.Height := pg.height;
    desc.Format := pl.outfmt;

    Result := QMAppImgIO_TIF_Image_Create(@p_new, @desc);

    if (Result <> QM_OK) then
        Exit;

    Result := QM_TIF_LoadPixels(f, pg, pl, PQMAPPIMGIO_TIF_IMAGE_RES(p_new));

    if (Result <> QM_OK) then
    begin
        QMAppImgIO_TIF_Image_Release(p_new);
        Exit;
    end;

    if (p_Out_Info <> QM_NULL) then
    begin
        p_Out_Info^.WarningCount := pg.warning_count;
        QM_TIF_CopyText(@p_Out_Info^.Message_[0], SizeOf(p_Out_Info^.Message_), pg.p_warning);
    end;

    pp_Out_Image^ := p_new;

    Result := QM_OK;
end;

(*===========================================================*)
(* File wrappers                                             *)
(*===========================================================*)

function QMAppImgIO_TIF_Image_Create_LoadFromFile_A
    (
              pp_Out_Image          : PPQMAPPIMGIO_TIF_IMAGE;
        const p_FileName            : PQM_ACHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;
var
    p_data          : PQM_UINT8;
    size            : QM_TIF_SIZE;
begin
    p_data  := QM_NULL;
    size    := 0;

    if (pp_Out_Image = QM_NULL) or (p_FileName = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_ReadWholeFile(p_FileName, QM_NULL, p_data, size);

    if (Result <> QM_OK) then
        Exit;

    try
        Result := QMAppImgIO_TIF_Image_Create_LoadFromMemory(
            pp_Out_Image, p_data, QM_SIZET(size), PageIndex, p_Out_Info);
    finally
        FreeMem(p_data);
    end;
end;

function QMAppImgIO_TIF_Image_Create_LoadFromFile_W
    (
              pp_Out_Image          : PPQMAPPIMGIO_TIF_IMAGE;
        const p_FileName            : PQM_WCHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;
var
    p_data          : PQM_UINT8;
    size            : QM_TIF_SIZE;
begin
    p_data  := QM_NULL;
    size    := 0;

    if (pp_Out_Image = QM_NULL) or (p_FileName = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_ReadWholeFile(QM_NULL, p_FileName, p_data, size);

    if (Result <> QM_OK) then
        Exit;

    try
        Result := QMAppImgIO_TIF_Image_Create_LoadFromMemory(
            pp_Out_Image, p_data, QM_SIZET(size), PageIndex, p_Out_Info);
    finally
        FreeMem(p_data);
    end;
end;

function QMAppImgIO_TIF_Info_Get_FromFile_A
    (
        const p_FileName            : PQM_ACHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;
var
    p_data          : PQM_UINT8;
    size            : QM_TIF_SIZE;
begin
    p_data  := QM_NULL;
    size    := 0;

    if (p_Out_Info <> QM_NULL) then
        FillChar(p_Out_Info^, SizeOf(p_Out_Info^), 0);

    if (p_FileName = QM_NULL) or (p_Out_Info = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_ReadWholeFile(p_FileName, QM_NULL, p_data, size);

    if (Result <> QM_OK) then
        Exit;

    try
        Result := QMAppImgIO_TIF_Info_Get_FromMemory(p_data, QM_SIZET(size), PageIndex, p_Out_Info);
    finally
        FreeMem(p_data);
    end;
end;

function QMAppImgIO_TIF_Info_Get_FromFile_W
    (
        const p_FileName            : PQM_WCHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Info            : PQMAPPIMGIO_TIF_INFO
    )                               : QM_RESULT; stdcall;
var
    p_data          : PQM_UINT8;
    size            : QM_TIF_SIZE;
begin
    p_data  := QM_NULL;
    size    := 0;

    if (p_Out_Info <> QM_NULL) then
        FillChar(p_Out_Info^, SizeOf(p_Out_Info^), 0);

    if (p_FileName = QM_NULL) or (p_Out_Info = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_ReadWholeFile(QM_NULL, p_FileName, p_data, size);

    if (Result <> QM_OK) then
        Exit;

    try
        Result := QMAppImgIO_TIF_Info_Get_FromMemory(p_data, QM_SIZET(size), PageIndex, p_Out_Info);
    finally
        FreeMem(p_data);
    end;
end;

function QMAppImgIO_TIF_PageCount_Get_FromFile_A
    (
        const p_FileName            : PQM_ACHAR;
              p_Out_PageCount       : PQM_ULONG
    )                               : QM_RESULT; stdcall;
var
    p_data          : PQM_UINT8;
    size            : QM_TIF_SIZE;
begin
    p_data  := QM_NULL;
    size    := 0;

    if (p_Out_PageCount <> QM_NULL) then
        p_Out_PageCount^ := 0;

    if (p_FileName = QM_NULL) or (p_Out_PageCount = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_ReadWholeFile(p_FileName, QM_NULL, p_data, size);

    if (Result <> QM_OK) then
        Exit;

    try
        Result := QMAppImgIO_TIF_PageCount_Get_FromMemory(p_data, QM_SIZET(size), p_Out_PageCount);
    finally
        FreeMem(p_data);
    end;
end;

function QMAppImgIO_TIF_PageCount_Get_FromFile_W
    (
        const p_FileName            : PQM_WCHAR;
              p_Out_PageCount       : PQM_ULONG
    )                               : QM_RESULT; stdcall;
var
    p_data          : PQM_UINT8;
    size            : QM_TIF_SIZE;
begin
    p_data  := QM_NULL;
    size    := 0;

    if (p_Out_PageCount <> QM_NULL) then
        p_Out_PageCount^ := 0;

    if (p_FileName = QM_NULL) or (p_Out_PageCount = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_ReadWholeFile(QM_NULL, p_FileName, p_data, size);

    if (Result <> QM_OK) then
        Exit;

    try
        Result := QMAppImgIO_TIF_PageCount_Get_FromMemory(p_data, QM_SIZET(size), p_Out_PageCount);
    finally
        FreeMem(p_data);
    end;
end;

function QMAppImgIO_TIF_ICCProfile_Get_FromFile_A
    (
        const p_FileName            : PQM_ACHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Profile         : Pointer;
        const ProfileBufferSize     : QM_SIZET;
              p_Out_ProfileSize     : PQM_SIZET
    )                               : QM_RESULT; stdcall;
var
    p_data          : PQM_UINT8;
    size            : QM_TIF_SIZE;
begin
    p_data  := QM_NULL;
    size    := 0;

    if (p_FileName = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_ReadWholeFile(p_FileName, QM_NULL, p_data, size);

    if (Result <> QM_OK) then
        Exit;

    try
        Result := QMAppImgIO_TIF_ICCProfile_Get_FromMemory(
            p_data, QM_SIZET(size), PageIndex, p_Out_Profile, ProfileBufferSize, p_Out_ProfileSize);
    finally
        FreeMem(p_data);
    end;
end;

function QMAppImgIO_TIF_ICCProfile_Get_FromFile_W
    (
        const p_FileName            : PQM_WCHAR;
        const PageIndex             : QM_ULONG;
              p_Out_Profile         : Pointer;
        const ProfileBufferSize     : QM_SIZET;
              p_Out_ProfileSize     : PQM_SIZET
    )                               : QM_RESULT; stdcall;
var
    p_data          : PQM_UINT8;
    size            : QM_TIF_SIZE;
begin
    p_data  := QM_NULL;
    size    := 0;

    if (p_FileName = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_ReadWholeFile(QM_NULL, p_FileName, p_data, size);

    if (Result <> QM_OK) then
        Exit;

    try
        Result := QMAppImgIO_TIF_ICCProfile_Get_FromMemory(
            p_data, QM_SIZET(size), PageIndex, p_Out_Profile, ProfileBufferSize, p_Out_ProfileSize);
    finally
        FreeMem(p_data);
    end;
end;

(*===========================================================*)
(* Format check                                              *)
(*===========================================================*)

function QMAppImgIO_TIF_CheckFileFormatFromMemory
    (
        const p_FileMemory          : Pointer;
        const MemorySize            : QM_SIZET
    )                               : QM_RESULT; stdcall;
var
    f               : QM_TIF_FILE;
begin
    if (p_FileMemory = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_NULL_POINTER;
        Exit;
    end;

    if (MemorySize < 8) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE;
        Exit;
    end;

    Result := QM_TIF_OpenHeader(PQM_UINT8(p_FileMemory), QM_TIF_SIZE(MemorySize), f);
end;

(* A file name given as ANSI (p_name_a) or wide (p_name_w). *)
function QM_TIF_MakeFileName(
    p_name_a        : PQM_ACHAR;
    p_name_w        : PQM_WCHAR
    ) : string;
begin
    if (p_name_a <> QM_NULL) then
        Result := string(AnsiString(PAnsiChar(p_name_a)))
    else
        Result := string(PWideChar(p_name_w));
end;

function QM_TIF_CheckFileName(
    p_name_a        : PQM_ACHAR;
    p_name_w        : PQM_WCHAR
    ) : QM_RESULT;
var
    Stream          : TFileStream;
    head            : array [0..15] of QM_UINT8;
    n               : Integer;
begin
    try
        Stream := TFileStream.Create(QM_TIF_MakeFileName(p_name_a, p_name_w),
            fmOpenRead or fmShareDenyWrite);
    except
        Result := QMAPPIMGIO_TIF_ERROR_IO;
        Exit;
    end;

    try
        try
            n := Stream.Read(head[0], SizeOf(head));
        except
            Result := QMAPPIMGIO_TIF_ERROR_IO;
            Exit;
        end;
    finally
        Stream.Free;
    end;

    if (n < 8) then
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_FILE
    else
        Result := QMAppImgIO_TIF_CheckFileFormatFromMemory(@head[0], QM_SIZET(n));
end;

function QMAppImgIO_TIF_CheckFileFormat_A
    (
        const p_FileName            : PQM_ACHAR
    )                               : QM_RESULT; stdcall;
begin
    if (p_FileName = QM_NULL) then
        Result := QMAPPIMGIO_TIF_ERROR_NULL_POINTER
    else
        Result := QM_TIF_CheckFileName(p_FileName, QM_NULL);
end;

function QMAppImgIO_TIF_CheckFileFormat_W
    (
        const p_FileName            : PQM_WCHAR
    )                               : QM_RESULT; stdcall;
begin
    if (p_FileName = QM_NULL) then
        Result := QMAPPIMGIO_TIF_ERROR_NULL_POINTER
    else
        Result := QM_TIF_CheckFileName(QM_NULL, p_FileName);
end;

(*===========================================================*)
(* Save                                                      *)
(*===========================================================*)

function QMAppImgIO_TIF_Image_SaveToMemory_GetSize
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const p_Options             : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
              p_Out_RequiredSize    : PQM_SIZET
    )                               : QM_RESULT; stdcall;
var
    p_encoded       : PQM_UINT8;
    encoded_size    : QM_TIF_SIZE;
begin
    p_encoded       := QM_NULL;
    encoded_size    := 0;

    if (p_Out_RequiredSize = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    p_Out_RequiredSize^ := 0;

    Result := QM_TIF_EncodeMemory(
        PQMAPPIMGIO_TIF_IMAGE_RES(p_Image),
        p_Options,
        p_encoded,
        encoded_size);

    if (Result <> QM_OK) then
        Exit;

    p_Out_RequiredSize^ := QM_SIZET(encoded_size);

    if (p_encoded <> QM_NULL) then
        FreeMem(p_encoded);

    Result := QM_OK;
end;

function QMAppImgIO_TIF_Image_SaveToMemory
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const p_Options             : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
              p_Out_Memory          : Pointer;
        const MemorySize            : QM_SIZET;
              p_Out_WrittenSize     : PQM_SIZET
    )                               : QM_RESULT; stdcall;
var
    p_encoded       : PQM_UINT8;
    encoded_size    : QM_TIF_SIZE;
begin
    p_encoded       := QM_NULL;
    encoded_size    := 0;

    if (p_Out_WrittenSize <> QM_NULL) then
        p_Out_WrittenSize^ := 0;

    if (p_Out_Memory = QM_NULL) then
    begin
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT;
        Exit;
    end;

    Result := QM_TIF_EncodeMemory(
        PQMAPPIMGIO_TIF_IMAGE_RES(p_Image),
        p_Options,
        p_encoded,
        encoded_size);

    if (Result <> QM_OK) then
        Exit;

    try
        if (QM_TIF_SIZE(MemorySize) < encoded_size) then
        begin
            Result := QMAPPIMGIO_TIF_ERROR_BUFFER_TOO_SMALL;
            Exit;
        end;

        Move(p_encoded^, PQM_UINT8(p_Out_Memory)^, encoded_size);

        if (p_Out_WrittenSize <> QM_NULL) then
            p_Out_WrittenSize^ := QM_SIZET(encoded_size);

        Result := QM_OK;
    finally
        if (p_encoded <> QM_NULL) then
            FreeMem(p_encoded);
    end;
end;

(* Encodes first (a failed Save never leaves an empty / partial file
   behind) and then writes the encoded bytes with one stream. *)
function QM_TIF_SaveEncoded(
    p_Image         : PQMAPPIMGIO_TIF_IMAGE;
    p_Options       : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
    p_NameA         : PQM_ACHAR;
    p_NameW         : PQM_WCHAR
    ) : QM_RESULT;
var
    p_encoded       : PQM_UINT8;
    encoded_size    : QM_TIF_SIZE;
    Stream          : TFileStream;
    pos             : QM_TIF_SIZE;
    chunk           : Integer;
begin
    p_encoded       := QM_NULL;
    encoded_size    := 0;

    Result := QM_TIF_EncodeMemory(
        PQMAPPIMGIO_TIF_IMAGE_RES(p_Image),
        p_Options,
        p_encoded,
        encoded_size);

    if (Result <> QM_OK) then
        Exit;

    try
        try
            Stream := TFileStream.Create(QM_TIF_MakeFileName(p_NameA, p_NameW), fmCreate);
        except
            Result := QMAPPIMGIO_TIF_ERROR_IO;
            Exit;
        end;

        try
            try
                pos := 0;

                while (pos < encoded_size) do
                begin
                    if ((encoded_size - pos) > $40000000) then
                        chunk := $40000000
                    else
                        chunk := Integer(encoded_size - pos);

                    if (Stream.Write((p_encoded + pos)^, chunk) <> chunk) then
                    begin
                        Result := QMAPPIMGIO_TIF_ERROR_IO;
                        Break;
                    end;

                    Inc(pos, QM_TIF_SIZE(chunk));
                end;
            except
                Result := QMAPPIMGIO_TIF_ERROR_IO;
            end;
        finally
            Stream.Free;
        end;
    finally
        if (p_encoded <> QM_NULL) then
            FreeMem(p_encoded);
    end;
end;

function QMAppImgIO_TIF_Image_SaveToFile_A
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const p_Options             : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
        const p_FileName            : PQM_ACHAR
    )                               : QM_RESULT; stdcall;
begin
    if (p_FileName = QM_NULL) then
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT
    else
        Result := QM_TIF_SaveEncoded(p_Image, p_Options, p_FileName, QM_NULL);
end;

function QMAppImgIO_TIF_Image_SaveToFile_W
    (
        const p_Image               : PQMAPPIMGIO_TIF_IMAGE;
        const p_Options             : PQMAPPIMGIO_TIF_SAVE_OPTIONS;
        const p_FileName            : PQM_WCHAR
    )                               : QM_RESULT; stdcall;
begin
    if (p_FileName = QM_NULL) then
        Result := QMAPPIMGIO_TIF_ERROR_INVALID_ARGUMENT
    else
        Result := QM_TIF_SaveEncoded(p_Image, p_Options, QM_NULL, p_FileName);
end;

end.
