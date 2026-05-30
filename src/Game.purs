module Game (mkGame) where

import Prelude

import Abcjs.Boomwhacker (boomwhackerColor)
import Abcjs.Highlight (fadeFill)
import Abcjs.Render (renderAbc)
import Abcjs.Synth (PlayNote, playEvent)
import Abcjs.Types (Abc(..), Color(..), Instrument(..), Measures(..), MidiNote(..), Selector(..), Velocity(..))
import Data.Array (find, (!!))
import Data.Foldable (for_)
import Data.Maybe (Maybe, fromMaybe)
import Data.Newtype (un)
import Data.Time.Duration (Milliseconds(..))
import Data.Tuple (fst, snd)
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)
import Effect.Aff (launchAff_)
import Effect.Random (randomInt)
import Effect.Timer (setTimeout)
import React.Basic (JSX)
import React.Basic.DOM as R
import React.Basic.DOM.Events (capture_)
import React.Basic.Hooks (Component, component, useEffect, useState)
import React.Basic.Hooks as React
import Web.DOM.ParentNode (QuerySelector(..), querySelector)
import Web.HTML (window)
import Web.HTML.HTMLDocument as HTMLDocument
import Web.HTML.Window (document)

data Status = Idle | Hit | Miss

derive instance Eq Status

mkGame :: Component Unit
mkGame =
  component "BoomwhackerGame" \_ -> React.do
    target /\ setTarget <- useState 60
    score /\ setScore <- useState 0
    status /\ setStatus <- useState Idle
    useEffect target do
      _ <- renderAbc (Selector staffId) (Abc (toAbc target)) {}
      pure (pure unit)
    let
      guess midi = do
        launchAff_ (playEvent [ playNote midi ] (Milliseconds 1000.0))
        if midi == target then do
          setScore (_ + 1)
          setStatus (const Hit)
          colorStaffNote target
          void $ setTimeout 1200 do
            next <- randomTarget
            setTarget (const next)
            setStatus (const Idle)
        else
          setStatus (const Miss)
    pure (view score status guess)

view :: Int -> Status -> (Int -> Effect Unit) -> JSX
view score status guess =
  R.div
    { style: R.css { fontFamily: "system-ui, sans-serif", textAlign: "center", padding: "2rem" }
    , children:
        [ R.h1_ [ R.text "Boomwhacker Sight-Reading" ]
        , R.p_ [ R.text ("Click the colour that matches the note.  Score: " <> show score) ]
        , R.div { id: staffId, style: R.css { minHeight: "120px" } }
        , R.div
            { style: R.css { display: "flex", gap: "10px", justifyContent: "center", marginTop: "1rem" }
            , children: map (button guess) naturals
            }
        , R.p { style: R.css { height: "28px", fontSize: "22px" }, children: [ R.text (mark status) ] }
        ]
    }
  where
  mark = case _ of
    Hit -> "✓"
    Miss -> "✗ try again"
    Idle -> ""

button :: (Int -> Effect Unit) -> (Int /\ String) -> JSX
button guess (midi /\ label) =
  R.button
    { onClick: capture_ (guess midi)
    , style: R.css
        { background: un Color (boomwhackerColor (MidiNote midi))
        , color: "white"
        , border: "none"
        , borderRadius: "10px"
        , width: "52px"
        , height: "52px"
        , fontSize: "20px"
        , fontWeight: "bold"
        , cursor: "pointer"
        }
    , children: [ R.text label ]
    }

-- | The seven natural notes of the C-major octave above middle C.
naturals :: Array (Int /\ String)
naturals =
  [ 60 /\ "C", 62 /\ "D", 64 /\ "E", 65 /\ "F", 67 /\ "G", 69 /\ "A", 71 /\ "B" ]

toAbc :: Int -> String
toAbc midi = "X:1\nL:1/1\nK:C\n" <> fromMaybe "C" (labelOf midi)

labelOf :: Int -> Maybe String
labelOf midi = map snd (find (\(n /\ _) -> n == midi) naturals)

playNote :: Int -> PlayNote
playNote midi =
  { pitch: MidiNote midi
  , duration: Measures 1.0
  , volume: Velocity 100
  , instrument: Instrument 0
  }

randomTarget :: Effect Int
randomTarget = do
  i <- randomInt 0 6
  pure (fromMaybe 60 (map fst (naturals !! i)))

colorStaffNote :: Int -> Effect Unit
colorStaffNote midi = do
  doc <- document =<< window
  el <- querySelector (QuerySelector ("#" <> staffId <> " .abcjs-note")) (HTMLDocument.toParentNode doc)
  for_ el (fadeFill (Milliseconds 500.0) (boomwhackerColor (MidiNote midi)))

staffId :: String
staffId = "staff"
