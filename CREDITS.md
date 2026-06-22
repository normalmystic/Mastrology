# Credits

## A long-running personal project

I have been fascinated by astrology — and by writing software to compute it —
since the 8th grade. Mastrology is the latest chapter in that journey, which has
followed my own evolution as a programmer:

- **Visual Basic** — where it all started, my first attempts at putting a
  horoscope on screen.
- **C#** — a more serious rewrite as I learned object-oriented design.
- **Swift** — the present incarnation: a clean, modern, strongly-typed Swift 6
  library backed by the Swiss Ephemeris.

Each rewrite carried forward what I learned from the last, and from the wider
community of people who care deeply about getting Jyotish computation right.

## Inspiration

I am grateful to the passionate programmers whose open-source astrology projects
I studied for ideas, algorithms, and cross-checking. Mastrology is an
independent, clean-room Swift implementation, but these projects were a
continual source of inspiration and reference:

- **[PyJHora](https://github.com/naturalstupid/PyJHora)** by *naturalstupid* — a
  Python package implementing almost all the features described in *Vedic
  Astrology — An Integrated Approach* by PVR Narasimha Rao (the author of JHora).
  Its breadth across dasas, divisional charts, and special points was invaluable
  as a parity reference.
- **[maitreya8](https://github.com/martin-pe/maitreya8)** by *Martin Pettau* — a
  mature, cross-platform (Windows/macOS/Linux/BSD) free software for Western and
  Vedic astrology, with a long lineage of careful astronomical computation.
- **[mhora](https://github.com/sureshdr/mhora)** by *sureshdr* (original source
  v0.2 from *Ajit Krishnan*) — an early, thoughtful Vedic astrology codebase that
  influenced how I think about the structure of charts and calculations.

## Foundations

- **[Swiss Ephemeris](https://www.astro.com/swisseph/)** by *Dieter Koch and Alois
  Treindl, Astrodienst AG, Switzerland* — the high-precision ephemeris engine that
  underpins all of Mastrology's planetary calculations, vendored here as a C target
  (`CSwissEphemeris/`). The bundled ephemeris data files
  (`src/core/ephemeris/SwissEphemeris/EphemerisData/`, e.g. `*.se1`) are likewise the
  copyright of Astrodienst AG and are redistributed under the Swiss Ephemeris license.
  Swiss Ephemeris is dual-licensed under the GNU Affero General Public License (AGPL)
  or a Swiss Ephemeris Professional License; Mastrology is offered on the same terms.
  See [`LICENSE.md`](LICENSE.md) for details. All Swiss Ephemeris copyright notices are
  preserved in the vendored sources as the license requires.

## Reference materials

Reference texts I studied while implementing and cross-checking Mastrology are kept
under `ref-materials/` for personal study. They remain the copyright of their
respective authors and are **not** part of, nor licensed alongside, Mastrology:

- ***Study of KP Ayanamsa*** by *D. Senthilathiban* — a detailed study of the
  Krishnamurti Paddhathi ayanamsa, shared by the author in a public forum for others
  to study.

Thank you to everyone above. Any errors in Mastrology are my own.
