module Test.Main where

import Prelude

import Abcjs.Boomwhacker (boomwhackerColor)
import Abcjs.Internal (withDefaults)
import Mic (frequencyToMidi)
import Pitchy (Hz(..))
import Abcjs.Render (defaultRenderParams, parseOnly)
import Abcjs.Types (Abc(..), AddClasses(..), Color(..), LineCount(..), MidiNote(..), Pixels(..), Scale(..), resize, tuneLineCount)
import Data.Array (head, length)
import Data.Maybe (Maybe(..))
import Effect (Effect)
import Test.Spec (describe, it)
import Test.Spec.Assertions (fail, shouldEqual, shouldSatisfy)
import Test.Spec.Reporter.Console (consoleReporter)
import Test.Spec.Runner.Node (runSpecAndExitProcess)

main :: Effect Unit
main = runSpecAndExitProcess [ consoleReporter ] do
  describe "Abcjs.Render.parseOnly" do
    it "always yields exactly one tune object" do
      length (parseOnly validTune) `shouldEqual` 1
    it "parses a game-generated phrase to at least one line of music" do
      case head (parseOnly validTune) of
        Just tune -> tuneLineCount tune `shouldSatisfy` (_ > LineCount 0)
        Nothing -> fail "expected a tune object"
    it "parses empty input to a tune with no music" do
      case head (parseOnly (Abc "")) of
        Just tune -> tuneLineCount tune `shouldEqual` LineCount 0
        Nothing -> fail "expected a tune object even for empty input"
  describe "Abcjs.Boomwhacker.boomwhackerColor" do
    it "maps each pitch class to its colour, octave-independent" do
      boomwhackerColor (MidiNote 60) `shouldEqual` Color "#e21c48" -- middle C
      boomwhackerColor (MidiNote 72) `shouldEqual` Color "#e21c48" -- C, an octave up
      boomwhackerColor (MidiNote 62) `shouldEqual` Color "#f99d1c" -- D
      boomwhackerColor (MidiNote 71) `shouldEqual` Color "#cf3e96" -- B
  describe "Mic.frequencyToMidi" do
    it "rounds a frequency to the nearest MIDI note" do
      frequencyToMidi (Hz 440.0) `shouldEqual` MidiNote 69 -- A4
      frequencyToMidi (Hz 261.63) `shouldEqual` MidiNote 60 -- middle C
      frequencyToMidi (Hz 880.0) `shouldEqual` MidiNote 81 -- A5
  describe "Abcjs.Internal.withDefaults" do
    it "keeps default render params for unspecified fields, newtypes and all" do
      withDefaults defaultRenderParams { scale: Scale 2.0 }
        `shouldEqual`
          { scale: Scale 2.0
          , staffwidth: Pixels 740.0
          , responsive: resize
          , add_classes: AddClasses true
          }

validTune :: Abc
validTune = Abc (twoMeasures "C D E F" "G A B c")

twoMeasures :: String -> String -> String
twoMeasures a b = header <> a <> "|" <> b <> "|"
  where
  header = "X:1\nM:4/4\nL:1/4\nK:C\n"
