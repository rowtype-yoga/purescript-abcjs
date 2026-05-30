module Main where

import Prelude

import Data.Maybe (Maybe(..))
import Effect (Effect)
import Game (mkGame)
import React.Basic.DOM.Client (createRoot, renderRoot)
import Web.DOM.NonElementParentNode (getElementById)
import Web.HTML (window)
import Web.HTML.HTMLDocument (toNonElementParentNode)
import Web.HTML.Window (document)

main :: Effect Unit
main = do
  doc <- document =<< window
  root <- getElementById "root" (toNonElementParentNode doc)
  case root of
    Nothing -> pure unit
    Just container -> do
      game <- mkGame
      reactRoot <- createRoot container
      renderRoot reactRoot (game unit)
