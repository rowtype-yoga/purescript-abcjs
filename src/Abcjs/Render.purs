module Abcjs.Render
  ( RenderData
  , RenderParams
  , ClickListener
  , defaultRenderParams
  , renderAbc
  , parseOnly
  ) where

import Abcjs.Types (AbcElem, Abc, AddClasses(..), Analysis, Classes, DragContext, Pixels(..), Responsive, Scale(..), Selector, TuneNumber, TuneObject, resize)
import Data.Unit (Unit)
import Effect (Effect)
import Effect.Uncurried (EffectFn5, EffectFn6, mkEffectFn6, runEffectFn5)
import Prim.Row (class Union)
import Web.UIEvent.MouseEvent (MouseEvent)

-- | The abcjs render options with sensible defaults. `responsive: resize` makes
-- | the SVG scale to its container; `add_classes` tags elements for styling.
type RenderData =
  ( scale :: Scale
  , staffwidth :: Pixels
  , responsive :: Responsive
  , add_classes :: AddClasses
  )

-- | Fired when the user clicks a notation element: which element, which tune,
-- | its CSS classes, abcjs's analysis, a drag context, and the DOM event.
type ClickListener =
  AbcElem -> TuneNumber -> Classes -> Analysis -> DragContext -> MouseEvent -> Effect Unit

-- | Everything `renderAbc` accepts: the defaulted data plus an optional
-- | `clickListener` (absent = non-interactive, which abcjs handles natively).
type RenderParams = ( clickListener :: ClickListener | RenderData )

defaultRenderParams :: { | RenderData }
defaultRenderParams =
  { scale: Scale 1.0
  , staffwidth: Pixels 740.0
  , responsive: resize
  , add_classes: AddClasses true
  }

-- | Draw ABC notation into the element matched by a selector. Pass only the
-- | params you want to override (`{}`, `{ scale: Scale 2.0 }`,
-- | `{ clickListener: \el _ _ _ _ ev -> … }`); the data fields fall back to
-- | `defaultRenderParams`. Returns the rendered tunes.
renderAbc
  :: forall provided rest
   . Union provided rest RenderParams
  => Selector -> Abc -> { | provided } -> Effect (Array TuneObject)
renderAbc selector abc provided =
  runEffectFn5 renderAbcImpl mkEffectFn6 selector abc defaultRenderParams provided

-- | The FFI merges the data defaults under the provided record and, when a
-- | `clickListener` was supplied, uncurries it for abcjs.
foreign import renderAbcImpl
  :: forall provided
   . EffectFn5
       (ClickListener -> EffectFn6 AbcElem TuneNumber Classes Analysis DragContext MouseEvent Unit)
       Selector
       Abc
       { | RenderData }
       { | provided }
       (Array TuneObject)

-- | Parse ABC without drawing anything — no DOM required.
-- | Useful for generating and inspecting phrases in game logic.
parseOnly :: Abc -> Array TuneObject
parseOnly = parseOnlyImpl

foreign import parseOnlyImpl :: Abc -> Array TuneObject
