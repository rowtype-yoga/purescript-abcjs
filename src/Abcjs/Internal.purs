module Abcjs.Internal (withDefaults) where

import Data.Function.Uncurried (Fn2, runFn2)
import Prim.Row (class Union)

-- | Fill the unspecified fields of a partial options record from a full set of
-- | defaults, the provided fields winning. The `Union` constraint is the whole
-- | point: it lets a caller pass any subset of the options and nothing else,
-- | checked at compile time. The merge itself is a plain JS spread.
withDefaults
  :: forall provided rest full
   . Union provided rest full
  => { | full } -> { | provided } -> { | full }
withDefaults defaults provided = runFn2 mergeImpl defaults provided

foreign import mergeImpl :: forall full provided. Fn2 { | full } { | provided } { | full }
