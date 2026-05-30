module Test.Main where

import Prelude

import Abcjs.Internal (withDefaults)
import Abcjs.Render (parseOnly)
import Abcjs.Types (Abc(..), tuneLineCount)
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
        Just tune -> tuneLineCount tune `shouldSatisfy` (_ > 0)
        Nothing -> fail "expected a tune object"
    it "parses empty input to a tune with no music" do
      case head (parseOnly (Abc "")) of
        Just tune -> tuneLineCount tune `shouldEqual` 0
        Nothing -> fail "expected a tune object even for empty input"
  describe "Abcjs.Internal.withDefaults" do
    it "keeps defaults for unspecified fields and takes provided ones" do
      withDefaults { scale: 1.0, responsive: "resize" } { scale: 2.0 }
        `shouldEqual` { scale: 2.0, responsive: "resize" }

validTune :: Abc
validTune = Abc (twoMeasures "C D E F" "G A B c")

twoMeasures :: String -> String -> String
twoMeasures a b = header <> a <> "|" <> b <> "|"
  where
  header = "X:1\nM:4/4\nL:1/4\nK:C\n"
