module Abcjs.Synth
  ( SynthController
  , CursorControl
  , ControlOptions
  , defaultControlOptions
  , supportsAudio
  , newSynthController
  , PlayNote
  , playEvent
  , load
  , setTune
  , play
  , pause
  , restart
  , seekSeconds
  , seekBeats
  , seekFraction
  , setWarp
  , toggleLoop
  , download
  ) where

import Prelude

import Abcjs.Internal (withDefaults)
import Abcjs.Types (BeatNumber, Display(..), FileName, Fraction, Instrument, Measures, MidiNote, Percent, Selector, TimingEvent, TotalBeats, TuneObject, UserAction, Velocity)
import Data.Time.Duration (Milliseconds, Seconds)
import Effect (Effect)
import Effect.Aff (Aff)
import Promise (Promise)
import Promise.Aff (toAffE)
import Effect.Uncurried (EffectFn1, EffectFn2, EffectFn3, EffectFn6, mkEffectFn1, mkEffectFn3, runEffectFn1, runEffectFn2, runEffectFn3, runEffectFn6)
import Prim.Row (class Union)

-- | The high-level player: a transport plus an optional on-page control panel.
foreign import data SynthController :: Type

-- | The callbacks abcjs fires while a tune plays — this is the hook that drives
-- | the follow-along cursor and any per-note/per-beat game logic, as a row so a
-- | caller wires up only the ones they need (abcjs ignores the ones they leave
-- | out). `onBeat` receives (beatNumber, totalBeats, totalTime).
type CursorControl =
  ( onStart :: Effect Unit
  , onEvent :: TimingEvent -> Effect Unit
  , onBeat :: BeatNumber -> TotalBeats -> Seconds -> Effect Unit
  , onFinished :: Effect Unit
  )

-- | Which buttons the rendered control panel shows.
type ControlOptions =
  ( displayPlay :: Display
  , displayProgress :: Display
  , displayLoop :: Display
  , displayRestart :: Display
  , displayWarp :: Display
  )

defaultControlOptions :: { | ControlOptions }
defaultControlOptions =
  { displayPlay: Display true
  , displayProgress: Display true
  , displayLoop: Display true
  , displayRestart: Display true
  , displayWarp: Display true
  }

-- | Whether this browser can play synthesized audio at all.
foreign import supportsAudio :: Effect Boolean

foreign import newSynthController :: Effect SynthController

-- | A note to sound immediately via `playEvent` — e.g. on player input.
-- | `duration` is in whole-note units (a quarter note in 4/4 is `Measures 0.25`).
type PlayNote =
  { pitch :: MidiNote
  , duration :: Measures
  , volume :: Velocity
  , instrument :: Instrument
  }

-- | Sound a chord/note right now, scaling durations by `millisecondsPerMeasure`.
-- | Needs an active audio context (e.g. after a `SynthController` has run, or
-- | `supportsAudio` plus a user gesture). Resolves when playback is scheduled.
playEvent :: Array PlayNote -> Milliseconds -> Aff Unit
playEvent notes millisecondsPerMeasure =
  toAffE (runEffectFn2 playEventImpl notes millisecondsPerMeasure)

foreign import playEventImpl :: EffectFn2 (Array PlayNote) Milliseconds (Promise Unit)

-- | Attach the controller to a control-panel element and a cursor control.
-- | Wire up only the cursor callbacks you care about and only the panel buttons
-- | you want overridden; everything else is left to abcjs / the defaults.
load
  :: forall providedCursor restCursor providedOpts restOpts
   . Union providedCursor restCursor CursorControl
  => Union providedOpts restOpts ControlOptions
  => Selector
  -> { | providedCursor }
  -> { | providedOpts }
  -> SynthController
  -> Effect Unit
load selector cursor providedOpts controller =
  runEffectFn6 loadImpl mkEffectFn1 mkEffectFn3 selector cursor options controller
  where
  options = withDefaults defaultControlOptions providedOpts

-- | The FFI receives the curried-to-uncurried converters and the partial cursor
-- | record, and applies a converter per field only where the caller supplied
-- | one — so omitted callbacks stay absent and abcjs simply skips them.
foreign import loadImpl
  :: forall providedCursor
   . EffectFn6
       ((TimingEvent -> Effect Unit) -> EffectFn1 TimingEvent Unit)
       ((BeatNumber -> TotalBeats -> Seconds -> Effect Unit) -> EffectFn3 BeatNumber TotalBeats Seconds Unit)
       Selector
       { | providedCursor }
       { | ControlOptions }
       SynthController
       Unit

-- | Prime a tune for playback. The `Boolean` says whether this was triggered
-- | by a user gesture, which lets the browser unlock the audio context.
setTune :: TuneObject -> UserAction -> SynthController -> Aff Unit
setTune tune userAction controller = toAffE (runEffectFn3 setTuneImpl tune userAction controller)

foreign import setTuneImpl :: EffectFn3 TuneObject UserAction SynthController (Promise Unit)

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
seekSeconds :: Seconds -> SynthController -> Effect Unit
seekSeconds = runEffectFn2 seekSecondsImpl

foreign import seekSecondsImpl :: EffectFn2 Seconds SynthController Unit

-- | Jump to a position given as a beat number.
seekBeats :: BeatNumber -> SynthController -> Effect Unit
seekBeats = runEffectFn2 seekBeatsImpl

foreign import seekBeatsImpl :: EffectFn2 BeatNumber SynthController Unit

-- | Jump to a fraction of the tune (0.0 to 1.0).
seekFraction :: Fraction -> SynthController -> Effect Unit
seekFraction = runEffectFn2 seekFractionImpl

foreign import seekFractionImpl :: EffectFn2 Fraction SynthController Unit

-- | Set tempo as a percentage of the written tempo (100.0 = as written).
setWarp :: Percent -> SynthController -> Effect Unit
setWarp = runEffectFn2 setWarpImpl

foreign import setWarpImpl :: EffectFn2 Percent SynthController Unit

toggleLoop :: SynthController -> Effect Unit
toggleLoop = runEffectFn1 toggleLoopImpl

foreign import toggleLoopImpl :: EffectFn1 SynthController Unit

-- | Download the rendered tune as a WAV file under the given name.
download :: FileName -> SynthController -> Effect Unit
download = runEffectFn2 downloadImpl

foreign import downloadImpl :: EffectFn2 FileName SynthController Unit
