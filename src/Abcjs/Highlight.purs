module Abcjs.Highlight
  ( colorEvent
  , clearEventColor
  ) where

import Prelude

import Abcjs.Types (Color(..), TimingEvent, eventElements)
import Data.Foldable (for_)
import Data.Newtype (un)
import Effect (Effect)
import Web.DOM.Element (removeAttribute, setAttribute)

-- | Colour every note of an event by setting the `fill` on its SVG nodes.
-- | Call this from a `CursorControl`/`TimingCallbacks` event handler to flash a
-- | note green on a correct hit, say.
colorEvent :: Color -> TimingEvent -> Effect Unit
colorEvent color event =
  for_ (eventElements event) \notes ->
    for_ notes (setAttribute "fill" (un Color color))

-- | Revert an event's notes to their drawn colour by dropping the `fill`
-- | override — e.g. on the previously highlighted event as the cursor advances.
clearEventColor :: TimingEvent -> Effect Unit
clearEventColor event =
  for_ (eventElements event) \notes ->
    for_ notes (removeAttribute "fill")
