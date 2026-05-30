module Test.Main where

import Prelude

import Abcjs.Boomwhacker (boomwhackerColor)
import Abcjs.Internal (withDefaults)
import Abcjs.Notation (midiToAbc)
import Abcjs.Render (defaultRenderParams, parseOnly)
import Abcjs.Types (Abc(..), AddClasses(..), Color(..), LineCount(..), MidiNote(..), Pixels(..), Scale(..), tuneLineCount)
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
  describe "Abcjs.Notation.midiToAbc" do
    it "renders pitch class, accidental and octave" do
      midiToAbc (MidiNote 60) `shouldEqual` "C" -- middle C
      midiToAbc (MidiNote 61) `shouldEqual` "^C" -- C#4
      midiToAbc (MidiNote 72) `shouldEqual` "c" -- C5
      midiToAbc (MidiNote 48) `shouldEqual` "C," -- C3
      midiToAbc (MidiNote 84) `shouldEqual` "c'" -- C6
      midiToAbc (MidiNote 70) `shouldEqual` "^A" -- A#4
  describe "Abcjs.Internal.withDefaults" do
    it "keeps default render params for unspecified fields, newtypes and all" do
      withDefaults defaultRenderParams { scale: Scale 2.0 }
        `shouldEqual`
          { scale: Scale 2.0
          , staffwidth: Pixels 740.0
          , add_classes: AddClasses true
          }

validTune :: Abc
validTune = Abc (twoMeasures "C D E F" "G A B c")

twoMeasures :: String -> String -> String
twoMeasures a b = header <> a <> "|" <> b <> "|"
  where
  header = "X:1\nM:4/4\nL:1/4\nK:C\n"
