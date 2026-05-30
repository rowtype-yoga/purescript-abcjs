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

import Abcjs.Types (TimingEvent, TuneObject)
import Data.Nullable (Nullable)
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn3)

-- | A standalone animation timer over a rendered tune. Drives the cursor and
-- | game logic off note timing, independent of whether audio is playing.
foreign import data TimingCallbacks :: Type

-- | `eventCallback` fires per note/rest/bar; abcjs passes `null` at the end of
-- | the tune, hence `Nullable`. `beatCallback` receives
-- | (beatNumber, totalBeats, totalTime). `qpm` overrides the tempo.
type TimingOptions =
  { qpm :: Number
  , eventCallback :: EffectFn1 (Nullable TimingEvent) Unit
  , beatCallback :: EffectFn3 Number Number Number Unit
  }

newTimingCallbacks :: TuneObject -> TimingOptions -> Effect TimingCallbacks
newTimingCallbacks = newTimingCallbacksImpl

foreign import newTimingCallbacksImpl :: TuneObject -> TimingOptions -> Effect TimingCallbacks

start :: TimingCallbacks -> Effect Unit
start = startImpl

foreign import startImpl :: TimingCallbacks -> Effect Unit

stop :: TimingCallbacks -> Effect Unit
stop = stopImpl

foreign import stopImpl :: TimingCallbacks -> Effect Unit

pause :: TimingCallbacks -> Effect Unit
pause = pauseImpl

foreign import pauseImpl :: TimingCallbacks -> Effect Unit

reset :: TimingCallbacks -> Effect Unit
reset = resetImpl

foreign import resetImpl :: TimingCallbacks -> Effect Unit

-- | Jump the cursor to a fraction of the tune (0.0 to 1.0).
setProgress :: Number -> TimingCallbacks -> Effect Unit
setProgress = setProgressImpl

foreign import setProgressImpl :: Number -> TimingCallbacks -> Effect Unit
