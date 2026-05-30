module Abcjs.Notation (midiToAbc) where

import Prelude

import Abcjs.Types (MidiNote(..))
import Data.Monoid (power)
import Data.Newtype (un)
import Data.String (toLower)
import Data.Tuple.Nested (type (/\), (/\))

-- | The ABC notation token for a MIDI note, with sharps for the black keys and
-- | the right octave marks: 60 → "C" (middle C), 61 → "^C", 72 → "c",
-- | 48 → "C,", 84 → "c'". Feed it into a tune body for `renderAbc`/`parseOnly`.
midiToAbc :: MidiNote -> String
midiToAbc note = accidental <> cased <> marks
  where
  n = un MidiNote note
  octave = (n / 12) - 1 -- MIDI 60 (C4) is octave 4, written without marks
  accidental /\ letter = spell (mod n 12)
  cased = if octave >= 5 then toLower letter else letter
  marks
    | octave >= 5 = power "'" (octave - 5)
    | octave <= 3 = power "," (4 - octave)
    | otherwise = ""

spell :: Int -> String /\ String
spell = case _ of
  0 -> "" /\ "C"
  1 -> "^" /\ "C"
  2 -> "" /\ "D"
  3 -> "^" /\ "D"
  4 -> "" /\ "E"
  5 -> "" /\ "F"
  6 -> "^" /\ "F"
  7 -> "" /\ "G"
  8 -> "^" /\ "G"
  9 -> "" /\ "A"
  10 -> "^" /\ "A"
  _ -> "" /\ "B"
