module Abcjs.Synth
  ( SynthController
  , CursorControl
  , defaultCursorControl
  , ControlOptions
  , defaultControlOptions
  , supportsAudio
  , newSynthController
  , load
  , setTune
  , play
  , pause
  , restart
  , seekSeconds
  , setWarp
  , toggleLoop
  ) where

import Prelude

import Abcjs.Internal (withDefaults)
import Abcjs.Types (Selector, TimingEvent, TuneObject)
import Control.Promise (Promise, toAffE)
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, EffectFn4, mkEffectFn1, mkEffectFn3, runEffectFn1, runEffectFn2, runEffectFn3, runEffectFn4)
import Prim.Row (class Union)

-- | The high-level player: a transport plus an optional on-page control panel.
foreign import data SynthController :: Type

-- | The callbacks abcjs fires while a tune plays — this is the hook that drives
-- | the follow-along cursor and any per-note/per-beat game logic, as a row so a
-- | caller wires up only the ones they need. `onBeat` receives
-- | (beatNumber, totalBeats, totalTime).
type CursorControl =
  ( onStart :: Effect Unit
  , onEvent :: TimingEvent -> Effect Unit
  , onBeat :: Number -> Number -> Number -> Effect Unit
  , onFinished :: Effect Unit
  )

defaultCursorControl :: { | CursorControl }
defaultCursorControl =
  { onStart: pure unit
  , onEvent: \_ -> pure unit
  , onBeat: \_ _ _ -> pure unit
  , onFinished: pure unit
  }

-- | The shape abcjs actually calls: uncurried, so its plain JS invocations
-- | (`cursorControl.onEvent(ev)`) line up. Built from `CursorControl` in `load`.
type CursorControlImpl =
  { onStart :: Effect Unit
  , onEvent :: EffectFn1 TimingEvent Unit
  , onBeat :: EffectFn3 Number Number Number Unit
  , onFinished :: Effect Unit
  }

-- | Which buttons the rendered control panel shows.
type ControlOptions =
  ( displayPlay :: Boolean
  , displayProgress :: Boolean
  , displayLoop :: Boolean
  , displayRestart :: Boolean
  , displayWarp :: Boolean
  )

defaultControlOptions :: { | ControlOptions }
defaultControlOptions =
  { displayPlay: true
  , displayProgress: true
  , displayLoop: true
  , displayRestart: true
  , displayWarp: true
  }

-- | Whether this browser can play synthesized audio at all.
foreign import supportsAudio :: Effect Boolean

foreign import newSynthController :: Effect SynthController

-- | Attach the controller to a control-panel element and a cursor control.
-- | Pass only the cursor callbacks and panel buttons you want; the rest default.
load
  :: forall providedCursor restCursor providedOpts restOpts
   . Union providedCursor restCursor CursorControl
  => Union providedOpts restOpts ControlOptions
  => Selector -> { | providedCursor } -> { | providedOpts } -> SynthController -> Effect Unit
load selector providedCursor providedOpts controller =
  runEffectFn4 loadImpl selector cursor options controller
  where
  cursor = toImpl (withDefaults defaultCursorControl providedCursor)
  options = withDefaults defaultControlOptions providedOpts
  toImpl cc =
    { onStart: cc.onStart
    , onEvent: mkEffectFn1 cc.onEvent
    , onBeat: mkEffectFn3 cc.onBeat
    , onFinished: cc.onFinished
    }

foreign import loadImpl :: EffectFn4 Selector CursorControlImpl { | ControlOptions } SynthController Unit

-- | Prime a tune for playback. The `Boolean` says whether this was triggered
-- | by a user gesture, which lets the browser unlock the audio context.
setTune :: TuneObject -> Boolean -> SynthController -> Aff Unit
setTune tune userAction controller = toAffE (runEffectFn3 setTuneImpl tune userAction controller)

foreign import setTuneImpl :: EffectFn3 TuneObject Boolean SynthController (Promise Unit)

-- | Toggle play/pause.
play :: SynthController -> Effect Unit
play = runEffectFn1 playImpl

foreign import playImpl :: EffectFn1 SynthController Unit

pause :: SynthController -> Effect Unit
pause = runEffectFn1 pauseImpl

foreign import pauseImpl :: EffectFn1 SynthController Unit

restart :: SynthController -> Effect Unit
restart = runEffectFn1 restartImpl

foreign import restartImpl :: EffectFn1 SynthController Unit

-- | Jump to a position given in seconds.
seekSeconds :: Number -> SynthController -> Effect Unit
seekSeconds = runEffectFn2 seekSecondsImpl

foreign import seekSecondsImpl :: EffectFn2 Number SynthController Unit

-- | Set tempo as a percentage of the written tempo (100.0 = as written).
setWarp :: Number -> SynthController -> Effect Unit
setWarp = runEffectFn2 setWarpImpl

foreign import setWarpImpl :: EffectFn2 Number SynthController Unit

toggleLoop :: SynthController -> Effect Unit
toggleLoop = runEffectFn1 toggleLoopImpl

foreign import toggleLoopImpl :: EffectFn1 SynthController Unit
