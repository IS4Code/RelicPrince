using System;
using System.IO;
using RelicEngine.Assembler;
using RelicEngine.Execution;
using RelicEngine.Resources;
using RelicEngine.Sdl;

namespace PrinceOfPersia;

static class Program
{
    // Assembly order: equates first, then the modules
    static readonly string[] sources = [
        "EQ", "GAMEEQ", "SOUNDNAMES", "BGDATA", "SEQDATA", "FRAMEDEF", "SEQTABLE", "TABLES", "HIRES", "GRAFIX", "FRAMEADV", "GAMEBG", "CTRLSUBS", "SPECIALK", "MISC", "MOVER", "SUBS", "COLL", "CTRL", "AUTO", "MASTER", "TOPCTRL"
    ];

    static readonly Guid GameId = new("6f0c2b1e-4b8e-4a52-9a49-3d7e3c1a2f10");

    static byte[] ReadEmbedded(string name)
    {
        using var stream = typeof(Program).Assembly.GetManifestResourceStream(name) ?? throw new FileNotFoundException($"Missing embedded resource '{name}'.", name);
        using var buffer = new MemoryStream();
        stream.CopyTo(buffer);
        return buffer.ToArray();
    }

    static string ReadSource(string name)
    {
        using var stream = typeof(Program).Assembly.GetManifestResourceStream($"Source/{name}.S") ?? throw new FileNotFoundException($"Missing source '{name}'.", name);
        using var reader = new StreamReader(stream);
        return reader.ReadToEnd();
    }

    public static RelicAssembler Assemble()
    {
        var assembler = new RelicAssembler();
        foreach(var name in sources)
        {
            assembler.Assemble(new StringReader(ReadSource(name)), $"{name}.S");
        }
        assembler.Finish();
        return assembler;
    }

    public static void AddResources(ResourceDictionary resources)
    {
        foreach(var set in new[] { "DUN", "PAL" })
        {
            resources[$"images/bg/{set.ToLowerInvariant()}"] = ImageDecoder.Decode(
                ReadEmbedded($"Data/Images/IMG.BGTAB1.{set}"),
                ReadEmbedded($"Data/Images/IMG.BGTAB2.{set}")
            );
        }
        // Character tables, each its own set
        foreach(var table in new[] { "1", "2", "3", "4.FAT", "4.GD", "4.SHAD", "4.SKEL", "4.VIZ", "5", "6.A", "6.B", "7" })
        {
            resources[$"images/ch/{table.ToLowerInvariant()}"] = ImageDecoder.Decode(ReadEmbedded($"Data/Images/IMG.CHTAB{table}"));
        }
        var levels = new byte[15][];
        for(int level = 0; level < levels.Length; level++)
        {
            levels[level] = ReadEmbedded($"Data/Levels/LEVEL{level}");
        }
        foreach(var (path, resource) in LevelDecoder.Decode("levels", levels))
        {
            resources[path] = resource;
        }
    }

    static int Main()
    {
        var program = Assemble().Program;
        using var media = new SdlMedia("Prince of Persia");
        media.Volume = 0.3f;

        var fiber = new Fiber(program.EntryPoint!) {
            GraphicsSystem = media,
            InputSystem = media,
            AudioSystem = media,
            Application = media,
            StorageSystem = media,
            AppId = GameId
        };
        var resources = new ResourceDictionary(fiber);
        AddResources(resources);
        fiber.ResourceSystem = resources;
        while(!media.IsClosed)
        {
            fiber.Run();
        }
        return 0;
    }
}
