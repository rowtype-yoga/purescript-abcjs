module Abcjs.Synth
  ( SynthController
  , CursorControl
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

import Abcjs.Types (TimingEvent, TuneObject)
import Control.Promise (Promise, toAffE)
import Effect (Effect)
import Effect.Aff (Aff)
import Effect.Uncurried (EffectFn1, EffectFn3)

-- | The high-level player: a transport plus an optional on-page control panel.
foreign import data SynthController :: Type

-- | The callbacks abcjs fires while a tune plays — this is the hook that
-- | drives the follow-along cursor and any per-note/per-beat game logic.
-- | `onBeat` receives (beatNumber, totalBeats, totalTime).
type CursorControl =
  { onStart :: Effect Unit
  , onEvent :: EffectFn1 TimingEvent Unit
  , onBeat :: EffectFn3 Number Number Number Unit
  , onFinished :: Effect Unit
  }

-- | Which buttons the rendered control panel shows.
type ControlOptions =
  { displayPlay :: Boolean
  , displayProgress :: Boolean
  , displayLoop :: Boolean
  , displayRestart :: Boolean
  , displayWarp :: Boolean
  }

defaultControlOptions :: ControlOptions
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
load :: String -> CursorControl -> ControlOptions -> SynthController -> Effect Unit
load = loadImpl

foreign import loadImpl :: String -> CursorControl -> ControlOptions -> SynthController -> Effect Unit

-- | Prime a tune for playback. The `Boolean` says whether this was triggered
-- | by a user gesture, which lets the browser unlock the audio context.
setTune :: TuneObject -> Boolean -> SynthController -> Aff Unit
setTune tune userAction controller = toAffE (setTuneImpl tune userAction controller)

foreign import setTuneImpl :: TuneObject -> Boolean -> SynthController -> Effect (Promise Unit)

-- | Toggle play/pause.
play :: SynthController -> Effect Unit
play = playImpl

foreign import playImpl :: SynthController -> Effect Unit

pause :: SynthController -> Effect Unit
pause = pauseImpl

foreign import pauseImpl :: SynthController -> Effect Unit

restart :: SynthController -> Effect Unit
restart = restartImpl

foreign import restartImpl :: SynthController -> Effect Unit

-- | Jump to a position given in seconds.
seekSeconds :: Number -> SynthController -> Effect Unit
seekSeconds = seekSecondsImpl

foreign import seekSecondsImpl :: Number -> SynthController -> Effect Unit

-- | Set tempo as a percentage of the written tempo (100.0 = as written).
setWarp :: Number -> SynthController -> Effect Unit
setWarp = setWarpImpl

foreign import setWarpImpl :: Number -> SynthController -> Effect Unit

toggleLoop :: SynthController -> Effect Unit
toggleLoop = toggleLoopImpl

foreign import toggleLoopImpl :: SynthController -> Effect Unit
