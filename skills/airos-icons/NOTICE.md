# Third-party parts of airos-icons

The skill itself is under the MIT License, Copyright (c) 2026 The air/OS
contributors. It contains:

## Material Design Icons 7.4.47

`assets/mdi-subset.json` holds outlines from Material Design Icons by the
Pictogrammers (<https://pictogrammers.com>), under the Apache License 2.0: see
`LICENSE-Apache-2.0.txt`. The path data is unchanged. `airicon.py` downloads
the rest of the set when it is asked for another name.

Icons that `airicon.py get` and `badge` make come from this set too. They are
fitted to the pixel grid, so they are changed versions. Name the set where
your program lists its third-party parts.

## Haiku

`scripts/airiconlib/render.py` and `hvif.py` follow Haiku's icon library
(`src/libs/icon`). Copyright 2006-2007, 2023, Haiku. Authors: Stephan Aßmus,
Zardshard. Distributed under the terms of the MIT License.

## Anti-Grain Geometry 2.4

`scripts/airiconlib/render.py` contains a port of parts of it:

> Anti-Grain Geometry - Version 2.4
> Copyright (C) 2002-2005 Maxim Shemanarev (http://www.antigrain.com)
>
> Permission to copy, use, modify, sell and distribute this software
> is granted provided this copyright notice appears in all copies.
> This software is provided "as is" without express or implied
> warranty, and with no claim as to its suitability for any purpose.
