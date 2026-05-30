module Mic
  ( startMic
  , frequencyToMidi
  , detectedNote
  ) where

import Prelude

import Abcjs.Types (MidiNote(..))
import Data.ArrayBuffer.Types (Float32Array)
import Data.Int (round)
import Data.Newtype (un)
import Data.Number (log)
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Class (liftEffect)
import Effect.Ref as Ref
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, runEffectFn1, runEffectFn2, runEffectFn3)
import Pitchy (Clarity(..), Decibels(..), Hz(..), Pitch, SampleRate(..))
import Pitchy as Pitchy
import Promise (Promise)
import Promise.Aff (toAffE)
import Web.HTML (window)
import Web.HTML.Window (requestAnimationFrame)

-- | The nearest MIDI note to a frequency (A4 = 440 Hz = 69).
frequencyToMidi :: Hz -> MidiNote
frequencyToMidi frequency = MidiNote (round (69.0 + 12.0 * log2 (un Hz frequency / 440.0)))
  where
  log2 x = log x / log 2.0

detectedNote :: Pitch -> MidiNote
detectedNote pitch = frequencyToMidi pitch.frequency

-- | Ask for the microphone and start detecting pitch, calling back on each
-- | animation frame that has a clear pitch (clarity above the threshold).
-- | Returns an action that stops listening and releases the mic. Triggers the
-- | browser's mic prompt, so call it from a user gesture.
startMic :: (Pitch -> Effect Unit) -> Aff (Effect Unit)
startMic onPitch = do
  stream <- toAffE requestMicImpl
  liftEffect (listen stream onPitch)

listen :: MediaStream -> (Pitch -> Effect Unit) -> Effect (Effect Unit)
listen stream onPitch = do
  context <- newAudioContext
  analyser <- runEffectFn3 newAnalyserImpl context stream fftSize
  detector <- Pitchy.forFloat32Array fftSize
  Pitchy.setMinVolumeDecibels loudnessFloor detector
  samples <- runEffectFn1 newSamplesImpl (Pitchy.inputLength detector)
  running <- Ref.new true
  heldNote <- Ref.new (-1)
  heldFrames <- Ref.new 0
  win <- window
  let
    rate = SampleRate (sampleRate context)
    loop = do
      alive <- Ref.read running
      when alive do
        runEffectFn2 getFloatTimeDomainDataImpl analyser samples
        pitch <- Pitchy.findPitch detector samples rate
        if un Clarity pitch.clarity > clarityFloor then do
          let note = un MidiNote (frequencyToMidi pitch.frequency)
          previous <- Ref.read heldNote
          frames <- if note == previous then map (_ + 1) (Ref.read heldFrames) else pure 1
          Ref.write note heldNote
          Ref.write frames heldFrames
          when (frames >= stableFrames) (onPitch pitch)
        else
          Ref.write 0 heldFrames
        void (requestAnimationFrame loop win)
  void (requestAnimationFrame loop win)
  pure do
    Ref.write false running
    runEffectFn2 stopMicImpl stream context

fftSize :: Int
fftSize = 2048

-- | Require the same note for this many consecutive frames before reacting, so
-- | brief blips (consonants, clicks, noise) don't count — only held notes do.
stableFrames :: Int
stableFrames = 3

-- | Only react to clearly-pitched frames…
clarityFloor :: Number
clarityFloor = 0.95

-- | …that are also loud enough to be a played/sung note, not background noise.
loudnessFloor :: Decibels
loudnessFloor = Decibels (-30.0)

foreign import data MediaStream :: Type
foreign import data AudioContext :: Type
foreign import data AnalyserNode :: Type

foreign import requestMicImpl :: Effect (Promise MediaStream)

foreign import newAudioContext :: Effect AudioContext

foreign import newAnalyserImpl :: EffectFn3 AudioContext MediaStream Int AnalyserNode

foreign import sampleRate :: AudioContext -> Number

foreign import newSamplesImpl :: EffectFn1 Int Float32Array

foreign import getFloatTimeDomainDataImpl :: EffectFn2 AnalyserNode Float32Array Unit

foreign import stopMicImpl :: EffectFn2 MediaStream AudioContext Unit
