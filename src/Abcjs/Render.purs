module Abcjs.Render
  ( RenderParams
  , defaultRenderParams
  , renderAbc
  , parseOnly
  ) where

import Abcjs.Internal (withDefaults)
import Abcjs.Types (Abc, Selector, TuneObject)
import Effect (Effect)
import Effect.Uncurried (EffectFn3, runEffectFn3)
import Prim.Row (class Union)

-- | The abcjs render options this binding knows about, as a row so a caller
-- | overrides only what they need. `responsive: "resize"` makes the SVG scale
-- | to its container; `add_classes: true` tags elements for styling/targeting.
type RenderParams =
  ( scale :: Number
  , staffwidth :: Number
  , responsive :: String
  , add_classes :: Boolean
  )

defaultRenderParams :: { | RenderParams }
defaultRenderParams =
  { scale: 1.0
  , staffwidth: 740.0
  , responsive: "resize"
  , add_classes: true
  }

-- | Draw ABC notation into the element matched by a selector. Pass only the
-- | params you want to override (`{}`, `{ scale: 2.0 }`, …); the rest come from
-- | `defaultRenderParams`. Returns the rendered tunes.
renderAbc
  :: forall provided rest
   . Union provided rest RenderParams
  => Selector -> Abc -> { | provided } -> Effect (Array TuneObject)
renderAbc selector abc provided =
  runEffectFn3 renderAbcImpl selector abc (withDefaults defaultRenderParams provided)

foreign import renderAbcImpl :: EffectFn3 Selector Abc { | RenderParams } (Array TuneObject)

-- | Parse ABC without drawing anything — no DOM required.
-- | Useful for generating and inspecting phrases in game logic.
parseOnly :: Abc -> Array TuneObject
parseOnly = parseOnlyImpl

foreign import parseOnlyImpl :: Abc -> Array TuneObject
