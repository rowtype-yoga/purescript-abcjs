module Abcjs.Types
  ( Selector(..)
  , Abc(..)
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

import Data.Newtype (class Newtype)

-- | A CSS selector (or element id) naming where to draw, distinct from the
-- | music itself so the two can never be passed in the wrong order.
newtype Selector = Selector String

derive instance Newtype Selector _

-- | ABC notation source text — the thing you generate for the game.
newtype Abc = Abc String

derive instance Newtype Abc _

-- | A parsed/rendered tune, as returned by `renderAbc` or `parseOnly`.
-- | Opaque: pass it back into the synth and timing APIs.
foreign import data TuneObject :: Type

-- | How many lines of music the tune parsed to. Zero means abcjs found no
-- | notes (empty or unparseable input) — abcjs still returns a tune object,
-- | so this is how you tell a generated phrase actually parsed.
foreign import tuneLineCount :: TuneObject -> Int

-- | One playback event (a note, rest, or bar) handed to your callbacks.
-- | The accessors below pull out the fields a follow-along game needs:
-- | when the event happens and where it sits on the rendered SVG.
foreign import data TimingEvent :: Type

-- | Milliseconds from the start of the tune at which this event sounds.
foreign import eventMilliseconds :: TimingEvent -> Number

-- | Whether this event begins a new measure (handy for bar-level scoring).
foreign import eventMeasureStart :: TimingEvent -> Boolean

-- | The on-screen bounding box of the event, for drawing a cursor.
foreign import eventLeft :: TimingEvent -> Number

foreign import eventTop :: TimingEvent -> Number

foreign import eventWidth :: TimingEvent -> Number

foreign import eventHeight :: TimingEvent -> Number
