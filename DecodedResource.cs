using System;
using System.Numerics;
using RelicEngine;
using RelicEngine.Memory;
using RelicEngine.Resources;
using RelicEngine.Resources.Sources;

namespace PrinceOfPersia;

/// <summary>
/// Data decoded by the host, served to the program as typed blocks.
/// </summary>
sealed class DecodedResource(BigInteger[]? integers = null, BigInteger[]? modulars = null, Fractional[]? fractionals = null) : Resource
{
    public override Typed<PageSource> Source { get; } = CreateSource(integers, modulars, fractionals);

    static Typed<PageSource> CreateSource(BigInteger[]? integers, BigInteger[]? modulars, Fractional[]? fractionals)
    {
        var source = PageSource.Empty;
        source.Integer = Create(integers);
        source.Modular = Create(modulars);
        source.Fractional = Create(fractionals);
        return source;
    }

    static PageSource Create<T>(T[]? data) where T : struct, IEquatable<T>
    {
        return data is null ? PageSource<T>.Empty.Instance : new ArraySource<T>(data);
    }

    sealed class ArraySource<T>(T[] data) : SharedPageSource<T> where T : struct, IEquatable<T>
    {
        public override BigInteger Extent => data.Length;

        protected override void Load(BigInteger pageId, Span<T> page)
        {
            var offset = pageId * PageSize;
            if(offset.Sign < 0 || offset >= data.Length)
            {
                return;
            }
            var start = (int)offset;
            data.AsSpan(start, Math.Min(PageSize, data.Length - start)).CopyTo(page);
        }
    }
}
