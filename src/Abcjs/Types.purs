module Abcjs.Types
  ( Selector(..)
  , Abc(..)
  , Milliseconds(..)
  , Seconds(..)
  , Pixels(..)
  , Scale(..)
  , Percent(..)
  , Qpm(..)
  , BeatNumber(..)
  , TotalBeats(..)
  , Fraction(..)
  , LineCount(..)
  , MeasureStart(..)
  , Display(..)
  , AddClasses(..)
  , UserAction(..)
  , Responsive(..)
  , resize
  , TuneObject
  , tuneLineCount
  , TimingEvent
  , eventMilliseconds
  , eventMeasureStart
  , eventLeft
  , eventTop
  , eventWidth
  , eventHeight
  ) where

import Prelude

import Data.Newtype (class Newtype)

-- A leaf newtype per primitive so nothing in the API is a bare Number/Boolean/
-- String. They erase at runtime, so the FFI still hands abcjs raw values.

-- | A CSS selector (or element id) naming where to draw.
newtype Selector = Selector String

derive instance Newtype Selector _
derive newtype instance Eq Selector
derive newtype instance Show Selector

-- | ABC notation source text — the thing you generate for the game.
newtype Abc = Abc String

derive instance Newtype Abc _
derive newtype instance Eq Abc
derive newtype instance Show Abc

newtype Milliseconds = Milliseconds Number

derive instance Newtype Milliseconds _
derive newtype instance Eq Milliseconds
derive newtype instance Ord Milliseconds
derive newtype instance Show Milliseconds

newtype Seconds = Seconds Number

derive instance Newtype Seconds _
derive newtype instance Eq Seconds
derive newtype instance Ord Seconds
derive newtype instance Show Seconds

-- | A length on the rendered SVG, in CSS pixels.
newtype Pixels = Pixels Number

derive instance Newtype Pixels _
derive newtype instance Eq Pixels
derive newtype instance Ord Pixels
derive newtype instance Show Pixels

-- | A unitless render zoom multiplier (1.0 = as engraved).
newtype Scale = Scale Number

derive instance Newtype Scale _
derive newtype instance Eq Scale
derive newtype instance Ord Scale
derive newtype instance Show Scale

-- | A percentage of the written tempo (100.0 = as written).
newtype Percent = Percent Number

derive instance Newtype Percent _
derive newtype instance Eq Percent
derive newtype instance Ord Percent
derive newtype instance Show Percent

-- | Tempo in quarter notes per minute.
newtype Qpm = Qpm Number

derive instance Newtype Qpm _
derive newtype instance Eq Qpm
derive newtype instance Ord Qpm
derive newtype instance Show Qpm

newtype BeatNumber = BeatNumber Number

derive instance Newtype BeatNumber _
derive newtype instance Eq BeatNumber
derive newtype instance Ord BeatNumber
derive newtype instance Show BeatNumber

newtype TotalBeats = TotalBeats Number

derive instance Newtype TotalBeats _
derive newtype instance Eq TotalBeats
derive newtype instance Ord TotalBeats
derive newtype instance Show TotalBeats

-- | A position along the tune, from 0.0 to 1.0.
newtype Fraction = Fraction Number

derive instance Newtype Fraction _
derive newtype instance Eq Fraction
derive newtype instance Ord Fraction
derive newtype instance Show Fraction

newtype LineCount = LineCount Int

derive instance Newtype LineCount _
derive newtype instance Eq LineCount
derive newtype instance Ord LineCount
derive newtype instance Show LineCount

-- | Whether a timing event begins a new measure.
newtype MeasureStart = MeasureStart Boolean

derive instance Newtype MeasureStart _
derive newtype instance Eq MeasureStart
derive newtype instance Show MeasureStart

-- | Whether a control-panel button is shown.
newtype Display = Display Boolean

derive instance Newtype Display _
derive newtype instance Eq Display
derive newtype instance Show Display

-- | Whether abcjs tags rendered elements with CSS classes.
newtype AddClasses = AddClasses Boolean

derive instance Newtype AddClasses _
derive newtype instance Eq AddClasses
derive newtype instance Show AddClasses

-- | Whether playback was triggered by a user gesture (so the browser may
-- | unlock the audio context).
newtype UserAction = UserAction Boolean

derive instance Newtype UserAction _
derive newtype instance Eq UserAction
derive newtype instance Show UserAction

-- | The abcjs "responsive" mode. Use `resize` to make the SVG scale to its
-- | container.
newtype Responsive = Responsive String

derive instance Newtype Responsive _
derive newtype instance Eq Responsive
derive newtype instance Show Responsive

resize :: Responsive
resize = Responsive "resize"

-- | A parsed/rendered tune, as returned by `renderAbc` or `parseOnly`.
-- | Opaque: pass it back into the synth and timing APIs.
foreign import data TuneObject :: Type

-- | How many lines of music the tune parsed to. Zero means abcjs found no
-- | notes (empty or unparseable input) — abcjs still returns a tune object,
-- | so this is how you tell a generated phrase actually parsed.
foreign import tuneLineCount :: TuneObject -> LineCount

-- | One playback event (a note, rest, or bar) handed to your callbacks.
-- | The accessors below pull out the fields a follow-along game needs:
-- | when the event happens and where it sits on the rendered SVG.
foreign import data TimingEvent :: Type

-- | Milliseconds from the start of the tune at which this event sounds.
foreign import eventMilliseconds :: TimingEvent -> Milliseconds

-- | Whether this event begins a new measure (handy for bar-level scoring).
foreign import eventMeasureStart :: TimingEvent -> MeasureStart

-- | The on-screen bounding box of the event, for drawing a cursor.
foreign import eventLeft :: TimingEvent -> Pixels

foreign import eventTop :: TimingEvent -> Pixels

foreign import eventWidth :: TimingEvent -> Pixels

foreign import eventHeight :: TimingEvent -> Pixels
