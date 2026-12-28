using System;
using System.Collections.Generic;
using System.Numerics;
using RelicEngine;

namespace PrinceOfPersia;

/// <summary>
/// Decodes Apple II hires image tables into RGBA pixels and run lists.
/// </summary>
static class ImageDecoder
{
    // Header fields per image number
    public const int HeaderSize = 18;
    // Width (pixels), height, RGBA rows for normal even, normal odd, mirrored even, mirrored odd left columns,
    // then (start, count) of the on, off and mask runs, normal, then mirrored
    // Runs are (row, column, length) triples, rows from the top

    // Colours by palette bit and column parity
    static readonly byte[][] colours = [
        [255, 0, 255], [0, 255, 0],
        [0, 128, 255], [255, 128, 0]
    ];

    /// <summary>
    /// Decodes image tables into one numbering: table k's image n is number 128 * k + n.
    /// </summary>
    public static DecodedResource Decode(params ReadOnlyMemory<byte>[] tables)
    {
        int count = 128 * tables.Length;
        var integers = new List<BigInteger>(new BigInteger[count * HeaderSize]);
        var pixels = new List<Fractional>();
        for(int t = 0; t < tables.Length; t++)
        {
            var data = tables[t].Span;
            int number = data[0];
            int baseAddress = (data[1] | data[2] << 8) - (1 + 2 * (number + 1));
            for(int n = 1; n <= number && n < 128; n++)
            {
                int offset = (data[2 * n - 1] | data[2 * n] << 8) - baseAddress;
                if(offset < 0 || offset + 2 > data.Length)
                {
                    continue;
                }
                int width = data[offset], height = data[offset + 1];
                if(offset + 2 + width * height > data.Length)
                {
                    continue;
                }
                DecodeImage(data.Slice(offset + 2, width * height), width, height, (128 * t + n) * HeaderSize, integers, pixels);
            }
        }
        return new DecodedResource(integers: integers.ToArray(), fractionals: pixels.ToArray());
    }

    static void DecodeImage(ReadOnlySpan<byte> data, int width, int height, int header, List<BigInteger> integers, List<Fractional> pixels)
    {
        int w = width * 7;
        // Rows stored bottom to top
        var on = new bool[height, w];
        var palette = new bool[height, w];
        for(int r = 0; r < height; r++)
        {
            int row = height - 1 - r;
            for(int b = 0; b < width; b++)
            {
                byte value = data[r * width + b];
                for(int k = 0; k < 7; k++)
                {
                    on[row, b * 7 + k] = (value >> k & 1) != 0;
                    palette[row, b * 7 + k] = value >= 0x80;
                }
            }
        }

        integers[header] = w;
        integers[header + 1] = height;
        for(int mirror = 0; mirror < 2; mirror++)
        {
            bool On(int y, int x) => on[y, mirror == 0 ? x : w - 1 - x];
            bool Palette(int y, int x) => palette[y, mirror == 0 ? x : w - 1 - x];
            for(int parity = 0; parity < 2; parity++)
            {
                integers[header + 2 + mirror * 2 + parity] = pixels.Count;
                for(int y = 0; y < height; y++)
                {
                    for(int x = 0; x < w; x++)
                    {
                        byte[] rgb;
                        if(!On(y, x))
                        {
                            rgb = [0, 0, 0];
                        }
                        else if((x > 0 && On(y, x - 1)) || (x + 1 < w && On(y, x + 1)))
                        {
                            rgb = [255, 255, 255];
                        }
                        else
                        {
                            rgb = colours[(Palette(y, x) ? 2 : 0) + ((x + parity) & 1)];
                        }
                        pixels.Add(ToFractional(rgb[0]));
                        pixels.Add(ToFractional(rgb[1]));
                        pixels.Add(ToFractional(rgb[2]));
                        pixels.Add(Fractional.MaxValue);
                    }
                }
            }
            int runs = header + 6 + mirror * 6;
            AddRuns(integers, runs, height, w, On);
            AddRuns(integers, runs + 2, height, w, (y, x) => !On(y, x));
            // Pixels on and their horizontal neighbours (MASKTAB)
            AddRuns(integers, runs + 4, height, w, (y, x) => On(y, x) || (x > 0 && On(y, x - 1)) || (x + 1 < w && On(y, x + 1)));
        }
    }

    static void AddRuns(List<BigInteger> integers, int field, int height, int width, Func<int, int, bool> included)
    {
        int start = integers.Count;
        for(int y = 0; y < height; y++)
        {
            int x = 0;
            while(x < width)
            {
                if(!included(y, x))
                {
                    x++;
                    continue;
                }
                int begin = x;
                while(x < width && included(y, x))
                {
                    x++;
                }
                integers.Add(y);
                integers.Add(begin);
                integers.Add(x - begin);
            }
        }
        integers[field] = start;
        integers[field + 1] = (integers.Count - start) / 3;
    }

    static Fractional ToFractional(byte value)
    {
        return new Fractional(value * 0x0101010101010101UL);
    }
}
