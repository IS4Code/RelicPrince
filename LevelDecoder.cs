using System;
using System.Collections.Generic;
using System.Numerics;

namespace PrinceOfPersia;

/// <summary>
/// Splits the level blueprints into typed resources, one per section of the original, every level in turn.
/// </summary>
static class LevelDecoder
{
    const int Screens = 24, Blocks = 30, BlueprintSize = 0x900;
    const int BlueType = 0, BlueSpec = 0x2d0, LinkLoc = 0x5a0, LinkMap = 0x6a0, Map = 0x7a0, Info = 0x800;

    // objids whose BLUESPEC bit 7 is a flag (extended, wiggling, smeared) separate from the state
    const int Spikes = 2, Flask = 10, Loose = 11, Slicer = 18;

    sealed class Section(int integers, int modulars = 0)
    {
        public readonly List<BigInteger> Integers = new(integers);
        public readonly List<BigInteger> Modulars = new(modulars);

        public DecodedResource ToResource()
        {
            return new DecodedResource(integers: Integers.ToArray(), modulars: Modulars.Count > 0 ? Modulars.ToArray() : null);
        }
    }

    public static IEnumerable<(string Path, DecodedResource Resource)> Decode(string prefix, IReadOnlyList<byte[]> levels)
    {
        const int count = Screens * Blocks;
        var bluetype = new Section(count * levels.Count, count * levels.Count);
        var bluespec = new Section(count * levels.Count, count * levels.Count);
        var bluepotion = new Section(count * levels.Count);
        var linkloc = new Section(256 * levels.Count, 256 * levels.Count);
        var linkscrn = new Section(256 * levels.Count);
        var linkmap = new Section(256 * levels.Count, 256 * levels.Count);
        var map = new Section(Screens * 4 * levels.Count);
        var info = new Section(5 * levels.Count, levels.Count);
        var gdstart = new Section(Screens * 4 * levels.Count, Screens * levels.Count);

        foreach(var level in levels)
        {
            var data = level.AsSpan(0, BlueprintSize);
            for(int i = 0; i < count; i++)
            {
                byte type = data[BlueType + i], spec = data[BlueSpec + i];
                int id = type & 0x1f;
                bluetype.Integers.Add(id);
                bluetype.Modulars.Add(type >> 5 & 1);
                switch(id)
                {
                    case Spikes or Loose or Slicer:
                        bluespec.Integers.Add(spec & 0x7f);
                        bluespec.Modulars.Add(spec >> 7);
                        bluepotion.Integers.Add(0);
                        break;
                    case Flask:
                        bluespec.Integers.Add(spec & 0x1f);
                        bluespec.Modulars.Add(0);
                        bluepotion.Integers.Add(spec >> 5);
                        break;
                    default:
                        bluespec.Integers.Add(spec);
                        bluespec.Modulars.Add(0);
                        bluepotion.Integers.Add(0);
                        break;
                }
            }

            for(int i = 0; i < 256; i++)
            {
                byte loc = data[LinkLoc + i], link = data[LinkMap + i];
                linkloc.Integers.Add(loc & 0x1f);
                linkloc.Modulars.Add(loc >> 7);
                linkscrn.Integers.Add((loc >> 5 & 3) | (link >> 5) << 2);
                linkmap.Integers.Add(link & 0x1f);
                linkmap.Modulars.Add(loc == 0xff ? 1 : 0);
            }

            for(int i = 0; i < Screens * 4; i++)
            {
                map.Integers.Add(data[Map + i]);
            }

            // KidStartScrn, KidStartBlock, SwStartScrn, SwStartBlock, number of screens + 1 (SETINITIALS); KidStartFace left
            var start = data.Slice(Info + 64);
            info.Integers.AddRange([start[0], start[1], start[4], start[5], data[Info]]);
            info.Modulars.Add(start[2] >= 0x80 ? 1 : 0);

            // Per screen: GdStartBlock, GdStartX, GdStartSeq (16 bits, a sequence table address for now), GdStartProg; GdStartFace left
            var guards = data.Slice(Info + 64 + 7);
            for(int s = 0; s < Screens; s++)
            {
                gdstart.Integers.Add(guards[s]);
            }
            for(int s = 0; s < Screens; s++)
            {
                gdstart.Integers.Add(guards[2 * Screens + s]);
            }
            for(int s = 0; s < Screens; s++)
            {
                gdstart.Integers.Add(guards[3 * Screens + s] | guards[5 * Screens + s] << 8);
            }
            for(int s = 0; s < Screens; s++)
            {
                gdstart.Integers.Add(guards[4 * Screens + s]);
            }
            for(int s = 0; s < Screens; s++)
            {
                gdstart.Modulars.Add(guards[Screens + s] >= 0x80 ? 1 : 0);
            }
        }

        yield return (prefix + "/bluetype", bluetype.ToResource());
        yield return (prefix + "/bluespec", bluespec.ToResource());
        yield return (prefix + "/bluepotion", bluepotion.ToResource());
        yield return (prefix + "/linkloc", linkloc.ToResource());
        yield return (prefix + "/linkscrn", linkscrn.ToResource());
        yield return (prefix + "/linkmap", linkmap.ToResource());
        yield return (prefix + "/map", map.ToResource());
        yield return (prefix + "/info", info.ToResource());
        yield return (prefix + "/gdstart", gdstart.ToResource());
    }
}
