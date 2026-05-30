module Abcjs.Timing
  ( TimingCallbacks
  , TimingOptions
  , newTimingCallbacks
  , start
  , stop
  , pause
  , reset
  , setProgress
  ) where

import Prelude

import Abcjs.Types (BeatNumber, Fraction, Qpm, TimingEvent, TotalBeats, TuneObject)
import Data.Nullable (Nullable)
import Data.Time.Duration (Seconds)
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, EffectFn4, mkEffectFn1, mkEffectFn3, runEffectFn1, runEffectFn2, runEffectFn4)
import Prim.Row (class Union)

-- | A standalone animation timer over a rendered tune. Drives the cursor and
-- | game logic off note timing, independent of whether audio is playing.
foreign import data TimingCallbacks :: Type

-- | Timer options as a row, so a caller supplies only what they need; anything
-- | omitted falls back to abcjs (no `qpm` means the tune's written tempo).
-- | `eventCallback` fires per note/rest/bar; abcjs passes `null` at the end of
-- | the tune, hence `Nullable`. `beatCallback` receives
-- | (beatNumber, totalBeats, totalTime).
type TimingOptions =
  ( qpm :: Qpm
  , eventCallback :: Nullable TimingEvent -> Effect Unit
  , beatCallback :: BeatNumber -> TotalBeats -> Seconds -> Effect Unit
  )

newTimingCallbacks
  :: forall provided rest
   . Union provided rest TimingOptions
  => TuneObject -> { | provided } -> Effect TimingCallbacks
newTimingCallbacks tune options =
  runEffectFn4 newTimingCallbacksImpl mkEffectFn1 mkEffectFn3 tune options

-- | The FFI gets the converters and the partial options, and converts each
-- | callback only where supplied — omitted fields are left off the abcjs object.
foreign import newTimingCallbacksImpl
  :: forall provided
   . EffectFn4
       ((Nullable TimingEvent -> Effect Unit) -> EffectFn1 (Nullable TimingEvent) Unit)
       ((BeatNumber -> TotalBeats -> Seconds -> Effect Unit) -> EffectFn3 BeatNumber TotalBeats Seconds Unit)
       TuneObject
       { | provided }
       TimingCallbacks

start :: TimingCallbacks -> Effect Unit
start = runEffectFn1 startImpl

foreign import startImpl :: EffectFn1 TimingCallbacks Unit

stop :: TimingCallbacks -> Effect Unit
stop = runEffectFn1 stopImpl

foreign import stopImpl :: EffectFn1 TimingCallbacks Unit

pause :: TimingCallbacks -> Effect Unit
pause = runEffectFn1 pauseImpl

foreign import pauseImpl :: EffectFn1 TimingCallbacks Unit

reset :: TimingCallbacks -> Effect Unit
reset = runEffectFn1 resetImpl

foreign import resetImpl :: EffectFn1 TimingCallbacks Unit

-- | Jump the cursor to a fraction of the tune (0.0 to 1.0).
setProgress :: Fraction -> TimingCallbacks -> Effect Unit
setProgress = runEffectFn2 setProgressImpl

foreign import setProgressImpl :: EffectFn2 Fraction TimingCallbacks Unit
