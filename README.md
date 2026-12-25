# CabStave

Learning to read music on the guitar, by playing along. In [Cabby](https://github.com/cabby-lang/cabby), for the desktop and for a phone, in the suite's look.

```sh
cabstave
```

## How it works

Pick a lesson and press **Start**. After a bar's count-in (with the first notes waiting at the line, so you can read ahead), the music scrolls towards the line at the tempo, with a click. Play each note as it reaches the line. CabStave listens through the microphone and marks each note as it passes:

- **green**: the right note, on time
- **amber**: the right note, a little early or late
- **red**: the wrong note, or nothing played

At the end you get a score (a right note counts 1, early or late a half), up to three stars, and what to do next: **Again**, **New one**, **Slower**, or **Next lesson** once you've passed (80% or more). Drag or scroll through the music to see where it went wrong.

Each lesson makes **a new exercise every time** (only its notes, lengths and leaps, ending on its home note), so it's read, not remembered. **Hear it** plays the exercise on a plucked string first, if you'd like to hear how it goes.

## The course

1. **Open strings**: E and B, then G, D, and the low strings below the staff, with the notes' names under them at first
2. **First position**: each string's notes, then all of first position, low E to high G
3. **Rhythm**: rests, 3/4 and dotted minims, quavers, dotted crotchets, 2/4, 6/8
4. **Intervals**: thirds, fourths and fifths, sixths and octaves, then any leap
5. **Keys**: G, D, F and A major, E minor, and accidentals along the way
6. **Real music**: Au clair de la lune, Twinkle twinkle, Frère Jacques, Ode to joy, Jingle bells, When the saints, and the first eight bars of Petzold's Minuet in G

The lessons' page shows each one's best score and stars, and **Continue** opens the first one not yet passed. Every lesson can be opened whenever you like.

Guitar music is written an octave above how it sounds, so the staff has the treble clef with an 8 below it, and CabStave expects the note an octave below what's written.

## On each lesson

- **− ♩ +**: the tempo (kept for each lesson)
- **Names**: the notes' names under them, or not (kept for each lesson)
- **Count 1 bar** or **2 bars**: the count-in
- **New**: another exercise
- **Hear it**: the exercise played
- **Start**, **Stop**, **Again**

If notes you play on time are marked late, raise **Microphone's lag** on the lessons' page: it's taken off when each note was heard. Some microphones, and Bluetooth headsets especially, lag a tenth of a second or more.

## Keys

| | |
|---|---|
| **Space** | start, or stop |
| **Up**, **Down** | the tempo faster, or slower |
| **N** | a new exercise |
| **H** | hear it |
| **Left**, **Right** | back and forth through it, once it's done |
| **Enter** | (on the lessons' page) the next lesson |
| **Escape** | back to the lessons (a phone's Back) |

Its settings are kept in `~/.config/cabstave/settings`: each lesson's best and tempo, its names shown or not, the count-in, and the microphone's lag.

## Building it

```sh
make            # cabstave
make test       # its tests
make install    # into /usr/local (PREFIX=...), with a menu entry and its icon
make apk        # cabstave.apk, for Android
```

It needs Cabby (with its gui and sound libraries). On a Mac, `make install` also makes CabStave.app and puts it in Applications.

## The music's signs

The clef, note heads, accidentals and rests are drawn from the [Noto Music](https://github.com/notofonts/music) font's outlines (`src/glyphs.cby`), under the SIL Open Font License (`data/OFL.txt`).

## Licence

MIT. Copyright (c) 2026 Thomas Paul Whalan.
