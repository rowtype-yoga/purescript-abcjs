module Abcjs.Render
  ( RenderParams
  , defaultRenderParams
  , renderAbc
  , parseOnly
  ) where

import Abcjs.Types (Abc, Selector, TuneObject)
import Effect (Effect)
import Effect.Uncurried (EffectFn3, runEffectFn3)

-- | The subset of abcjs render options most relevant to a game.
-- | `responsive: "resize"` makes the SVG scale to its container,
-- | `add_classes: true` tags each element so notes are stylable/targetable.
type RenderParams =
  { scale :: Number
  , staffwidth :: Number
  , responsive :: String
  , add_classes :: Boolean
  }

defaultRenderParams :: RenderParams
defaultRenderParams =
  { scale: 1.0
  , staffwidth: 740.0
  , responsive: "resize"
  , add_classes: true
  }

-- | Draw ABC notation into the element matched by a selector.
-- | Returns the rendered tunes to feed into the synth and timing APIs.
renderAbc :: Selector -> Abc -> RenderParams -> Effect (Array TuneObject)
renderAbc = runEffectFn3 renderAbcImpl

foreign import renderAbcImpl :: EffectFn3 Selector Abc RenderParams (Array TuneObject)

-- | Parse ABC without drawing anything — no DOM required.
-- | Useful for generating and inspecting phrases in game logic.
parseOnly :: Abc -> Array TuneObject
parseOnly = parseOnlyImpl

foreign import parseOnlyImpl :: Abc -> Array TuneObject
