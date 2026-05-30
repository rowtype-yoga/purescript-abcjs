module Mic
  ( Detected
  , startMic
  , frequencyToMidi
  , detectedNote
  ) where

import Prelude

import Abcjs.Types (MidiNote(..))
import Data.Int (round)
import Data.Number (log)
import Effect (Effect)
import Effect.Aff (Aff)
import Promise (Promise)
import Promise.Aff (toAffE)

-- | A confidently-detected pitch from the microphone. `clarity` is 0–1; the
-- | callback only fires for clear pitches, so a sung/played note registers.
type Detected =
  { frequency :: Number
  , clarity :: Number
  }

-- | The nearest MIDI note to a frequency in Hz (A4 = 440 Hz = 69).
frequencyToMidi :: Number -> MidiNote
frequencyToMidi frequency = MidiNote (round (69.0 + 12.0 * log2 (frequency / 440.0)))
  where
  log2 x = log x / log 2.0

detectedNote :: Detected -> MidiNote
detectedNote detected = frequencyToMidi detected.frequency

-- | Ask for the microphone and start detecting pitch, calling back on each
-- | analysis frame that has a clear pitch. Returns an action that stops
-- | listening and releases the mic. Triggers the browser's mic prompt, so call
-- | it from a user gesture.
startMic :: (Detected -> Effect Unit) -> Aff (Effect Unit)
startMic onPitch = toAffE (startMicImpl onPitch)

foreign import startMicImpl :: (Detected -> Effect Unit) -> Effect (Promise (Effect Unit))
