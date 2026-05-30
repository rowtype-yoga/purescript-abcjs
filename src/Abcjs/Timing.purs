module Abcjs.Timing
  ( TimingCallbacks
  , TimingOptions
  , defaultTimingOptions
  , newTimingCallbacks
  , start
  , stop
  , pause
  , reset
  , setProgress
  ) where

import Prelude

import Abcjs.Internal (withDefaults)
import Abcjs.Types (TimingEvent, TuneObject)
import Data.Nullable (Nullable)
import Effect (Effect)
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, mkEffectFn1, mkEffectFn3, runEffectFn1, runEffectFn2)
import Prim.Row (class Union)

-- | A standalone animation timer over a rendered tune. Drives the cursor and
-- | game logic off note timing, independent of whether audio is playing.
foreign import data TimingCallbacks :: Type

-- | Timer options as a row, so a caller supplies only what they need.
-- | `eventCallback` fires per note/rest/bar; abcjs passes `null` at the end of
-- | the tune, hence `Nullable`. `beatCallback` receives
-- | (beatNumber, totalBeats, totalTime). `qpm` overrides the tempo.
type TimingOptions =
  ( qpm :: Number
  , eventCallback :: Nullable TimingEvent -> Effect Unit
  , beatCallback :: Number -> Number -> Number -> Effect Unit
  )

-- | `qpm: 0.0` is treated by abcjs as "use the tune's written tempo".
defaultTimingOptions :: { | TimingOptions }
defaultTimingOptions =
  { qpm: 0.0
  , eventCallback: \_ -> pure unit
  , beatCallback: \_ _ _ -> pure unit
  }

-- | The shape abcjs actually calls: uncurried. Built from `TimingOptions`.
type TimingOptionsImpl =
  { qpm :: Number
  , eventCallback :: EffectFn1 (Nullable TimingEvent) Unit
  , beatCallback :: EffectFn3 Number Number Number Unit
  }

newTimingCallbacks
  :: forall provided rest
   . Union provided rest TimingOptions
  => TuneObject -> { | provided } -> Effect TimingCallbacks
newTimingCallbacks tune provided =
  runEffectFn2 newTimingCallbacksImpl tune (toImpl (withDefaults defaultTimingOptions provided))
  where
  toImpl o =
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
