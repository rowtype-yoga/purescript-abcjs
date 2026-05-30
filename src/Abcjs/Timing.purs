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
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, mkEffectFn1, mkEffectFn3, runEffectFn1, runEffectFn2)

-- | A standalone animation timer over a rendered tune. Drives the cursor and
-- | game logic off note timing, independent of whether audio is playing.
foreign import data TimingCallbacks :: Type

-- | `eventCallback` fires per note/rest/bar; abcjs passes `null` at the end of
-- | the tune, hence `Nullable`. `beatCallback` receives
-- | (beatNumber, totalBeats, totalTime). `qpm` overrides the tempo.
type TimingOptions =
  { qpm :: Number
  , eventCallback :: Nullable TimingEvent -> Effect Unit
  , beatCallback :: Number -> Number -> Number -> Effect Unit
  }

-- | The shape abcjs actually calls: uncurried. Built from `TimingOptions`.
type TimingOptionsImpl =
  { qpm :: Number
  , eventCallback :: EffectFn1 (Nullable TimingEvent) Unit
  , beatCallback :: EffectFn3 Number Number Number Unit
  }

newTimingCallbacks :: TuneObject -> TimingOptions -> Effect TimingCallbacks
newTimingCallbacks tune options =
  runEffectFn2 newTimingCallbacksImpl tune (uncurried options)
  where
  uncurried o =
    { qpm: o.qpm
    , eventCallback: mkEffectFn1 o.eventCallback
    , beatCallback: mkEffectFn3 o.beatCallback
    }

foreign import newTimingCallbacksImpl :: EffectFn2 TuneObject TimingOptionsImpl TimingCallbacks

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
setProgress :: Number -> TimingCallbacks -> Effect Unit
setProgress = runEffectFn2 setProgressImpl

foreign import setProgressImpl :: EffectFn2 Number TimingCallbacks Unit
