module Abcjs.Boomwhacker
  ( boomwhackerColor
  , colorEventBoomwhackers
  , fadeEventBoomwhackers
  ) where

import Prelude

import Abcjs.Highlight (fadeFill, setFill)
import Abcjs.Types (Color(..), MidiNote(..), MidiPitch, TimingEvent, eventElements, eventMidiPitches)
import Data.Array (zip)
import Data.Foldable (for_)
import Data.Newtype (un)
import Data.Time.Duration (Milliseconds)
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)
import Web.DOM (Element)

-- | The Boomwhacker colour for a note, taken from its pitch class (the standard
-- | MuseScore palette). Octave is ignored, so every C is red, every D orange, …
boomwhackerColor :: MidiNote -> Color
boomwhackerColor note = Color (colorFor (mod (un MidiNote note) 12))
  where
  colorFor = case _ of
    0 -> "#e21c48"   -- C
    1 -> "#f26622"   -- C#/Db
    2 -> "#f99d1c"   -- D
    3 -> "#ffcc33"   -- D#/Eb
    4 -> "#fff32b"   -- E
    5 -> "#bcd85f"   -- F
    6 -> "#62bc47"   -- F#/Gb
    7 -> "#009c95"   -- G
    8 -> "#0071bb"   -- G#/Ab
    9 -> "#5e50a1"   -- A
    10 -> "#8d5ba6"  -- A#/Bb
    _ -> "#cf3e96"   -- B

-- | Colour an event's notes by their Boomwhacker pitch-class colours, pairing
-- | each note's SVG nodes with its pitch. Drop straight into a follow-along
-- | `onEvent` to light each note up as it sounds.
colorEventBoomwhackers :: TimingEvent -> Effect Unit
colorEventBoomwhackers event =
  for_ (notesWithPitch event) \(notes /\ pitch) ->
    for_ notes (setFill (boomwhackerColor pitch.pitch))

-- | As `colorEventBoomwhackers`, but each note fades into its Boomwhacker colour
-- | over the given duration.
fadeEventBoomwhackers :: Milliseconds -> TimingEvent -> Effect Unit
fadeEventBoomwhackers ms event =
  for_ (notesWithPitch event) \(notes /\ pitch) ->
    for_ notes (fadeFill ms (boomwhackerColor pitch.pitch))

notesWithPitch :: TimingEvent -> Array (Array Element /\ MidiPitch)
notesWithPitch event = zip (eventElements event) (eventMidiPitches event)
