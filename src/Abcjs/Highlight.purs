module Abcjs.Highlight
  ( setFill
  , clearFill
  , fadeFill
  , colorEvent
  , clearEventColor
  , fadeColorEvent
  ) where

import Prelude

import Abcjs.Types (Color(..), TimingEvent, eventElements)
import Data.Foldable (for_)
import Data.Newtype (un)
import Data.Time.Duration (Milliseconds)
import Effect (Effect)
import Effect.Uncurried (EffectFn3, runEffectFn3)
import Web.DOM (Element)
import Web.DOM.Element (removeAttribute, setAttribute)

-- | Set one note element's `fill` colour immediately.
setFill :: Color -> Element -> Effect Unit
setFill color = setAttribute "fill" (un Color color)

-- | Drop a note element's `fill` override, reverting to its drawn colour.
clearFill :: Element -> Effect Unit
clearFill = removeAttribute "fill"

-- | Transition a note element's `fill` to a colour over the given duration
-- | (a CSS `fill` transition on the element's inline style).
fadeFill :: Milliseconds -> Color -> Element -> Effect Unit
fadeFill = runEffectFn3 fadeFillImpl

foreign import fadeFillImpl :: EffectFn3 Milliseconds Color Element Unit

-- | Colour every SVG node of an event's note(s) at once. Call from a
-- | `CursorControl`/`TimingCallbacks` handler to flash a note on a hit.
colorEvent :: Color -> TimingEvent -> Effect Unit
colorEvent color event =
  for_ (eventElements event) \notes ->
    for_ notes (setFill color)

-- | Revert an event's notes to their drawn colour — e.g. on the previously
-- | highlighted event as the cursor advances.
clearEventColor :: TimingEvent -> Effect Unit
clearEventColor event =
  for_ (eventElements event) \notes ->
    for_ notes clearFill

-- | Fade every SVG node of an event's note(s) to a colour over a duration.
fadeColorEvent :: Milliseconds -> Color -> TimingEvent -> Effect Unit
fadeColorEvent ms color event =
  for_ (eventElements event) \notes ->
    for_ notes (fadeFill ms color)
