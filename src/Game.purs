module Game (mkGame) where

import Prelude

import Abcjs.Boomwhacker (boomwhackerColor)
import Abcjs.Highlight (fadeFill)
import Abcjs.Render (renderAbc)
import Abcjs.Synth (PlayNote, playEvent)
import Abcjs.Types (Abc(..), Color(..), Instrument(..), Measures(..), MidiNote(..), Pixels(..), Scale(..), Selector(..), Velocity(..))
import Data.Array (find, (!!))
import Data.Foldable (for_)
import Data.Maybe (Maybe, fromMaybe)
import Data.Newtype (un)
import Data.Time.Duration (Milliseconds(..))
import Data.Tuple (fst, snd)
import Data.Tuple.Nested (type (/\), (/\))
import Effect (Effect)
import Data.Either (Either(..))
import Effect.Aff (launchAff_, try)
import Effect.Class (liftEffect)
import Effect.Random (randomInt)
import Effect.Timer (setTimeout)
import Mic (detectedNote, startMic)
import React.Basic (JSX)
import React.Basic.DOM as R
import React.Basic.DOM.Events (capture_)
import React.Basic.Hooks (Component, component, readRef, useEffect, useRef, useState, writeRef)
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
    listening /\ setListening <- useState false
    targetRef <- useRef target
    lockRef <- useRef false
    stopRef <- useRef (pure unit :: Effect Unit)
    useEffect target do
      _ <- renderAbc (Selector staffId) (Abc (toAbc target)) { staffwidth: Pixels 180.0, scale: Scale 3.3 }
      writeRef targetRef target
      writeRef lockRef false
      pure (pure unit)
    let
      registerHit midi = do
        locked <- readRef lockRef
        unless locked do
          writeRef lockRef true
          setScore (_ + 1)
          setStatus (const Hit)
          colorStaffNote midi
          void $ setTimeout 1200 do
            next <- randomTarget
            setTarget (const next)
            setStatus (const Idle)
      guess midi = do
        launchAff_ (playEvent [ playNote midi ] (Milliseconds 1000.0))
        if midi == target then registerHit midi
        else setStatus (const Miss)
      heardPitch detected = do
        current <- readRef targetRef
        when (samePitchClass (un MidiNote (detectedNote detected)) current) (registerHit current)
      toggleListen =
        if listening then do
          join (readRef stopRef)
          writeRef stopRef (pure unit)
          setListening (const false)
        else do
          setListening (const true)
          launchAff_ do
            result <- try (startMic heardPitch)
            liftEffect case result of
              Right stop -> writeRef stopRef stop
              Left _ -> setListening (const false) -- mic denied/unavailable
    pure (view score status listening guess toggleListen)

samePitchClass :: Int -> Int -> Boolean
samePitchClass a b = mod a 12 == mod b 12

view :: Int -> Status -> Boolean -> (Int -> Effect Unit) -> Effect Unit -> JSX
view score status listening guess toggleListen =
  R.div
    { style: R.css { fontFamily: "system-ui, sans-serif", textAlign: "center", padding: "2rem", zoom: "2" }
    , children:
        [ R.h1_ [ R.text "Boomwhacker Sight-Reading" ]
        , R.p_ [ R.text ("Click the colour — or sing/play the note.  Score: " <> show score) ]
        , R.div
            { id: staffId
            , style: R.css { minHeight: "120px", display: "flex", justifyContent: "center", alignItems: "center" }
            }
        , R.div
            { style: R.css { display: "flex", gap: "10px", justifyContent: "center", marginTop: "1rem" }
            , children: map (button guess) naturals
            }
        , R.p { style: R.css { height: "28px", fontSize: "22px" }, children: [ R.text (mark status) ] }
        , R.button
            { onClick: capture_ toggleListen
            , style: R.css
                { padding: "10px 18px"
                , fontSize: "16px"
                , borderRadius: "8px"
                , border: "1px solid #ccc"
                , cursor: "pointer"
                , background: if listening then "#e22" else "#eee"
                , color: if listening then "white" else "black"
                }
            , children: [ R.text (if listening then "🛑 Stop listening" else "🎤 Listen") ]
            }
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
