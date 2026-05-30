module Abcjs.Render
  ( RenderParams
  , defaultRenderParams
  , renderAbc
  , parseOnly
  ) where

import Effect (Effect)
import Abcjs.Types (TuneObject)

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

-- | Draw ABC notation into the element matched by a CSS selector (or id).
-- | Returns the rendered tunes to feed into the synth and timing APIs.
renderAbc :: String -> String -> RenderParams -> Effect (Array TuneObject)
renderAbc = renderAbcImpl

foreign import renderAbcImpl :: String -> String -> RenderParams -> Effect (Array TuneObject)

-- | Parse ABC without drawing anything — no DOM required.
-- | Useful for generating and inspecting phrases in game logic.
parseOnly :: String -> Array TuneObject
parseOnly = parseOnlyImpl

foreign import parseOnlyImpl :: String -> Array TuneObject
