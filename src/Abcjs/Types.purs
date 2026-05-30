module Abcjs.Types
  ( Selector(..)
  , Abc(..)
  , Pixels(..)
  , Scale(..)
  , Percent(..)
  , Qpm(..)
  , BeatNumber(..)
  , TotalBeats(..)
  , Fraction(..)
  , Measures(..)
  , LineCount(..)
  , MidiNote(..)
  , Velocity(..)
  , Instrument(..)
  , CharOffset(..)
  , TuneNumber(..)
  , Classes(..)
  , FileName(..)
  , Color(..)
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
  , eventElements
  , MidiPitch
  , eventMidiPitches
  , AbcElem
  , abcElemStartChar
  , abcElemEndChar
  , Analysis
  , DragContext
  ) where

import Prelude

import Data.Newtype (class Newtype)
import Data.Time.Duration (Milliseconds)
import Web.DOM (Element)

-- A leaf newtype per primitive so nothing in the API is a bare Number/Boolean/
-- String. They erase at runtime, so the FFI still hands abcjs raw values.

-- | The id of the element to draw into — abcjs resolves it with
-- | `getElementById`, so give the bare id ("staff"), not a CSS selector
-- | ("#staff").
newtype Selector = Selector String

derive instance Newtype Selector _
derive newtype instance Eq Selector
derive newtype instance Show Selector

-- | ABC notation source text — the thing you generate for the game.
newtype Abc = Abc String

derive instance Newtype Abc _
derive newtype instance Eq Abc
derive newtype instance Show Abc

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

-- | A musical length in whole-note units (abcjs's internal duration measure).
newtype Measures = Measures Number

derive instance Newtype Measures _
derive newtype instance Eq Measures
derive newtype instance Ord Measures
derive newtype instance Show Measures

newtype LineCount = LineCount Int

derive instance Newtype LineCount _
derive newtype instance Eq LineCount
derive newtype instance Ord LineCount
derive newtype instance Show LineCount

-- | A MIDI note number (middle C = 60).
newtype MidiNote = MidiNote Int

derive instance Newtype MidiNote _
derive newtype instance Eq MidiNote
derive newtype instance Ord MidiNote
derive newtype instance Show MidiNote

-- | A MIDI velocity, 0–127.
newtype Velocity = Velocity Int

derive instance Newtype Velocity _
derive newtype instance Eq Velocity
derive newtype instance Ord Velocity
derive newtype instance Show Velocity

-- | A General MIDI instrument (program) number.
newtype Instrument = Instrument Int

derive instance Newtype Instrument _
derive newtype instance Eq Instrument
derive newtype instance Ord Instrument
derive newtype instance Show Instrument

-- | A character offset into the ABC source.
newtype CharOffset = CharOffset Int

derive instance Newtype CharOffset _
derive newtype instance Eq CharOffset
derive newtype instance Ord CharOffset
derive newtype instance Show CharOffset

-- | Which tune in the source a click landed on (0-based).
newtype TuneNumber = TuneNumber Int

derive instance Newtype TuneNumber _
derive newtype instance Eq TuneNumber
derive newtype instance Ord TuneNumber
derive newtype instance Show TuneNumber

-- | The space-joined CSS classes on a clicked element.
newtype Classes = Classes String

derive instance Newtype Classes _
derive newtype instance Eq Classes
derive newtype instance Show Classes

-- | A download file name, e.g. for rendered-audio export.
newtype FileName = FileName String

derive instance Newtype FileName _
derive newtype instance Eq FileName
derive newtype instance Show FileName

-- | A CSS colour string (e.g. "#1db954", "red") for recolouring notes.
newtype Color = Color String

derive instance Newtype Color _
derive newtype instance Eq Color
derive newtype instance Show Color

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

-- | The SVG nodes drawn for this event's note(s): one inner array per note,
-- | each holding the notehead/stem/etc. elements. Recolour these (set their
-- | `fill`) to highlight a note — see `Abcjs.Highlight`.
foreign import eventElements :: TimingEvent -> Array (Array Element)

-- | The sounding notes at this event — the hook for scoring "did the player
-- | play the right note?". Empty for rests and bar events. `start`/`duration`
-- | are in whole-note units; `startChar`/`endChar` index back into the ABC.
type MidiPitch =
  { pitch :: MidiNote
  , volume :: Velocity
  , start :: Measures
  , duration :: Measures
  , instrument :: Instrument
  , startChar :: CharOffset
  , endChar :: CharOffset
  }

foreign import eventMidiPitches :: TimingEvent -> Array MidiPitch

-- | A clicked notation element (note, rest, bar, …) handed to a `ClickListener`.
-- | `startChar`/`endChar` index back into the ABC source — enough to tell which
-- | note was clicked.
foreign import data AbcElem :: Type

foreign import abcElemStartChar :: AbcElem -> CharOffset

foreign import abcElemEndChar :: AbcElem -> CharOffset

-- | abcjs's harmonic analysis of a clicked element. Opaque here.
foreign import data Analysis :: Type

-- | The drag context for a clicked element (step/max/index/setSelection).
-- | Opaque here.
foreign import data DragContext :: Type
